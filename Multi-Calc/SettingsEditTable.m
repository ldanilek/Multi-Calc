//
//  SettingsEditTable.m
//  Calculator
//
//  Created by Lee Danilek on 10/7/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "SettingsEditTable.h"
#import "Setting.h"
#import "EditValueSettingView.h"
#import "NSString+MathematicAnalyzation.h"

@implementation SettingsEditTable

#pragma mark - For Sorting through self.sections

- (NSArray *)sectionsInOrder {
    return [[[self settingNames] allKeys] sortedArrayUsingSelector:@selector(localizedCaseInsensitiveCompare:)];
}

- (NSArray *)rowTitlesForSection:(int)section
{
    return [self.settingNames objectForKey:[[self sectionsInOrder] objectAtIndex:section]];
}

@synthesize settingNames;

#pragma mark - View lifecycle

- (void)save {
    for (NSString *key in [self sectionsInOrder]) {
        NSArray *rowsInSection = [self.settingNames objectForKey:key];
        int sectionNumber = [[self sectionsInOrder] indexOfObject:key];
        for (NSString *cellTitle in rowsInSection) {
            Setting *original = [Setting settingForTitle:cellTitle];
            int rowNumber = [[self rowTitlesForSection:sectionNumber] indexOfObject:cellTitle];
            NSIndexPath *indexPath = [NSIndexPath indexPathForRow:rowNumber inSection:sectionNumber];
            UITableViewCell *cell = [self.tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath]; 
            //UITableViewCell *cell = [self tableView:self.tableView cellForRowAtIndexPath:indexPath];
            UIView *valueIndicator = cell.accessoryView;
            if ([valueIndicator isKindOfClass:[UISwitch class]]) {
                BOOL yesOrNo = [(UISwitch *)valueIndicator isOn];
                original.value = yesOrNo;
            } else if (cell.detailTextLabel.text.length) {
                original.value = [cell.detailTextLabel.text doubleValue];
            }
            Setting *changed= original;
            [Setting setSetting:changed];
        }
    }
}

- (IBAction)done
{
    [self save];
    
    [[self.navigationController.viewControllers objectAtIndex:0] performSelector:@selector(editorHasFinished:) withObject:self];
}

- (void)viewDidLoad
{
    UIBarButtonItem *done = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone target:self action:@selector(done)];
    self.navigationItem.rightBarButtonItem = done;
    //[done release];
    
    [super viewDidLoad];

    // Uncomment the following line to preserve selection between presentations.
    // self.clearsSelectionOnViewWillAppear = NO;
 
    // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
    // self.navigationItem.rightBarButtonItem = self.editButtonItem;
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    // Return YES for supported orientations
    return YES;
}



#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    // Return the number of sections.
    return [[self sectionsInOrder] count];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    // Return the number of rows in the section.
    return [[self rowTitlesForSection:section] count];
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section 
{
    return [[self sectionsInOrder] objectAtIndex:section];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSString *CellIdentifier;
    NSString *title = [[self rowTitlesForSection:indexPath.section] objectAtIndex:indexPath.row];
    Setting *cellSetting = [Setting settingForTitle:title];
    EdittingType type = cellSetting.type;
    if (type==SettingTypeBoolean) CellIdentifier=@"SwitchCell";
    else CellIdentifier=@"NumberCell";
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifier];
    }
    
    cell.textLabel.text = title;
    
    if (type==SettingTypeBoolean) {
        UISwitch *onoffswitch = [[UISwitch alloc] initWithFrame:CGRectMake(0, 0, 10, 10)];
        BOOL shouldBeOn = cellSetting.value;
        [onoffswitch setOn:shouldBeOn animated:NO];
        [onoffswitch addTarget:self action:@selector(save) forControlEvents:UIControlEventValueChanged];
        cell.accessoryView=onoffswitch;
        
        //[onoffswitch release];
        cell.detailTextLabel.text=@"";
    } else {
        cell.detailTextLabel.text = [NSString displayOfDouble:cellSetting.value];
        if (cell.accessoryView) [cell.accessoryView removeFromSuperview];
    }
    //cell
    
    // Configure the cell...
    
    return cell;
}

- (void)returnedWithValue:(double)value forIndexPath:(NSIndexPath *)indexPath{
    if (BETA_TESTING) {
        [TestFlight passCheckpoint:@"Changed Setting"];
    }
    UITableViewCell *cell = [self.tableView cellForRowAtIndexPath:indexPath];
    cell.detailTextLabel.text = [NSString displayOfDouble:value];
    [self dismissModalViewControllerAnimated:YES];
    [self save];
}

#pragma mark - Table view delegate

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if ([segue.identifier equals:@"EditSettingValue"]) {
        EditValueSettingView *editValue = segue.destinationViewController;
        editValue.delegate=(id <EditSettingViewDelegateProtocol>)self;
        editValue.edittingIndexPath=[self.tableView indexPathForCell:sender];
        NSString *settingTitle = [[sender textLabel] text];
        double settingValue = [[[sender detailTextLabel] text] doubleValue];
        editValue.changing=settingValue;
        editValue.settingTitle=settingTitle;
    }
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    UITableViewCell *cell = [tableView cellForRowAtIndexPath:indexPath];
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if ([cell.accessoryView isKindOfClass:[UISwitch class]]) {
        [(UISwitch *)cell.accessoryView setOn:![(UISwitch *)cell.accessoryView isOn] animated:YES];
        [self save];
    } else if (cell.detailTextLabel.text.length) {
        [self performSegueWithIdentifier:@"EditSettingValue" sender:[tableView cellForRowAtIndexPath:indexPath]];
    }
}

@end
