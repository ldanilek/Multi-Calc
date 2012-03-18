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

@synthesize returnTo=_returnTo;

- (NSDictionary *)settingNamesForGroup:(NSString *)group//array of settings
{
    if ([group isEqualToString:@"Display"]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:[NSArray arrayWithObjects: @"T Increment", @"θ Increment", nil], @"Precision", [NSArray arrayWithObjects:@"Axes", @"Tick Marks", @"X Tick Mark Increments", @"Y Tick Mark Increments", nil], @"Axes", [NSArray arrayWithObjects:@"Line Thickness", nil], @"Lines", [NSArray arrayWithObjects:@"Scale", nil], @"Size", nil];
        
    } else if ([group isEqualToString:GRAPH_VIEW_NAME]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:[NSArray arrayWithObjects:@"T Min", @"T Max", nil], @"Parametric", [NSArray arrayWithObjects:@"Min θ", @"Max θ", nil], @"Polar", nil];
        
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
    }
}

#pragma mark - Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (![indexPath isEqual:[NSIndexPath indexPathForRow:0 inSection:0]])[self performSegueWithIdentifier:@"Edit Setting Group" sender:[tableView cellForRowAtIndexPath:indexPath]];
}

@end
