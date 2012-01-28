//
//  SettingsTableViewController.m
//  Calculator
//
//  Created by Lee Danilek on 9/30/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "SettingsTableViewController.h"
#import "SettingsEditTable.h"

#define GRAPH_VIEW_NAME @"Display of Data"

@implementation SettingsTableViewController

@synthesize returnTo;

/*#define TUTORIALDONE @"SettingGroupTutorialDone"

- (UIView *)tutorialView
{
    UIView *tutorialView = nil;
    
    if (![[NSUserDefaults standardUserDefaults] valueForKey:TUTORIALDONE]) {
        
        CGRect rect = self.view.bounds;
        rect.origin.x+=10;
        rect.origin.y+=10;
        rect.size.width-=20;
        rect.size.height-=20;
        tutorialView = [[UIView alloc] initWithFrame:rect];
        rect.origin.x=5;
        rect.origin.y=5;
        rect.size.width-=10;
        rect.size.height-=10;
        
        UITextView *textView = [[UITextView alloc] initWithFrame:rect];
        textView.text = @"This is the menu. It is organized with generic calculators on top, organised by complexity, and specialized programs below, also organized by complexity. Tap to access a calculator.";
        tutorialView.backgroundColor = [UIColor colorWithWhite:1 alpha:.7];
        textView.backgroundColor= [UIColor clearColor];
        
        [tutorialView addSubview:textView];
        
    }
    [[NSUserDefaults standardUserDefaults] setBool:YES forKey:TUTORIALDONE];
    [[NSUserDefaults standardUserDefaults] synchronize];
    
    return tutorialView;
}*/

- (NSDictionary *)settingNamesForGroup:(NSString *)group//array of settings
{
    if ([group isEqualToString:@"Display"]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:[NSArray arrayWithObjects: @"T Increment", @"θ Increment", nil], @"Precision", [NSArray arrayWithObjects:@"Axes", @"Tick Marks", @"X Tick Mark Increments", @"Y Tick Mark Increments", nil], @"Axes", [NSArray arrayWithObjects:@"Line Thickness", nil], @"Lines", [NSArray arrayWithObjects:@"X Scale", @"Y Scale", nil], @"Size", nil];
        
    } else if ([group isEqualToString:GRAPH_VIEW_NAME]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:[NSArray arrayWithObjects:@"T Min", @"T Max", nil], @"Parametric", [NSArray arrayWithObjects:@"Min θ", @"Max θ", nil], @"Polar", nil];
        
    } else if ([group isEqualToString:@"Y ="]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:[NSArray arrayWithObjects:@"Function", @"Parametric", @"Polar", nil], @"Input type", nil];
        
    } else if ([group isEqualToString:@"Units"]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:[NSArray arrayWithObjects:@"Radians", @"Metric", nil], @"Input type", [NSArray arrayWithObjects:@"Decimal Place Value", nil], @"Rounding", nil];
        
    } else if ([group isEqualToString:@"Variables"]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:[NSArray arrayWithObjects:@"Variables Enabled", @"Constants Enabled", @"Secrets Enabled", @"Enable for Graph", nil], @"Enable", nil];
        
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
        
    } else {
        return nil;
    }
}


@synthesize delegate;

- (NSArray *)sectionArray
{
    NSArray *system = [NSArray arrayWithObjects: @"System", @"Units", @"Variables", nil];
    NSArray *graph = [NSArray arrayWithObjects:@"Display", GRAPH_VIEW_NAME, @"Y =", nil];
    NSArray *tableArray = [NSArray arrayWithObjects:@"View", @"Data", nil];
    NSArray *programs = [NSArray arrayWithObjects:@"Basic", @"Conversion", @"Advanced", nil];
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

- (void)didReceiveMemoryWarning
{
    // Releases the view if it doesn't have a superview.
    [super didReceiveMemoryWarning];
    
    // Release any cached data, images, etc that aren't in use.
}





#pragma mark - View lifecycle

- (void)viewDidLoad
{
    UIBarButtonItem *backButton = [[UIBarButtonItem alloc] initWithTitle:@"Back" style:UIBarButtonItemStyleBordered target:self.returnTo action:@selector(dismissModalViewControllerAnimated:)];
    self.navigationItem.leftBarButtonItem = backButton;
    UIBarButtonItem *helpButton = [[UIBarButtonItem alloc] initWithTitle:@"Help" style:UIBarButtonItemStyleBordered target:self action:@selector(help)];
    self.navigationItem.rightBarButtonItem = helpButton;
    //[helpButton release];
    self.navigationController.navigationBar.barStyle = UIBarStyleBlackTranslucent;
    //[backButton release];
    
    [super viewDidLoad];

    // Uncomment the following line to preserve selection between presentations.
    // self.clearsSelectionOnViewWillAppear = NO;
 
    // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
    // self.navigationItem.rightBarButtonItem = self.editButtonItem;
}

- (void)viewDidUnload
{
    [super viewDidUnload];
    // Release any retained subviews of the main view.
    // e.g. self.myOutlet = nil;
}

- (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
}

- (void)viewDidAppear:(BOOL)animated
{
    [super viewDidAppear:animated];
}

- (void)viewWillDisappear:(BOOL)animated
{
    [super viewWillDisappear:animated];
}

- (void)viewDidDisappear:(BOOL)animated
{
    [super viewDidDisappear:animated];
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    // Return YES for supported orientations
    return YES;
}


#pragma mark - Table view data source

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section 
{
    return [[NSArray arrayWithObjects:@"System", @"Graph", @"Table", @"Programs", nil] objectAtIndex:section];
    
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

/*- (NSInteger)tableView:(UITableView *)tableView sectionForSectionIndexTitle:(NSString *)title atIndex:(NSInteger)index {
	return index;
}*/

/*
// Override to support conditional editing of the table view.
- (BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)indexPath
{
    // Return NO if you do not want the specified item to be editable.
    return YES;
}
*/

/*
// Override to support editing the table view.
- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle forRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (editingStyle == UITableViewCellEditingStyleDelete) {
        // Delete the row from the data source
        [tableView deleteRowsAtIndexPaths:[NSArray arrayWithObject:indexPath] withRowAnimation:UITableViewRowAnimationFade];
    }   
    else if (editingStyle == UITableViewCellEditingStyleInsert) {
        // Create a new instance of the appropriate class, insert it into the array, and add a new row to the table view
    }   
}
*/

/*
// Override to support rearranging the table view.
- (void)tableView:(UITableView *)tableView moveRowAtIndexPath:(NSIndexPath *)fromIndexPath toIndexPath:(NSIndexPath *)toIndexPath
{
}
*/

/*
// Override to support conditional rearranging of the table view.
- (BOOL)tableView:(UITableView *)tableView canMoveRowAtIndexPath:(NSIndexPath *)indexPath
{
    // Return NO if you do not want the item to be re-orderable.
    return YES;
}
*/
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
    settingChanger.delegate = (SettingsTableViewController <ProgramBrainDelegateProtocol> *) self;
    return settingChanger;
}

#pragma mark - Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSString *cellTitle = [[[self sectionArray] objectAtIndex:indexPath.section] objectAtIndex:indexPath.row];
        
    [self.navigationController pushViewController:[self settingChangerForTitle:cellTitle] animated:YES];
    
    
    // Navigation logic may go here. Create and push another view controller.
    /*
     <#DetailViewController#> *detailViewController = [[<#DetailViewController#> alloc] initWithNibName:@"<#Nib name#>" bundle:nil];
     // ...
     // Pass the selected object to the new view controller.
     [self.navigationController pushViewController:detailViewController animated:YES];
     [detailViewController release];
     */
}

@end
