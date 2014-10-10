//
//  ProgramList.m
//  Programs
//
//  Created by Lee Danilek on 8/2/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "ProgramList.h"


@implementation ProgramList

@synthesize practical=_practical;
@synthesize conversions=_conversions;
@synthesize programList=_programList;

- (NSArray *)programList{
    if (!_programList){
        if (self.practical) {
            if (self.conversions) {
                self.programList = [[NSArray alloc] initWithObjects:@"Temperature", @"Weight", @"Speed", @"Length", @"Volume", @"Pressure", @"Duration", @"Base", nil];
            } else {//practical
                self.programList = [[NSArray alloc] initWithObjects:  @"Distance", @"Free Fall",  @"Random Number", @"Work / Rate", @"Combinatorics", @"Investment", nil];
            }
        } else {//theoretical
            NSArray *preAlg = [NSArray arrayWithObjects:@"Common Factors", @"Logarithmic Base Change", nil];
            NSArray *alg = [NSArray arrayWithObjects:@"Matrices", @"Quadratic Formula", @"System of Two Equations", @"Rational Roots", @"Monomial Roots", @"Conics", @"System of Three Equations", @"Function from Roots", @"Sequences", nil];
            NSArray *geo = [NSArray arrayWithObjects:@"Polygon Area", @"Plane", @"Vectors", nil];
            NSArray *trig = [NSArray arrayWithObjects:@"Solve Triangle", @"Pythagorean Theorem", nil];
            NSArray *stat = [NSArray arrayWithObjects:PROGRAM_NAME_DATA_SET, PROGRAM_NAME_CONFIDENCE_INTERVAL,PROGRAM_NAME_HYPOTHESIS_TEST,@"Double Lists", nil];
            NSArray *calc = [NSArray arrayWithObjects:@"Function Roots", @"Polynomial Estimate", @"Slope", PROGRAM_NAME_AREA_UNDER_CURVE, PROGRAM_NAME_MIN_MAX, PROGRAM_NAME_ANALYZE_FUNCTION, nil];
            self.programList = [[NSArray alloc] initWithObjects:preAlg, alg, geo, trig, calc, stat, nil];
            self.sectionNames=[NSArray arrayWithObjects:@"Pre Algebra", @"Algebra", @"Geometry", @"Trigonometry", @"Calculus", @"Statistics", nil];
        }
    }
    return _programList;
}

- (NSString *)description {
    NSString *setting = @"Theoretical";
    if (self.practical) {
        setting=@"Practical";
        if (_conversions) {
            setting=@"Convert";
        }
    }
    return [NSString stringWithFormat:@"%@ Program List: %@", setting, _programList];
}

#pragma mark - View lifecycle

- (IBAction)menu {
    [[self presentingViewController] dismissViewControllerAnimated:YES completion:nil];
}

- (void)viewWillAppear:(BOOL)animated
{
    if (self.practical) {
        if (_conversions) {
            self.title = @"Convert";
        } else {
            self.title = @"Practical";
        }
        //self.tableView.backgroundColor = [UIColor colorWithRed:.529 green:.915 blue:1 alpha:1];
        self.tableView.separatorColor = [UIColor colorWithRed:0 green:0 blue:1 alpha:1];
    } else {
        self.title = @"Theoretical";
        //self.tableView.backgroundColor = [UIColor colorWithRed:0 green:0 blue:.8 alpha:1];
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
    [super viewWillDisappear:animated];
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    // Return YES for supported orientations
    return YES;
}

- (NSArray *)sectionNames {
    if (!_sectionNames) {
        [self programList];
    }
    return _sectionNames;
}

#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    if (self.sectionNames) return self.sectionNames.count;
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    // Return the number of rows in the section.
    if (self.sectionNames) {
        return [[self.programList objectAtIndex:section] count];
    }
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
    if (self.sectionNames) {
        cell.textLabel.text=[[self.programList objectAtIndex:indexPath.section] objectAtIndex:indexPath.row];
    } else {
        cell.textLabel.text = [self.programList objectAtIndex:indexPath.row];
    }
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;

    if (self.practical) {
        //cell.textLabel.textColor = [UIColor colorWithRed:0 green:0 blue:.7 alpha:1];
    } else {
        //cell.textLabel.textColor = [UIColor whiteColor];
    }
    
    return cell;
}

#pragma mark - Table view delegate

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return [self.sectionNames objectAtIndex:section];
}

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if ([segue.identifier equals:@"Program"]) {
        NSIndexPath *indexClicked = sender;
        NSString *programName;
        if (self.sectionNames) {
            programName = [[self.programList objectAtIndex:indexClicked.section] objectAtIndex:indexClicked.row];
        }
        else {
            programName = [self.programList objectAtIndex:indexClicked.row];
        }
        ProgramViewController *pvc = segue.destinationViewController;
        pvc.basic=self.practical;
        pvc.convert=self.conversions;
        pvc.programName=programName;
    }
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSString *title = [tableView cellForRowAtIndexPath:indexPath].textLabel.text;
    if ([title isEqualToString:@"Matrices"]) {
        [self performSegueWithIdentifier:@"Matrices" sender:indexPath];
    } else if ([title isEqualToString:PROGRAM_NAME_DATA_SET]) {
        [self performSegueWithIdentifier:@"Lists" sender:indexPath];
    } else if ([title isEqualToString:@"Vectors"]) {
        [self performSegueWithIdentifier:@"Vectors" sender:indexPath];
    } else if ([title isEqualToString:@"Double Lists"]) {
        [self performSegueWithIdentifier:@"Double Lists" sender:indexPath];
    } else {
        [self performSegueWithIdentifier:@"Program" sender:indexPath];
    }
}

@end
