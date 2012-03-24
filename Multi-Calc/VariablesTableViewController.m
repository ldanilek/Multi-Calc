//
//  VariablesTableViewController.m
//  Calculator
//
//  Created by Lee Danilek on 9/18/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "VariablesTableViewController.h"
#import "ConstantsTableViewController.h"


@implementation VariablesTableViewController

- (void)editVariableController:(EditVariablesController *)evc changedVariable:(NSString *)variable toVariable:(NSString *)newVariable andValue:(NumberValue)value toValue:(NumberValue)newValue
{
    [self.delegate deleteVariable:variable];
    [self.delegate setVariable:newVariable toValue:newValue];
    NSMutableDictionary *mutable = [[NSMutableDictionary alloc] initWithDictionary:self.variableDictionary];
    [mutable removeObjectForKey:variable];
    [mutable setObject:[NSString displayOfValue:newValue delegate:self.delegate] forKey:newVariable];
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

- (id)initWithStyle:(UITableViewStyle)style
{
    self = [super initWithStyle:style];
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

- (IBAction)constantViewControllerAdd {
    ConstantsTableViewController *constantvc = [[ConstantsTableViewController alloc] init];
    constantvc.delegate = (id <VariablesProtocol>)self;
    constantvc.password=[self.delegate password];
    constantvc.constants = [self.delegate constants];
    //constantvc.font=[self.tableView cellForRowAtIndexPath:[NSIndexPath indexPathForRow:1 inSection:1]].textLabel.font;
    UINavigationController *navcon = [[UINavigationController alloc] initWithRootViewController:constantvc];
    [self presentModalViewController:navcon animated:YES];
}

- (IBAction)backToMenu:(id)sender {
    [self.delegate dismissModalViewControllerAnimated:YES];
}

- (void)viewDidLoad
{
    [super viewDidLoad];
}

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender
{
    if ([segue.identifier isEqualToString:@"Constants"]) {
        ConstantsTableViewController *constants = segue.destinationViewController;
        constants.delegate = (id <VariablesProtocol>)self;
        constants.password=[self.delegate password];
        constants.constants = [self.delegate constants];
        [constants.tableView reloadData];
    } else if ([segue.identifier equals:@"New Variable"]) {
        EditVariablesController *editVC = segue.destinationViewController;
        editVC.delegate = self;
        editVC.oldVariable=@"";
        editVC.oldValue=value(0);
    } else if ([segue.identifier equals:@"Edit Variable"]) {
        EditVariablesController *editVC = segue.destinationViewController;
        editVC.delegate = self;
        NSIndexPath *indexPath = [self.tableView indexPathForCell:sender];
        editVC.oldVariable=[[self variablesOrdered] objectAtIndex:indexPath.row];
        editVC.oldValue=[[self.variableDictionary objectForKey:editVC.oldVariable] analyzeExpressionDelegate:self.delegate];
    } else if ([segue.identifier equals:@"Settings"]) {
        [[[segue.destinationViewController viewControllers] lastObject] setDelegate:self.delegate];
    }
}

- (IBAction)newVariable
{
    EditVariablesController *editVC = [[EditVariablesController alloc] init];
    editVC.delegate = self;
    editVC.oldVariable=@"";
    editVC.oldValue=value(0);
    [self.navigationController pushViewController:editVC animated:YES];
}

@synthesize variableDictionary;

- (void)dealloc
{/*
    [variableDictionary release];
    [super dealloc];*/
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
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    // Return the number of rows in the section.
    return [self.variableDictionary count]+1;
}

- (NSArray *)variablesOrdered
{
    NSArray *outOfOrder = [self.variableDictionary allKeys];
    NSArray *inOrder = [outOfOrder sortedArrayUsingSelector:@selector(localizedCaseInsensitiveCompare:)];
    inOrder = [inOrder arrayByAddingObject:@""];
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
        NSString *valueText = [self.variableDictionary objectForKey:variable];
        if (!valueText) {
            valueText=@"";
        }
        [values addObject:valueText];
    }
    cell.textLabel.text=[titles objectAtIndex:indexPath.row];
    cell.detailTextLabel.text=[NSString stringWithFormat:@"%@",[values objectAtIndex:indexPath.row]];
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    
    return cell;
}


// Override to support conditional editing of the table view.
- (BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)indexPath
{
    // Return NO if you do not want the specified item to be editable.
    if (indexPath.row==self.variableDictionary.count) return NO;
    return YES;
}

@synthesize delegate;

// Override to support editing the table view.
- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle forRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (editingStyle == UITableViewCellEditingStyleDelete) {
        NSString *toDelete = [[self variablesOrdered] objectAtIndex:indexPath.row];
        [self.delegate deleteVariable:toDelete];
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
    [self performSegueWithIdentifier:@"Edit Variable" sender:[tableView cellForRowAtIndexPath:indexPath]];
}

@end
