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

@implementation SettingsEditTable

//@synthesize splitViewBarButtonItem=_splitViewBarButtonItem;

#pragma mark - For Sorting through self.sections


- (NSArray *)sectionsInOrder {
    return [[[self settingNames] allKeys] sortedArrayUsingSelector:@selector(localizedCaseInsensitiveCompare:)];
}

- (NSArray *)rowTitlesForSection:(int)section
{
    return [self.settingNames objectForKey:[[self sectionsInOrder] objectAtIndex:section]];
}

@synthesize settingNames;
@synthesize delegate;

- (id)initWithStyle:(UITableViewStyle)style
{
    self = [super initWithStyle:UITableViewStyleGrouped];
    if (self) {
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

- (void)save {
    for (NSString *key in [self sectionsInOrder]) {
        NSArray *rowsInSection = [self.settingNames objectForKey:key];
        int sectionNumber = [[self sectionsInOrder] indexOfObject:key];
        for (NSString *cellTitle in rowsInSection) {
            Setting *original = [self.delegate settingForTitle:cellTitle];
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
            
            [self.delegate setSetting:original];//changed
        }
    }
}

- (void)done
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
    Setting *cellSetting = [self.delegate settingForTitle:title];
    EdittingType type = cellSetting.type;
    if (type==YesNO) CellIdentifier=@"SwitchCell";
    else CellIdentifier=@"NumberCell";
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifier];
    }
    
    cell.textLabel.text = title;
    
    if (type==YesNO) {
        UISwitch *onoffswitch = [[UISwitch alloc] initWithFrame:CGRectMake(0, 0, 10, 10)];
        BOOL shouldBeOn = cellSetting.value;
        [onoffswitch setOn:shouldBeOn animated:NO];
        [onoffswitch addTarget:self action:@selector(save) forControlEvents:UIControlEventValueChanged];
        cell.accessoryView=onoffswitch;
        
        //[onoffswitch release];
        cell.detailTextLabel.text=@"";
    } else {
        cell.detailTextLabel.text = [NSString stringWithFormat:@"%g", cellSetting.value];
        if (cell.accessoryView) [cell.accessoryView removeFromSuperview];
    }
    //cell
    
    // Configure the cell...
    
    return cell;
}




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

- (void)returnedWithValue:(double)value forIndexPath:(NSIndexPath *)indexPath{
    UITableViewCell *cell = [self.tableView cellForRowAtIndexPath:indexPath];
    cell.detailTextLabel.text = [NSString stringWithFormat:@"%g", value];
    [self dismissModalViewControllerAnimated:YES];
    [self save];
}

/*#define TUTORIALDONE @"SettingTableTutorialDone"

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
        rect.origin.x+=5;
        rect.origin.y+=5;
        rect.size.width-=10;
        rect.size.height-=10;
        
        UITextView *textView = [[UITextView alloc] initWithFrame:rect];
        textView.text = @"This is the menu. It is organized with generic calculators on top, organised by complexity, and specialized programs below, also organized by complexity. Tap to access a calculator.";
        tutorialView.backgroundColor = [UIColor colorWithWhite:1 alpha:.4];
        
        [tutorialView addSubview:textView];
        
    }
    [[NSUserDefaults standardUserDefaults] setBool:YES forKey:TUTORIALDONE];
    [[NSUserDefaults standardUserDefaults] synchronize];
    
    return tutorialView;
}*/


#pragma mark - Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    UITableViewCell *cell = [tableView cellForRowAtIndexPath:indexPath];
    if ([cell.accessoryView isKindOfClass:[UISwitch class]]) {
        [(UISwitch *)cell.accessoryView setOn:![(UISwitch *)cell.accessoryView isOn] animated:YES];
        [self save];
    } else if (cell.detailTextLabel.text.length) {
        EditValueSettingView *editValue = [[EditValueSettingView alloc] init];
        editValue.delegate = (SettingsEditTable <EditSettingViewDelegateProtocol> *)self;
        editValue.calculateDelegate = (id <ProgramBrainDelegateProtocol>)self.delegate;
        editValue.changing = [cell.detailTextLabel.text doubleValue];
        editValue.edittingIndexPath = indexPath;
        editValue.title = [NSString stringWithFormat:@"Edit %@", cell.textLabel.text];
        UINavigationController *navcon = [[UINavigationController alloc] initWithRootViewController:editValue];
        [self presentModalViewController:navcon animated:YES];
    }
    // Navigation logic may go here. Create and push another view controller.
    /*
      *detailViewController = [[. alloc] initWithNibName:@" bundle:nil];
     // ...
     // Pass the selected object to the new view controller.
     [self.navigationController pushViewController:detailViewController animated:YES];
     [detailViewController release];
     */
}

@end
