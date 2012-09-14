//
//  SettingsTableViewController.m
//  Calculator
//
//  Created by Lee Danilek on 9/30/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "SettingsTableViewController.h"
#import "SettingsEditTable.h"
#import "MathTableViewController.h"
#import "MultiCalcProtocol.h"

@implementation SettingsTableViewController

- (NSDictionary *)settingNamesForGroup:(NSString *)group//array of settings
{
    if ([group isEqualToString:@"Graph"]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:@[GRAPHING3D], @"Graph Type", [NSArray arrayWithObjects:@"T Min", @"T Max", nil], @"Parametric", [NSArray arrayWithObjects:@"Min θ", @"Max θ", nil], @"Polar", [NSArray arrayWithObjects: @"T Increment", @"θ Increment", nil], @"Precision", nil];
        
    } else if ([group isEqualToString:@"Units"]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:[NSArray arrayWithObjects:@"Radians", @"Metric", nil], @"Input type", [NSArray arrayWithObjects:@"Decimal Place Value", nil], @"Rounding", nil];
        
    } else if ([group isEqualToString:@"System"]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:[NSArray arrayWithObjects:@"Shake for Settings", GO_TO_POPULAR_OPTION, nil], @"Shortcuts",[NSArray arrayWithObjects:@"Shake Sensitivity", DISABLE_AUTO_SLEEP, nil], @"Device", nil];
        
    } else if ([group isEqualToString:@"Table"]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:[NSArray arrayWithObjects:@"Table Minimum", @"Table Maximum", @"Table Increment", nil], @"Display", [NSArray arrayWithObjects:@"Round Decimal Place", nil], @"Values", nil];
        
    } else if ([group isEqualToString:@"Life"]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:@[LIFEBACKGROUNDACTIVATED], @"General", @[CONWAYWRAPS], @"Dimensions", nil];
    } else if ([group equals:@"Calculator"]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:[NSArray arrayWithObjects:@"Reverse Polish Notation", nil], @"Type", nil];
    } else {
        NSLog(@"Unknown Settings Group Name");
        return nil;
    }
}

- (IBAction)backToMenu:(id)sender {
    [[self presentingViewController] dismissModalViewControllerAnimated:YES];
}

- (NSArray *)sectionArray
{
    NSArray *system = [NSArray arrayWithObjects: @"System", @"Life", @"Units", nil];
    NSArray *graphingcalculator = [NSArray arrayWithObjects:@"Graph", @"Table", @"Calculator", nil];
    NSArray *sectionArray = [NSArray arrayWithObjects:system, graphingcalculator, nil];
    return sectionArray;
}

#pragma mark - View lifecycle

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [[UIApplication sharedApplication] setIdleTimerDisabled:[Setting valueForSettingTitle:DISABLE_AUTO_SLEEP]];
}

@synthesize transitioning;

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    // Return YES for supported orientations
    if (self.transitioning) {
        return (UIInterfaceOrientationPortrait==interfaceOrientation)||(UIInterfaceOrientationPortraitUpsideDown==interfaceOrientation);
    }
    return YES;
}


#pragma mark - Table view data source

- (void)editorHasFinished:(SettingsEditTable *)sender
{
    [self.navigationController popToViewController:self animated:YES];
}

- (void)setSetting:(Setting *)setting{
    [Setting setSetting:setting];
}

- (Setting *)settingForTitle:(NSString *)title{
    return [Setting settingForTitle:title];
}

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if ([segue.identifier equals:@"Edit Setting Group"]) {
        SettingsEditTable *editSettingGroup = segue.destinationViewController;
        editSettingGroup.title=[[sender textLabel] text];
        editSettingGroup.settingNames = [self settingNamesForGroup:editSettingGroup.title];
    } else {
        //NSLog(@"Unrecognized Identifier %@", segue.identifier);
    }
}

- (UIPageControl *)helpPageIdentifier {
    UIPageControl *helpPageIdentifier= _helpPageIdentifier;
    if (!_helpPageIdentifier) {
        CGRect rect = [[UIScreen mainScreen] bounds];
        double width = 200;
        double height = 50;
        CGRect frame = CGRectMake(rect.size.width/2-width/2, rect.size.height-height, width, height);
        helpPageIdentifier =[[UIPageControl alloc] initWithFrame:frame];
        helpPageIdentifier.currentPage=0;
        helpPageIdentifier.numberOfPages=8;
        _helpPageIdentifier=helpPageIdentifier;
    }
    return helpPageIdentifier;
}

#pragma mark - Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (![indexPath isEqual:[NSIndexPath indexPathForRow:0 inSection:0]])[self performSegueWithIdentifier:@"Edit Setting Group" sender:[tableView cellForRowAtIndexPath:indexPath]];
}

#pragma mark - Help Page View

@synthesize helpPageIdentifier=_helpPageIdentifier;

- (UIPageViewControllerSpineLocation)pageViewController:(UIPageViewController *)pageViewController spineLocationForInterfaceOrientation:(UIInterfaceOrientation)orientation {
    return UIPageViewControllerSpineLocationMin;
}

- (UIViewController *)pageViewController:(UIPageViewController *)pageViewController
       viewControllerAfterViewController:(AppHelpViewController *)viewController {
    int newPage=viewController.helpPage+1;
    if (newPage>=8) {
        return nil;
    }
    self.helpPageIdentifier.currentPage=newPage;
    return [self.class viewControllerForHelpPage:newPage];
}

- (UIViewController *)pageViewController:(UIPageViewController *)pageViewController viewControllerBeforeViewController:(AppHelpViewController *)viewController {
    int newPage=viewController.helpPage-1;
    if (newPage<=-1) {
        return nil;
    }
    self.helpPageIdentifier.currentPage=newPage;
    return [self.class viewControllerForHelpPage:newPage];
}

- (IBAction)help:(id)sender {
    UIViewController *uselessViewController = [[UIViewController alloc] init];
    self.transitioning=YES;
    [self presentViewController:uselessViewController animated:NO completion:^{
        [self dismissViewControllerAnimated:NO completion:^{
            UIPageViewController *pager = [[UIPageViewController alloc] initWithTransitionStyle:UIPageViewControllerTransitionStylePageCurl navigationOrientation:UIPageViewControllerNavigationDirectionForward options:nil];
            pager.delegate=self;
            pager.dataSource=self;
            AppHelpViewController *firstHelpViewController = [self.class viewControllerForHelpPage:0];
            NSArray *firstViewControllers= @[firstHelpViewController];
            [pager setViewControllers:firstViewControllers direction:UIPageViewControllerNavigationDirectionForward animated:NO completion:nil];
            [pager.view addSubview:self.helpPageIdentifier];
            pager.hidesBottomBarWhenPushed=YES;
            self.hidesBottomBarWhenPushed=NO;
            pager.title=@"App Help";
            if (BETA_TESTING) {
                pager.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Feedback" style:UIBarButtonItemStyleBordered target:self action:@selector(feedbackWindow)];
            }
            [self.navigationController pushViewController:pager animated:YES];
            self.transitioning=NO;
            self.navigationController.navigationBar.barStyle=UIBarStyleBlackOpaque;
        }];
    }];
}

- (void)feedbackWindow {
    [TestFlight openFeedbackView];
}

+ (AppHelpViewController *)viewControllerForHelpPage:(int)helpPage {
    AppHelpViewController *viewController = [[AppHelpViewController alloc] init];
    viewController.helpPage=helpPage;//loads webview and everything
    CGRect webViewFrame = [[UIScreen mainScreen] bounds];
    double navigationHeight = [[UINavigationController alloc] init].navigationBar.bounds.size.height;
    webViewFrame.origin.y+=navigationHeight;
    webViewFrame.size.height-=navigationHeight;
    viewController.helpView.frame=webViewFrame;
    return viewController;
}

@end
