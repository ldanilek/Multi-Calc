//
//  RotatableTableViewController.m
//  Multi-Calc
//
//  Created by Lee Danilek on 2/19/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import "VariablePickerTableViewController.h"
#import "MultiCalcProtocol.h"
#import "Variables.h"

@interface VariablePickerTableViewController ()

@property (weak, nonatomic) IBOutlet UITableView *variablesTableView;
@property (weak, nonatomic) IBOutlet UITableView *constantsTableView;
- (IBAction)cancel:(id)sender;
@property (strong, nonatomic) NSDictionary *variables;
@property (strong, nonatomic) NSDictionary *constants;

@end

@implementation VariablePickerTableViewController

@synthesize variables=_variables;
@synthesize constants=_constants;
@synthesize variablesTableView;
@synthesize constantsTableView;
#pragma mark - View lifecycle

- (NSDictionary *)variables {
    if (!_variables) {
        _variables=[Variables variables];
    }
    return _variables;
}

- (NSDictionary *)constants {
    if (!_constants) {
        _constants=[Variables constants];
    }
    return _constants;
}

- (void)viewDidUnload
{
    [self setVariablesTableView:nil];
    [self setConstantsTableView:nil];
    [super viewDidUnload];
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    return YES;
}

- (IBAction)cancel:(id)sender {
    [[self presentingViewController] dismissModalViewControllerAnimated:YES];
}


- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if ([tableView isEqual:self.variablesTableView]) {
        return [self.variables count];
    } else {
        return [self.constants count];
    }
}

- (int)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    if ([tableView isEqual:self.constantsTableView]) {
        return @"Constants";
    } else {
        return @"Variables";
    }
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellIdentifier = @"ConstVarCell";
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    if (cell == nil) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:cellIdentifier];
    }
    NSDictionary *dict = [self variables];
    if ([tableView isEqual:self.constantsTableView]) dict = [self constants];
    NSArray *organized = [[dict allKeys] sortedArrayUsingSelector:@selector(localizedCaseInsensitiveCompare:)];
    NSString *varorconst = [organized objectAtIndex:indexPath.row];
    NSString *value = [dict objectForKey:varorconst];
    cell.textLabel.text = varorconst;
    cell.detailTextLabel.text=[NSString stringWithFormat:@"%@", value];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *tappedCell = [tableView cellForRowAtIndexPath:indexPath];
    NSString *value = [tappedCell detailTextLabel].text;
    NSString *varorconst = [tappedCell textLabel].text;
    [(UIViewController <VariablePickerPresenterProtocol>*)[self presentingViewController] variablePicker:self pickedVariableOrConstant:varorconst withValue:value];
}


@end
