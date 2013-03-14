//
//  EditEquationSettingViewController.m
//  Multi-Calc
//
//  Created by Lee Danilek on 3/18/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "EditEquationSettingViewController.h"
#import "UIColor+Convenience.h"

@interface EditEquationSettingViewController ()

@end

@implementation EditEquationSettingViewController

@synthesize delegate=_delegate;
@synthesize colorPicker = _colorPicker;

- (IBAction)done:(id)sender {
    [self.delegate editEquationViewController:self changedEquation:self.equationToEdit toEquation:self.changedEquation];
}

- (IBAction)cancel:(id)sender {
    [self.delegate editEquationViewController:self changedEquation:self.equationToEdit toEquation:self.equationToEdit];
}

- (IBAction)colorChanged:(UISegmentedControl *)sender {
    UIColor *newColor = [UIColor colorForName:[sender titleForSegmentAtIndex:sender.selectedSegmentIndex]];
    self.changedEquation.color=newColor;
}

@synthesize equationToEdit=_equationToEdit;

- (void)viewDidLoad
{
    [super viewDidLoad];
	// Do any additional setup after loading the view.
}

- (void)viewDidUnload
{
    [self setColorPicker:nil];
    [super viewDidUnload];
    // Release any retained subviews of the main view.
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    return YES;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 3;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (void)viewWillAppear:(BOOL)animated {
    NSString *colorName = [self.changedEquation.color name];
    for (int index=0; index<self.colorPicker.numberOfSegments; index++) {
        NSString *segmentName = [self.colorPicker titleForSegmentAtIndex:index];
        if ([segmentName equals:colorName]) {
            self.colorPicker.selectedSegmentIndex=index;
        }
    }
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"Hi"];
    NSString *displayInfoString = @"Display Special Points";//can be anything
    cell.textLabel.text = [[NSArray arrayWithObjects:@"Graph", @"Table", displayInfoString, nil] objectAtIndex:indexPath.row];
    if (indexPath.row==1) {
        if (self.changedEquation.table) {
            cell.accessoryType=UITableViewCellAccessoryCheckmark;
        }
    } else if (indexPath.row==0) {
        if (self.changedEquation.graph) {
            cell.accessoryType=UITableViewCellAccessoryCheckmark;
        }
    } else if (indexPath.row==2) {
        if (self.changedEquation.displayInfo) {
            cell.accessoryType=UITableViewCellAccessoryCheckmark;
        }
    }
    return cell;
}

@synthesize changedEquation=_changedEquation;

- (Equation *)changedEquation {
    if (!_changedEquation) {
        _changedEquation=[Equation equationForDictionary:[self.equationToEdit archiveCopy]];
    }
    return _changedEquation;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView cellForRowAtIndexPath:indexPath];
    if (indexPath.row==1) {//table
        self.changedEquation.table=!self.changedEquation.table;
    } else if (indexPath.row==0) {
        self.changedEquation.graph=!self.changedEquation.graph;
    } else if (indexPath.row==2) {//display info
        self.changedEquation.displayInfo=!self.changedEquation.displayInfo;
    }
    if (cell.accessoryType==UITableViewCellAccessoryCheckmark) {
        cell.accessoryType=UITableViewCellAccessoryNone;
    } else {
        cell.accessoryType=UITableViewCellAccessoryCheckmark;
    }
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
}

@end
