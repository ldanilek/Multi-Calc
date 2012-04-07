//
//  EquationsTableViewController.m
//  Multi-Calc
//
//  Created by Lee Danilek on 3/17/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "EquationsTableViewController.h"
#import "CalculatorBrain.h"
#import "NSString+ConvenienceString.h"
#import "Equation.h"

@interface EquationsTableViewController ()

@property (nonatomic, strong) CalculatorBrain *brain;

@end

@implementation EquationsTableViewController
/*
- (NSArray *)tableViewXValues {
    NSMutableArray *toAddTo = [[NSMutableArray alloc] init];
    double start = [self.delegate valueForSettingTitle:@"Table Minimum"];
    double end = [self.delegate valueForSettingTitle:@"Table Maximum"];
    double increase = [self.delegate valueForSettingTitle:@"Table Increment"];
    for (double n=start; n<=end; n+=increase) {
        //start = [self.delegate valueForSettingTitle:@"X Minimum"];
        [toAddTo addObject:[NSNumber numberWithDouble:n]];
    }
    return [toAddTo copy];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    int amount = [[self tableViewXValues] count];
    return amount;
}

#define IPHONE_OFFSET_TABLE_LABELS 50
#define LABELS_HEIGHT 30
#define LABELS_WIDTH 50
#define LABELS_TOP_DISTANCE 5

- (NSString *)analyzeNumber:(double)number//for table
{
    double value = number;
    if (value!=NIL_VALUE) {
        return [NSString stringWithFormat:@"%g", Round(value, [self.delegate valueForSettingTitle:@"Round Decimal Place"])];
    } else {
        return @"";
    }
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section
{
    NSString *spaces = @"      ";
    NSString *startingSpace = @"";
    if (UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad) {
        spaces = @"               ";
        startingSpace = @"                                     ";
    }
    if ([self.delegate valueForSettingTitle:@"Function"]) {
        return [NSString stringWithFormat:@"%@x%@y1%@y2%@y3%@y4%@y5",startingSpace, spaces, spaces, spaces, spaces,spaces];
    } else if ([self.delegate valueForSettingTitle:@"Parametric"]) {
        return [NSString stringWithFormat:@"%@t%@x1%@y1%@x2%@y2",startingSpace, spaces, spaces, spaces, spaces];
    } else if ([self.delegate valueForSettingTitle:@"Polar"]) {
        return [NSString stringWithFormat:@"%@θ%@r1%@r2%@r3%@r4%@r5",startingSpace, spaces, spaces, spaces, spaces,spaces];
    } else {
        return @"";
    }
}
*/

@synthesize brain=_brain;

+ (NSArray *)arrayOfKindsOfEquations {
    return [NSArray arrayWithObjects:@"Function", @"Parametric", @"Polar", nil];
}

- (void)viewDidLoad
{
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

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    return YES;
}

#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return [[self.class arrayOfKindsOfEquations] count];
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return [[self.class arrayOfKindsOfEquations] objectAtIndex:section];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    NSString *titleOfSection = [[self.class arrayOfKindsOfEquations] objectAtIndex:section];
    NSArray *equationsForType = [self.brain equationsForType:[Equation equationTypeForTitle:titleOfSection]];
    return [equationsForType count];
}

- (IBAction)backToMenu:(id)sender {
    [[self presentingViewController] dismissModalViewControllerAnimated:YES];
}

- (CalculatorBrain *)brain {
    if (!_brain) {
        _brain=[[CalculatorBrain alloc] init];
    }
    return _brain;
}

- (void)editEquationViewController:(id)editViewController changedEquation:(Equation *)oldEquation toEquation:(Equation *)newEquation {
    [self.brain removeEquation:oldEquation];
    [self.brain storeEquation:newEquation];
    if ([self presentedViewController]) {
        [self dismissModalViewControllerAnimated:YES];
    }
    if (![[self.navigationController.viewControllers lastObject] isEqual:self]) {
        [self.navigationController popViewControllerAnimated:YES];
    }
    [self.tableView reloadData];
}

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    NSIndexPath *indexPath = sender;
    if ([segue.identifier equals:@"Edit Equation Settings"]) {
        EditEquationSettingViewController *editvc = segue.destinationViewController;
        NSArray *equations = [self.brain equationsForType:[Equation equationTypeForTitle:[self tableView:self.tableView titleForHeaderInSection:indexPath.section]]];
        Equation *equation = [equations objectAtIndex:indexPath.row];
        editvc.equationToEdit=equation;
        editvc.delegate=self;
    } else if ([segue.identifier equals:@"Edit Equation"]) {
        EquationEditViewController *editvc = segue.destinationViewController;
        if ([indexPath isKindOfClass:[UIBarButtonItem class]]) {
            editvc.equationToEdit=[[Equation alloc] initWithFunction:@"" variable:@"x"];
        } else {
            NSArray *equations = [self.brain equationsForType:[Equation equationTypeForTitle:[self tableView:self.tableView titleForHeaderInSection:indexPath.section]]];
            Equation *equation = [equations objectAtIndex:indexPath.row];
            editvc.equationToEdit=equation;
        }
        editvc.delegate=self;
    }
}

- (void)tableView:(UITableView *)tableView accessoryButtonTappedForRowWithIndexPath:(NSIndexPath *)indexPath {
    //NSString *function = [tableView cellForRowAtIndexPath:indexPath].textLabel.text;
    [self performSegueWithIdentifier:@"Edit Equation Settings" sender:indexPath];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *CellIdentifier = @"EquationCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (!cell) {
        cell=[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:CellIdentifier];
    }
    cell.accessoryType=UITableViewCellAccessoryDetailDisclosureButton;
    NSArray *equations = [self.brain equationsForType:[Equation equationTypeForTitle:[self tableView:tableView titleForHeaderInSection:indexPath.section]]];
    Equation *equation = [equations objectAtIndex:indexPath.row];
    NSString *title = [equation functionDescription];
    UIColor *color = equation.color;
    cell.textLabel.textColor=color;
    cell.textLabel.text=title;
    
    return cell;
}

- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle forRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSArray *equations = [self.brain equationsForType:[Equation equationTypeForTitle:[self tableView:tableView titleForHeaderInSection:indexPath.section]]];
    Equation *equation = [equations objectAtIndex:indexPath.row];
    if (editingStyle == UITableViewCellEditingStyleDelete) {
        Equation *toDelete = equation;
        [self.brain removeEquation:toDelete];
        // Delete the row from the data source
        [tableView deleteRowsAtIndexPaths:[NSArray arrayWithObject:indexPath] withRowAnimation:UITableViewRowAnimationFade];
    } 
}
#pragma mark - Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    [self performSegueWithIdentifier:@"Edit Equation" sender:indexPath];
}

@end
