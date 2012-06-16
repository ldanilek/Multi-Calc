//
//  ProgramList.m
//  Programs
//
//  Created by Lee Danilek on 8/2/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "ProgramList.h"


@implementation ProgramList

@synthesize basic=_basic;
@synthesize conversions=_conversions;
@synthesize programList=_programList;

- (NSArray *)programList{
    if (!_programList){
        if (_basic) {
            if (_conversions) {
                self.programList = [[NSArray alloc] initWithObjects:@"Temperature", @"Weight", @"Speed", @"Length", @"Pressure", @"Duration", @"Base", nil];
            } else {//basic
                self.programList = [[NSArray alloc] initWithObjects:@"Pythagorean Theorem", @"Quadratic Formula", @"Distance Formula", @"Rational Roots", @"Common Factors", @"Random Number", @"System of Two Equations", @"Work / Rate", @"Combinatorics", @"Monomial Roots", nil];
            }
        } else {//advanced
            self.programList = [[NSArray alloc] initWithObjects:@"Solve Triangle", @"Gravity", @"Polygon Area", @"Conics",/*@"Code",*/ @"Logarithmic Base Change", @"Function Roots", @"Set Analyze", @"System of Three Equations", @"Function from Roots", @"Plane", @"Vectors", nil];
        }
    }
    return _programList;
}

- (NSString *)description {
    NSString *setting = @"Advanced";
    if (_basic) {
        setting=@"Basic";
        if (_conversions) {
            setting=@"Convert";
        }
    }
    return [NSString stringWithFormat:@"%@ Program List: %@", setting, _programList];
}

#pragma mark - View lifecycle

- (IBAction)menu {
    [[self presentingViewController] dismissModalViewControllerAnimated:YES];
}

- (void)viewWillAppear:(BOOL)animated
{
    if (self.basic) {
        if (_conversions) {
            self.title = @"Convert";
        } else {
            self.title = @"Simple Programs";
        }
        self.tableView.backgroundColor = [UIColor colorWithRed:.529 green:.915 blue:1 alpha:1];
        self.tableView.separatorColor = [UIColor colorWithRed:0 green:0 blue:1 alpha:1];
    } else {
        self.title = @"Advanced Programs";
        self.tableView.backgroundColor = [UIColor colorWithRed:0 green:0 blue:.8 alpha:1];
        self.tableView.separatorColor = [UIColor colorWithRed:0 green:0 blue:1 alpha:1];
    }
    if (self.navigationController.navigationBar.barStyle == UIBarStyleDefault) {
        [UIApplication sharedApplication].statusBarStyle=UIStatusBarStyleDefault;
    }
    [super viewWillAppear:animated];
}

- (void)viewWillDisappear:(BOOL)animated
{
    [UIApplication sharedApplication].statusBarStyle=UIStatusBarStyleBlackOpaque;
    if (!_conversions) {
        self.title = @"Programs";
    }
    [super viewWillDisappear:animated];
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    // Return YES for supported orientations
    return YES;
}

#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    // Return the number of rows in the section.
    return self.programList.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *CellIdentifier = @"ProgramListCell";
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CellIdentifier];
    }
    
    // Configure the cell...
    cell.textLabel.text = [self.programList objectAtIndex:indexPath.row];
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;

    if (_basic) {
        cell.textLabel.textColor = [UIColor colorWithRed:0 green:0 blue:.7 alpha:1];
    } else {
        cell.textLabel.textColor = [UIColor whiteColor];
    }
    
    return cell;
}

#pragma mark - Table view delegate

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if ([segue.identifier equals:@"Program"]) {
        NSIndexPath *indexClicked = sender;
        NSString *programName = [self.programList objectAtIndex:indexClicked.row];
        ProgramViewController *pvc = segue.destinationViewController;
        pvc.basic=self.basic;
        pvc.convert=self.conversions;
        pvc.programName=programName;
    }
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    [self performSegueWithIdentifier:@"Program" sender:indexPath];
}

@end
