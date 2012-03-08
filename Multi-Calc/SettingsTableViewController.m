//
//  SettingsTableViewController.m
//  Calculator
//
//  Created by Lee Danilek on 9/30/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "SettingsTableViewController.h"
#import "SettingsEditTable.h"
#import "HelpViewController.h"
#import "MathTableViewController.h"

#define GRAPH_VIEW_NAME @"Graph Data"

@implementation SettingsTableViewController

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if ([segue.identifier isEqualToString:@"App Help"]) {
        HelpViewController *helpViewController = segue.destinationViewController;
        helpViewController.delegate=(UIViewController <HelpDelegateProtocol> *)self;
    }
}

@synthesize returnTo=_returnTo;

- (NSDictionary *)settingNamesForGroup:(NSString *)group//array of settings
{
    if ([group isEqualToString:@"Display"]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:[NSArray arrayWithObjects: @"T Increment", @"θ Increment", @"X Step", nil], @"Precision", [NSArray arrayWithObjects:@"Axes", @"Tick Marks", @"X Tick Mark Increments", @"Y Tick Mark Increments", nil], @"Axes", [NSArray arrayWithObjects:@"Line Thickness", nil], @"Lines", [NSArray arrayWithObjects:@"Scale", nil], @"Size", nil];
        
    } else if ([group isEqualToString:GRAPH_VIEW_NAME]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:[NSArray arrayWithObjects:@"T Min", @"T Max", nil], @"Parametric", [NSArray arrayWithObjects:@"Min θ", @"Max θ", nil], @"Polar", [NSArray arrayWithObjects:@"Pre-Load Function", @"Min X", @"Max X", nil], @"Function", nil];
        
    } else if ([group isEqualToString:@"Y ="]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:[NSArray arrayWithObjects:@"Function", @"Parametric", @"Polar", nil], @"Input type", nil];
        
    } else if ([group isEqualToString:@"Units"]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:[NSArray arrayWithObjects:@"Radians", @"Metric", nil], @"Input type", [NSArray arrayWithObjects:@"Decimal Place Value", nil], @"Rounding", nil];
        
    } else if ([group isEqualToString:@"Variables"]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:[NSArray arrayWithObjects:@"Variables Enabled", @"Constants Enabled", @"Secrets Enabled", @"Enable For Graph", nil], @"Enable", nil];
        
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
        return [NSDictionary dictionaryWithObjectsAndKeys:[NSArray arrayWithObjects:LIFEBACKGROUNDACTIVATED, ORIGINAL_LIFE_BACKGROUND, nil], @"General", [NSArray arrayWithObjects:FRAMESPERSECOND, nil], @"Speed", [NSArray arrayWithObjects:LIFEWIDTH, LIFEHEIGHT, CONWAYWRAPS, nil], @"Dimensions", nil];
    } else {
        return nil;
    }
}


@synthesize delegate;

- (NSArray *)sectionArray
{
    NSArray *system = [NSArray arrayWithObjects: @"System", @"Life", @"Units", @"Variables", nil];
    NSArray *graph = [NSArray arrayWithObjects:@"Display", GRAPH_VIEW_NAME, @"Y =", nil];
    NSArray *tableArray = [NSArray arrayWithObjects:@"View", @"Data", nil];
    NSArray *programs = [NSArray arrayWithObjects:@"Basic", @"Advanced", nil];
    NSArray *sectionArray = [NSArray arrayWithObjects:system, graph, tableArray, programs, nil];
    return sectionArray;
}

//#define KEY_SETTING_IDENTIFIER @"SettingType"

- (IBAction)help
{
    [[UIApplication sharedApplication].delegate performSelector:@selector(helpViewController:) withObject:self];
}

- (id)initWithStyle:(UITableViewStyle)style
{
    self = [super initWithStyle:UITableViewStyleGrouped];
    if (self) {
        self.modalTransitionStyle = UIModalTransitionStyleFlipHorizontal;
        self.title=@"Settings";
        // Custom initialization
    }
    return self;
}

- (void)mathReference {
    MathTableViewController *tablevc = [[MathTableViewController alloc] init];
    [self.navigationController pushViewController:tablevc animated:YES];
}

#pragma mark - View lifecycle

- (void)viewDidLoad
{
    UIBarButtonItem *backButton = [[UIBarButtonItem alloc] initWithTitle:@"Menu" style:UIBarButtonItemStyleDone target:self.returnTo action:@selector(dismissModalViewControllerAnimated:)];
    self.navigationItem.leftBarButtonItem = backButton;
    if (UIUserInterfaceIdiomPhone==UI_USER_INTERFACE_IDIOM()) {
        UIBarButtonItem *helpButton = [[UIBarButtonItem alloc] initWithTitle:@"Reference" style:UIBarButtonItemStyleBordered target:self action:@selector(mathReference)];
        self.navigationItem.rightBarButtonItem = helpButton;
        UIBarButtonItem *flexible = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFlexibleSpace target:nil action:nil];
        UIBarButtonItem *help = [[UIBarButtonItem alloc] initWithTitle:@"Multi-Calc Help" style:UIBarButtonItemStyleBordered target:self action:@selector(help)];
        self.toolbarItems = [NSArray arrayWithObjects:flexible, help, nil];
        
        self.navigationController.toolbar.barStyle=UIBarStyleBlackTranslucent;
    }
    //[helpButton release];
    self.navigationController.navigationBar.barStyle = UIBarStyleBlackTranslucent;
    //[backButton release];
    
    [super viewDidLoad];

    // Uncomment the following line to preserve selection between presentations.
    // self.clearsSelectionOnViewWillAppear = NO;
 
    // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
    // self.navigationItem.rightBarButtonItem = self.editButtonItem;
}

- (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    self.navigationController.toolbarHidden=NO;
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    // Return YES for supported orientations
    return YES;
}


#pragma mark - Table view data source

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section 
{
    NSArray *sectionNames = [NSArray arrayWithObjects:@"System", @"Graph", @"Table", @"Programs", nil];
    return [sectionNames objectAtIndex:section];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    // Return the number of sections.
    return [[self sectionArray] count];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return [[[self sectionArray] objectAtIndex:section] count];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *CellIdentifier = @"Cell";
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CellIdentifier];
    }
    
    cell.textLabel.text = [[[self sectionArray] objectAtIndex:indexPath.section] objectAtIndex:indexPath.row];
    cell.accessoryType=UITableViewCellAccessoryDisclosureIndicator;
    
    // Configure the cell...
    
    return cell;
}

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

- (UIViewController *)settingChangerForTitle:(NSString *)title
{
    SettingsEditTable *settingChanger = [[SettingsEditTable alloc] init];
    settingChanger.title = title;
    settingChanger.settingNames = [self settingNamesForGroup:title];
    settingChanger.delegate = (SettingsTableViewController <MathematicAnalyzationDelegate> *) self.delegate;
    return settingChanger;
}

#pragma mark - Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSString *cellTitle = [[[tableView cellForRowAtIndexPath:indexPath] textLabel] text];
    [self.navigationController pushViewController:[self settingChangerForTitle:cellTitle] animated:YES];
}

@end
