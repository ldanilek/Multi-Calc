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

#define GRAPH_VIEW_NAME @"Graph Data"

@implementation SettingsTableViewController

- (NSDictionary *)settingNamesForGroup:(NSString *)group//array of settings
{
    if ([group isEqualToString:@"Display"]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:[NSArray arrayWithObjects: @"T Increment", @"θ Increment", nil], @"Precision",  [NSArray arrayWithObjects:@"Scale", nil], @"Size", nil];
        
    } else if ([group isEqualToString:GRAPH_VIEW_NAME]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:[NSArray arrayWithObjects:@"T Min", @"T Max", nil], @"Parametric", [NSArray arrayWithObjects:@"Min θ", @"Max θ", nil], @"Polar", nil];
        
    } else if ([group isEqualToString:@"Units"]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:[NSArray arrayWithObjects:@"Radians", @"Metric", nil], @"Input type", [NSArray arrayWithObjects:@"Decimal Place Value", nil], @"Rounding", nil];
        
    } else if ([group isEqualToString:@"Variables"]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:[NSArray arrayWithObjects:@"Variables Enabled", @"Constants Enabled", @"Secrets Enabled", nil], @"Enable", nil];
        
    } else if ([group isEqualToString:@"System"]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:[NSArray arrayWithObjects:@"Shake for Settings", nil], @"Shortcuts",[NSArray arrayWithObjects:@"Shake Sensitivity", nil], @"Sensitivity", nil];
        
    } else if ([group isEqualToString:@"View"]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:[NSArray arrayWithObjects:@"Table Minimum", @"Table Maximum", @"Table Increment", nil], @"Display", nil];
        
    } else if ([group isEqualToString:@"Data"]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:[NSArray arrayWithObjects:@"Round Decimal Place", nil], @"Values", nil];
        
    } else if ([group isEqualToString:@"Basic"]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:[NSArray arrayWithObjects:@"Basic Auto-Calculate", nil], @"Auto-Calculate", nil];
        
    } else if ([group isEqualToString:@"Conversion"]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:nil];
        
    } else if ([group isEqualToString:@"Advanced"]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:[NSArray arrayWithObjects:@"Advanced Auto-Calculate", nil], @"Auto-Calculate", nil];
        
    } else if ([group isEqualToString:@"Life"]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:[NSArray arrayWithObjects:LIFEBACKGROUNDACTIVATED, nil], @"General", [NSArray arrayWithObjects:FRAMESPERSECOND, nil], @"Speed", [NSArray arrayWithObjects:LIFEWIDTH, LIFEHEIGHT, CONWAYWRAPS, nil], @"Dimensions", nil];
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
    NSArray *system = [NSArray arrayWithObjects: @"System", @"Life", @"Units", @"Variables", nil];
    NSArray *graph = [NSArray arrayWithObjects:@"Display", GRAPH_VIEW_NAME, nil];
    NSArray *tableArray = [NSArray arrayWithObjects:@"View", @"Data", nil];
    NSArray *programs = [NSArray arrayWithObjects:@"Basic", @"Advanced", nil];
    NSArray *sectionArray = [NSArray arrayWithObjects:system, graph, tableArray, programs, nil];
    return sectionArray;
}

#pragma mark - View lifecycle

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    // Return YES for supported orientations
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
    } else if ([segue.identifier equals:@"Help"]) {
        UIPageViewController *helpViewController = segue.destinationViewController;
        helpViewController.delegate=self;
        helpViewController.dataSource=self;
        [helpViewController setViewControllers:[self.class initialHelpViewController] direction:UIPageViewControllerNavigationDirectionForward animated:YES completion:nil];
        helpViewController.title=@"Help";
        [helpViewController.view addSubview:self.pageControl];
    } else {
        NSLog(@"Unrecognized Identifier %@", segue.identifier);
        //abort();
    }
}

- (UIPageControl *)pageControl {
    UIPageControl *pageControl = _pageControl;
    if (!pageControl) {
        CGRect rect = [[UIScreen mainScreen] bounds];
        double width = 200;
        double height = 50;
        CGRect frame = CGRectMake(rect.size.width/2-width/2, rect.size.height-height, width, height);
        pageControl =[[UIPageControl alloc] initWithFrame:frame];
        pageControl.currentPage=0;
        pageControl.numberOfPages=8;
        _pageControl=pageControl;
    }
    return _pageControl;
}

#pragma mark - Table view delegate

+ (NSArray *)initialHelpViewController {
    return [NSArray arrayWithObject:[self viewControllerForHelpPage:0]];
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (![indexPath isEqual:[NSIndexPath indexPathForRow:0 inSection:0]])[self performSegueWithIdentifier:@"Edit Setting Group" sender:[tableView cellForRowAtIndexPath:indexPath]];
}

#pragma mark - Help Page View

@synthesize pageControl=_pageControl;

- (UIPageViewControllerSpineLocation)pageViewController:(UIPageViewController *)pageViewController spineLocationForInterfaceOrientation:(UIInterfaceOrientation)orientation {
    return UIPageViewControllerSpineLocationMin;
}

- (UIViewController *)pageViewController:(UIPageViewController *)pageViewController
       viewControllerAfterViewController:(HelpViewController *)viewController {
    int newPage=viewController.helpPage+1;
    if (newPage>=8) {
        return nil;
    }
    self.pageControl.currentPage=newPage;
    return [self.class viewControllerForHelpPage:newPage];
}

- (UIViewController *)pageViewController:(UIPageViewController *)pageViewController viewControllerBeforeViewController:(HelpViewController *)viewController {
    int newPage=viewController.helpPage-1;
    if (newPage<=-1) {
        return nil;
    }
    self.pageControl.currentPage=newPage;
    return [self.class viewControllerForHelpPage:newPage];
}

+ (HelpViewController *)viewControllerForHelpPage:(int)helpPage {
    HelpViewController *viewController = [[HelpViewController alloc] init];
    viewController.helpPage=helpPage;//loads webview and everything
    CGRect webViewFrame = viewController.view.bounds;
    double navigationHeight = [[UINavigationController alloc] init].navigationBar.bounds.size.height;
    webViewFrame.origin.y+=navigationHeight;
    webViewFrame.size.height-=navigationHeight;
    viewController.helpView.frame=webViewFrame;
    return viewController;
}

@end
