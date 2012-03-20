//
//  RotatableTableViewController.m
//  Multi-Calc
//
//  Created by Lee Danilek on 2/19/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import "VariablePickerTableViewController.h"
#import "MultiCalcProtocol.h"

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


- (void)setDelegate:(id<MathematicAnalyzationDelegate, VariablesDelegateProtocol>)delegate
{
    self.variables=[delegate variables];
    self.constants=[delegate constants];
}

- (void)didReceiveMemoryWarning
{
    // Releases the view if it doesn't have a superview.
    [super didReceiveMemoryWarning];
    
    // Release any cached data, images, etc that aren't in use.
}

#pragma mark - View lifecycle

- (void)viewDidLoad
{
    [super viewDidLoad];
}

- (void)viewDidUnload
{
    [self setVariablesTableView:nil];
    [self setConstantsTableView:nil];
    [super viewDidUnload];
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
