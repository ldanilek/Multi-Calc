//
//  EditEquationSettingViewController.m
//  Multi-Calc
//
//  Created by Lee Danilek on 3/18/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "EditEquationSettingViewController.h"

@interface EditEquationSettingViewController ()

@end

@implementation EditEquationSettingViewController

@synthesize delegate=_delegate;

- (IBAction)done:(id)sender {
    [self.delegate editEquationSettingViewController:self changedEquation:self.equationToEdit toEquation:self.changedEquation];
}

- (IBAction)cancel:(id)sender {
    [self.delegate editEquationSettingViewController:self changedEquation:self.equationToEdit toEquation:self.equationToEdit];
}

@synthesize equationToEdit=_equationToEdit;

- (void)viewDidLoad
{
    [super viewDidLoad];
	// Do any additional setup after loading the view.
}

- (void)viewDidUnload
{
    [super viewDidUnload];
    // Release any retained subviews of the main view.
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    return YES;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 2;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"Hi"];
    cell.textLabel.text = [[NSArray arrayWithObjects:@"Graph", @"Table", nil] objectAtIndex:indexPath.row];
    if (indexPath.row) {
        if (self.changedEquation.table) {
            cell.accessoryType=UITableViewCellAccessoryCheckmark;
        }
    } else {
        if (self.changedEquation.graph) {
            cell.accessoryType=UITableViewCellAccessoryCheckmark;
        }
    }
    return cell;
}

@synthesize changedEquation=_changedEquation;

- (Equation *)changedEquation {
    if (!_changedEquation) {
        _changedEquation=[[Equation alloc] initWithFunction:self.equationToEdit.functionString variable:self.equationToEdit.variable];
        _changedEquation.table=self.equationToEdit.table;
        _changedEquation.graph=self.equationToEdit.graph;
    }
    return _changedEquation;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView cellForRowAtIndexPath:indexPath];
    if (indexPath.row) {//table
        self.changedEquation.table=!self.changedEquation.table;
    } else {
        self.changedEquation.graph=!self.changedEquation.graph;
    }
    if (cell.accessoryType==UITableViewCellAccessoryCheckmark) {
        cell.accessoryType=UITableViewCellAccessoryNone;
    } else {
        cell.accessoryType=UITableViewCellAccessoryCheckmark;
    }
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
}

@end
