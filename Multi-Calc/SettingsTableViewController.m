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
        if ([Setting valueForSettingTitle:GRAPHING3D]) {
            return [NSDictionary dictionaryWithObjectsAndKeys:@[GRAPHING3D], @"Graph Type", @[@"T Min", @"T Max"], @"Parametric", @[@"Min θ", @"Max θ"], @"Polar",  @[@"T Increment", @"θ Increment"], @"Precision", nil];
        }
        return [NSDictionary dictionaryWithObjectsAndKeys:/*@[GRAPHING3D], @"Graph Type", */@[@"T Min", @"T Max"], @"Parametric", @[@"Min θ", @"Max θ"], @"Polar",  @[@"T Increment", @"θ Increment"], @"Precision", nil];
        
    } else if ([group isEqualToString:@"Units"]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:[NSArray arrayWithObjects:@"Radians", @"Metric", nil], @"Input type", [NSArray arrayWithObjects:@"Decimal Place Value", SIG_FIGS_SETTING, nil], @"Rounding", nil];
        
    } else if ([group isEqualToString:@"System"]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:[NSArray arrayWithObjects:@"Shake for Settings", GO_TO_POPULAR_OPTION, nil], @"Shortcuts",[NSArray arrayWithObjects:@"Shake Sensitivity", DISABLE_AUTO_SLEEP, nil], @"Device", nil];
        
    } else if ([group isEqualToString:@"Table"]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:[NSArray arrayWithObjects:@"Table Minimum", @"Table Maximum", @"Table Increment", nil], @"Display", [NSArray arrayWithObjects:@"Round Decimal Place", nil], @"Values", nil];
        
    } else if ([group isEqualToString:@"Life"]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:@[LIFEBACKGROUNDACTIVATED], @"General", nil];
    } else if ([group equals:@"Calculator"]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:[NSArray arrayWithObjects:@"Reverse Polish Notation", nil], @"Type", nil];
    } else {
        NSLog(@"Unknown Settings Group Name");
        return nil;
    }
}

- (IBAction)backToMenu:(id)sender {
    [[self presentingViewController] dismissViewControllerAnimated:YES completion:nil];
}

- (NSArray *)sectionArray
{
    NSArray *system = [NSArray arrayWithObjects: @"System", @"Life", @"Units", nil];
    NSArray *graphingcalculator = [NSArray arrayWithObjects:@"Graph", @"Table", @"Calculator", nil];
    NSArray *sectionArray = [NSArray arrayWithObjects:system, graphingcalculator, nil];
    return sectionArray;
}

#pragma mark - View lifecycle

- (void)viewDidLoad {
    [super viewDidLoad];
    UINavigationBarAppearance *appearance = [[UINavigationBarAppearance alloc] init];
    [appearance configureWithOpaqueBackground];
    appearance.backgroundColor = UIColor.systemBackgroundColor;
    appearance.titleTextAttributes = @{NSForegroundColorAttributeName: UIColor.labelColor};
    UINavigationBar *navigationBar = self.navigationController.navigationBar;
    navigationBar.standardAppearance = appearance;
    navigationBar.scrollEdgeAppearance = appearance;
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [[UIApplication sharedApplication] setIdleTimerDisabled:[Setting valueForSettingTitle:DISABLE_AUTO_SLEEP]];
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

#pragma mark - Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (![indexPath isEqual:[NSIndexPath indexPathForRow:0 inSection:0]])[self performSegueWithIdentifier:@"Edit Setting Group" sender:[tableView cellForRowAtIndexPath:indexPath]];
}

#pragma mark - Help Page View

static const NSInteger HelpPageCount = 8;

- (UIViewController *)pageViewController:(UIPageViewController *)pageViewController
       viewControllerAfterViewController:(AppHelpViewController *)viewController {
    NSInteger page = (NSInteger)viewController.helpPage + 1;
    return page < HelpPageCount ? [self helpControllerForPage:page] : nil;
}

- (UIViewController *)pageViewController:(UIPageViewController *)pageViewController
      viewControllerBeforeViewController:(AppHelpViewController *)viewController {
    NSInteger page = (NSInteger)viewController.helpPage - 1;
    return page >= 0 ? [self helpControllerForPage:page] : nil;
}

- (NSInteger)presentationCountForPageViewController:(UIPageViewController *)pageViewController {
    return HelpPageCount;
}

- (NSInteger)presentationIndexForPageViewController:(UIPageViewController *)pageViewController {
    AppHelpViewController *controller = (AppHelpViewController *)pageViewController.viewControllers.firstObject;
    return controller.helpPage;
}

- (IBAction)help:(id)sender {
    UIPageViewController *pager = [[UIPageViewController alloc] initWithTransitionStyle:UIPageViewControllerTransitionStyleScroll
                                                               navigationOrientation:UIPageViewControllerNavigationOrientationHorizontal
                                                                             options:nil];
    pager.dataSource = self;
    pager.view.backgroundColor = UIColor.darkGrayColor;
    [pager setViewControllers:@[[self helpControllerForPage:0]]
                     direction:UIPageViewControllerNavigationDirectionForward animated:NO completion:nil];
    pager.hidesBottomBarWhenPushed = YES;
    pager.title = @"App Help";
    [self.navigationController pushViewController:pager animated:YES];
}

- (AppHelpViewController *)helpControllerForPage:(NSInteger)page {
    AppHelpViewController *controller = [[AppHelpViewController alloc] init];
    controller.helpPage = (unsigned int)page;
    return controller;
}

@end
