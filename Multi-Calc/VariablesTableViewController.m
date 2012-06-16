//
//  VariablesTableViewController.m
//  Calculator
//
//  Created by Lee Danilek on 9/18/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "VariablesTableViewController.h"
#import "ConstantsTableViewController.h"
#import "Variables.h"

@implementation VariablesTableViewController

- (void)editVariableController:(EditVariablesController *)evc changedVariable:(NSString *)variable toVariable:(NSString *)newVariable andValue:(NSString *)value toValue:(NSString *)newValue
{
    if (BETA_TESTING) {
        [TestFlight passCheckpoint:@"Changed a Variable"];
    }
    [Variables deleteVariable:variable];
    id newValueAnalyzed = [newValue analyzeExpression];
    [Variables setVariable:newVariable toValue:newValueAnalyzed];
    NSMutableDictionary *mutable = [[NSMutableDictionary alloc] initWithDictionary:self.variableDictionary];
    [mutable removeObjectForKey:variable];
    [mutable setObject:[Variables storageForValue:[newValue analyzeExpression]] forKey:newVariable];
    self.variableDictionary=[[NSDictionary alloc] initWithDictionary:mutable];
    [self.tableView reloadData];
    [self dismissModalViewControllerAnimated:YES];
}

- (id)initWithVariables:(NSDictionary *)variables
{
    self = [super init];
    self.variableDictionary=variables;
    return self;
}

#pragma mark - View lifecycle

- (IBAction)backToMenu:(id)sender {
    [[self presentingViewController] dismissModalViewControllerAnimated:YES];
}

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender
{
    if ([segue.identifier isEqualToString:@"Constants"]) {
        ConstantsTableViewController *constants = segue.destinationViewController;
        constants.password=[Variables password];
        constants.constants = [Variables constants];
        [constants.tableView reloadData];
    } else if ([segue.identifier equals:@"New Variable"]) {
        EditVariablesController *editVC = segue.destinationViewController;
        editVC.delegate = self;
        editVC.oldVariable=@"";
        editVC.oldValue=@"0";
    } else if ([segue.identifier equals:@"Edit Variable"]) {
        EditVariablesController *editVC = segue.destinationViewController;
        editVC.delegate = self;
        NSIndexPath *indexPath = [self.tableView indexPathForCell:sender];
        editVC.oldVariable=[[self variablesOrdered] objectAtIndex:indexPath.row];
        editVC.oldValue=[(id <NumberWrapper>)[Variables valueForStoredVariable:[self.variableDictionary objectForKey:editVC.oldVariable]] display];
    }
}

@synthesize variableDictionary=_variableDictionary;

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    // Return YES for supported orientations
    return YES;
}

#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    // Return the number of sections.
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    // Return the number of rows in the section.
    return [self.variableDictionary count];
}

- (NSArray *)variablesOrdered
{
    NSArray *outOfOrder = [self.variableDictionary allKeys];
    NSArray *inOrder = [outOfOrder sortedArrayUsingSelector:@selector(localizedCaseInsensitiveCompare:)];
    return inOrder;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *CellIdentifier = @"VariableCell";
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifier];
    }
    
    // Configure the cell...
    NSArray *titles=[self variablesOrdered];
    NSMutableArray *values = [[NSMutableArray alloc] init];
    for (NSString *variable in titles) {
        id value = [self.variableDictionary objectForKey:variable];
        NSString *valueText;
        if ([value isKindOfClass:[NSDictionary class]]) {
            valueText = [(id <NumberWrapper>)[Variables valueForStoredVariable:value] display];
        } else {
            [Variables setStarterVariables];
            self.variableDictionary=[Variables variables];
            id value = [self.variableDictionary objectForKey:variable];
            valueText=[(id <NumberWrapper>)[Variables valueForStoredVariable:value] display];
        }
        if (!valueText) {
            valueText=@"";
        }
        [values addObject:valueText];
    }
    cell.textLabel.text=[titles objectAtIndex:indexPath.row];
    cell.detailTextLabel.text=[NSString stringWithFormat:@"%@",[values objectAtIndex:indexPath.row]];
    
    return cell;
}


// Override to support conditional editing of the table view.
- (BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)indexPath
{
    // Return NO if you do not want the specified item to be editable.
    if (indexPath.row==self.variableDictionary.count) return NO;
    return YES;
}

// Override to support editing the table view.
- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle forRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (editingStyle == UITableViewCellEditingStyleDelete) {
        NSString *toDelete = [[self variablesOrdered] objectAtIndex:indexPath.row];
        [Variables deleteVariable:toDelete];
        NSMutableDictionary *mutableVariables = [[NSMutableDictionary alloc] initWithDictionary:self.variableDictionary];
        [mutableVariables removeObjectForKey:toDelete];
        NSDictionary *newVariables = [[NSDictionary alloc] initWithDictionary:mutableVariables];
        self.variableDictionary = [[NSDictionary alloc] initWithDictionary:newVariables];
        // Delete the row from the data source
        [tableView deleteRowsAtIndexPaths:[NSArray arrayWithObject:indexPath] withRowAnimation:UITableViewRowAnimationFade];
    }   
    else if (editingStyle == UITableViewCellEditingStyleInsert) {
        // Create a new instance of the appropriate class, insert it into the array, and add a new row to the table view
    }   
}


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
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    [self performSegueWithIdentifier:@"Edit Variable" sender:[tableView cellForRowAtIndexPath:indexPath]];
}

@end
