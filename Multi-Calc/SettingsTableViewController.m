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
@synthesize delegate=_delegate;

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
    [self.delegate setSetting:setting];
}

- (Setting *)settingForTitle:(NSString *)title{
    return [self.delegate settingForTitle:title];
}

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if ([segue.identifier equals:@"Edit Setting Group"]) {
        SettingsEditTable *editSettingGroup = segue.destinationViewController;
        editSettingGroup.title=[[sender textLabel] text];
        editSettingGroup.settingNames = [self settingNamesForGroup:editSettingGroup.title];
        editSettingGroup.delegate=(SettingsTableViewController <MathematicAnalyzationDelegate> *) self.delegate;
    } else if ([segue.identifier equals:@"Help"]) {
        UIPageViewController *helpViewController = segue.destinationViewController;
        helpViewController.delegate=self;
        helpViewController.dataSource=self;
        [helpViewController setViewControllers:[self.class initialHelpViewController] direction:UIPageViewControllerNavigationDirectionForward animated:YES completion:nil];
        self.helpView=0;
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
    return pageControl;
}

#pragma mark - Table view delegate

+ (NSArray *)initialHelpViewController {
    return [NSArray arrayWithObject:[[self helpViewControllers] objectAtIndex:0]];
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (![indexPath isEqual:[NSIndexPath indexPathForRow:0 inSection:0]])[self performSegueWithIdentifier:@"Edit Setting Group" sender:[tableView cellForRowAtIndexPath:indexPath]];
}

#pragma mark - Help Page View

@synthesize viewControllers=_viewControllers;

- (NSArray *)viewControllers {
    if (!_viewControllers) {
        _viewControllers=[self.class helpViewControllers];
    }
    return _viewControllers;
}

@synthesize helpView=_helpView;

@synthesize pageControl=_pageControl;

- (void)setHelpView:(int)helpView {
    self.pageControl.currentPage=helpView;
    _helpView=helpView;
}

- (UIPageViewControllerSpineLocation)pageViewController:(UIPageViewController *)pageViewController spineLocationForInterfaceOrientation:(UIInterfaceOrientation)orientation {
    return UIPageViewControllerSpineLocationMin;
}

- (UIViewController *)pageViewController:(UIPageViewController *)pageViewController
       viewControllerAfterViewController:(UIViewController *)viewController {
                                                    self.helpView++;
    if (self.helpView>=8) {
        self.helpView=7;
        return nil;
    }
    return [self.viewControllers objectAtIndex:self.helpView];
}

- (UIViewController *)pageViewController:(UIPageViewController *)pageViewController viewControllerBeforeViewController:(UIViewController *)viewController {
    self.helpView--;
    if (self.helpView<=-1) {
        self.helpView=0;
        return nil;
    }
    return [self.viewControllers objectAtIndex:self.helpView];
}

+ (UIViewController *)viewControllerForHelpPage:(int)helpPage {
    UIViewController *viewController = [[UIViewController alloc] init];
    CGRect webViewFrame = viewController.view.bounds;
    double navigationHeight = [[UINavigationController alloc] init].navigationBar.bounds.size.height;
    webViewFrame.origin.y+=navigationHeight;
    webViewFrame.size.height-=navigationHeight;
    UIWebView *helpWebView = [self webViewForPage:helpPage withFrame:webViewFrame];
    [viewController.view addSubview:helpWebView];
    return viewController;
}

static UIViewController *help(int page) {
    return [SettingsTableViewController viewControllerForHelpPage:page];
}

+ (NSArray *)helpViewControllers {
    NSArray *viewControl = [NSArray arrayWithObjects:help(0), help(1), help(2), help(3), help(4), help(5), help(6), help(7), nil];
    return viewControl;
}

+ (UIWebView *)loadDocument:(NSString*)documentName inWebView:(UIWebView *)webView
{
    NSString *path = [[NSBundle mainBundle] pathForResource:documentName ofType:nil];
    NSURL *url = [NSURL fileURLWithPath:path];
    NSString *basePath = [[NSBundle mainBundle] bundlePath];
    NSURL *baseURL = [NSURL fileURLWithPath:basePath];
    NSString *htmlString = [NSString stringWithContentsOfURL:url encoding:NSUTF8StringEncoding error:NULL];
    [webView loadHTMLString:htmlString baseURL:baseURL];
    return webView;
}

+ (UIWebView *)webViewForPage:(int)page withFrame:(CGRect)frame
{
    UIWebView *webView = [[UIWebView alloc] initWithFrame:frame];
    webView.backgroundColor=[UIColor blueColor];
    NSString *fileName = nil;
    switch (page) {
        case 0:
            fileName=@"Help1.html";
            break;
            
        case 1:
            fileName=@"Help2.html";
            break;
            
        case 2:
            fileName=@"Help3.html";
            break;
            
        case 3:
            fileName=@"Help4.html";
            break;
            
        case 4:
            fileName=@"Help5.html";
            break;
            
        case 5:
            fileName=@"Help6.html";
            break;
            
        case 6:
            fileName=@"Help7.html";
            break;
            
        case 7:
            fileName=@"Help8.html";
            break;
            
        default:
            return nil;
            break;
    }
    
    return [self loadDocument:fileName inWebView:webView];
}

@end
