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
#import "NSArray+Convenience.h"
#import "UIColor+Convenience.h"
#import "UIViewController+Convenience.h"

@interface EquationsTableViewController () <UIAlertViewDelegate>

@property (nonatomic, strong) CalculatorBrain *brain;

@end

@implementation EquationsTableViewController

- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex {
    if (buttonIndex==[alertView cancelButtonIndex]) {
        NSIndexPath *indexPathOfSelectedCell = [self.tableView indexPathForSelectedRow];
        [self.tableView deselectRowAtIndexPath:indexPathOfSelectedCell animated:YES];
    }
}

- (void)alertViewCancel:(UIAlertView *)alertView {
    NSIndexPath *indexPathOfSelectedCell = [self.tableView indexPathForSelectedRow];
    [self.tableView deselectRowAtIndexPath:indexPathOfSelectedCell animated:YES];
}

@synthesize brain=_brain;

+ (NSArray *)arrayOfKindsOfEquations {
    return [NSArray arrayWithObjects:@"Function", @"Parametric", @"Polar", @"Implicit", @"Statistics Plot", nil];
}

//#define SHOULD_NOT_RELOAD_EQUATIONS @"don't reload equations"

- (void)viewDidLoad
{
    [super viewDidLoad];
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
    NSArray *equationsForType = [self.brain equationsOfClass:[Equation classForTitle:titleOfSection]];
    return [equationsForType count]+1;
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
    if (!oldEquation.functionString.length) {
        newEquation.color=[UIColor anyColor];
    }
    [self.brain replaceEquation:oldEquation withEquation:newEquation];
    if ([self presentedViewController]) {
        if (BETA_TESTING) {
            [TestFlight passCheckpoint:@"Finished Changing Equation Settings"];
        }
        [self dismissModalViewControllerAnimated:YES];
    }
    if (![[self.navigationController.viewControllers lastObject] isEqual:self]) {
        if (BETA_TESTING) {
            [TestFlight passCheckpoint:@"Finished Editing Equation"];
        }
        [self.navigationController popViewControllerAnimated:YES];
    }
    [self.tableView reloadData];
}

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    NSIndexPath *indexPath = sender;
    if ([segue.identifier equals:@"Edit Equation Settings"]) {
        if (BETA_TESTING) {
            [TestFlight passCheckpoint:@"Edited an Equation's Settings"];
        }
        EditEquationSettingViewController *editvc = segue.destinationViewController;
        NSArray *equations = [self.brain equationsOfClass:[Equation classForTitle:[self tableView:self.tableView titleForHeaderInSection:indexPath.section]]];
        Equation *equation = [equations objectAtIndex:indexPath.row];
        editvc.equationToEdit=equation;
        editvc.delegate=self;
    } else if ([segue.identifier equals:@"Edit Equation"]) {
        EquationEditViewController *editvc = segue.destinationViewController;
        
        NSString *title = [self.tableView cellForRowAtIndexPath:indexPath].textLabel.text;
        
        Class typeOfCellTapped = [Equation classForTitle:[self tableView:self.tableView titleForHeaderInSection:indexPath.section]];
        
        if ([title containsString:@"New"]||[title containsString:@"Add"]) {
            Class typeOfNewEquation = typeOfCellTapped;
            editvc.equationToEdit=[[typeOfNewEquation alloc] initWithFunction:@""];
        } else {
            NSArray *equations = [self.brain equationsOfClass:typeOfCellTapped];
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

- (BOOL)shouldAutorotate {
    return YES;
}

#ifdef __IPHONE_6_0

- (NSUInteger)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskAll;
}
#endif

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *CellIdentifier = @"EquationCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (!cell) {
        cell=[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:CellIdentifier];
    }
    
    NSArray *equations = [self.brain equationsOfClass:[Equation classForTitle:[self tableView:tableView titleForHeaderInSection:indexPath.section]]];
    if (indexPath.row<equations.count) {
        Equation *equation = [equations objectAtIndex:indexPath.row];
        NSString *title = [equation functionDescription];
        UIColor *color = equation.color;
        cell.textLabel.textColor=color;
        cell.textLabel.text=title;
        cell.accessoryType=UITableViewCellAccessoryDetailDisclosureButton;
    } else {
        cell.accessoryType=UITableViewCellAccessoryDisclosureIndicator;
        cell.textLabel.textColor=[UIColor blackColor];
        switch (indexPath.section) {
            case 0:
                cell.textLabel.text=@"New Function Equation";
                break;
                
            case 1:
                cell.textLabel.text=@"New Parametric Equation";
                break;
                
            case 2:
                cell.textLabel.text=@"New Polar Equation";
                break;
                
            case 3:
                cell.textLabel.text=@"New Implicit Equation";
                break;
            case 4:
                cell.textLabel.text=@"New Stat Plot";
            default:
                break;
        }
    }
    
    return cell;
}

- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle forRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSArray *equations = [self.brain equationsOfClass:[Equation classForTitle:[self tableView:tableView titleForHeaderInSection:indexPath.section]]];
    Equation *equation = [equations objectAtIndex:indexPath.row];
    if (editingStyle == UITableViewCellEditingStyleDelete) {
        Equation *toDelete = equation;
        [self.brain removeEquation:toDelete];
        // Delete the row from the data source
        [tableView deleteRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationFade];
    }
}

- (BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)indexPath {
    NSArray *equations = [self.brain equationsOfClass:[Equation classForTitle:[self tableView:tableView titleForHeaderInSection:indexPath.section]]];
    return equations.count!=indexPath.row;
}

#pragma mark - Table view delegate

- (BOOL)shouldPerformSegueWithIdentifier:(NSString *)identifier sender:(id)sender {
    if ([identifier equals:@"Edit Equation"]) {
        return (self.interfaceOrientation==UIInterfaceOrientationPortraitUpsideDown||self.interfaceOrientation==UIInterfaceOrientationPortrait);
    }
    return YES;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (self.interfaceOrientation==UIInterfaceOrientationPortraitUpsideDown||self.interfaceOrientation==UIInterfaceOrientationPortrait||[[[UILabel alloc] init] respondsToSelector:@selector(attributedText)]) {
        [self performSegueWithIdentifier:@"Edit Equation" sender:indexPath];
    } else {
        [self orientationNotSupportedAlertWithMessage:@"Please turn device upright or upside-down to edit equation"];
    }
}

@end
