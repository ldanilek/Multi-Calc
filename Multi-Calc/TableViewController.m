//
//  TableViewController.m
//  Multi-Calc
//
//  Created by Lee Danilek on 3/21/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "TableViewController.h"
#import "NSArray+Convenience.h"
#import "Equation.h"

@interface TableViewController () <UITableViewDelegate, UITableViewDataSource>

@end

@implementation TableViewController
@synthesize tableViews=_tableViews;
@synthesize delegate=_delegate;
@synthesize tablesScrollView;
@synthesize equations=_equations;
@synthesize brain=_brain;
@synthesize length=_length;

- (void)setEquations:(NSArray *)equations {
    if ([equations allObjectsPass:^(id object) {return [object isKindOfClass:[Equation class]];}]) {
        _equations=equations;
    }
}

- (void)reloadEquations {
    _equations=[self.brain tableEquations];
}

- (NSArray *)equations {
    if (!_equations) {
        [self reloadEquations]; 
    }
    return _equations;
}

- (void)setTableViews:(NSArray *)tableViews {
    if ([tableViews allObjectsPass:^(id object) {return [object isKindOfClass:[UITableView class]];}]) {
        _tableViews=tableViews;
    }
}

- (NSArray *)tableViews {
    if (!_tableViews) {
        NSMutableArray *tableViews = [[NSMutableArray alloc] initWithCapacity:self.equations.count];
        double width = 150;
        UITableView *xTableView = [[UITableView alloc] initWithFrame:CGRectMake(0, 0, width, self.tablesScrollView.bounds.size.height) style:UITableViewStylePlain];
        [tableViews addObject:xTableView];
        for (int n=1; n<=self.equations.count; n++) {
            CGRect frame = CGRectMake(width*n, 0, width, self.tablesScrollView.bounds.size.height);
            UITableView *tableView = [[UITableView alloc] initWithFrame:frame style:UITableViewStylePlain];
            [tableViews addObject:tableView];
        }
        _tableViews=[NSArray arrayWithArray:tableViews];
        for (UITableView *tableView in _tableViews) {
            tableView.delegate=self;
            tableView.dataSource=self;
            [self.tablesScrollView addSubview:tableView];
        }
    }
    return _tableViews;
}

- (void)viewDidLoad
{
    self.length=5;
    [self tableViews];
    [super viewDidLoad];
	// Do any additional setup after loading the view.
}

- (void)viewDidUnload
{
    [self setTablesScrollView:nil];
    [super viewDidUnload];
    // Release any retained subviews of the main view.
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    CGPoint contentOffset = scrollView.contentOffset;
    for (UITableView *tableview in self.tableViews) {
        tableview.contentOffset=contentOffset;
    }
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.length;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    int tableViewIndex = [self.tableViews indexOfObject:tableView]-1;
    Equation *equation = [[Equation alloc] initWithFunction:@"x" variable:@"x"];
    if (tableViewIndex>=0) {
        equation = [self.equations objectAtIndex:tableViewIndex];
    }
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:equation.functionString];
    if (!cell) {
        cell=[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:equation.functionString];
    }
    NSNumberFormatter *numberformatter = [[NSNumberFormatter alloc] init];
    numberformatter.maximumSignificantDigits=[_delegate valueForSettingTitle:@"Round Decimal Place"];
    cell.textLabel.text=[numberformatter stringFromNumber:[NSNumber numberWithDouble:equation.function(indexPath.row)]];
    return cell;
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    return YES;
}

- (IBAction)menu:(id)sender {
    [self.delegate dismissModalViewControllerAnimated:YES];
}

- (IBAction)refresh:(id)sender {
    [self reloadEquations];
}
@end
