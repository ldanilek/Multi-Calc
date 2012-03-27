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
@synthesize max=_max;
@synthesize min=_min;
@synthesize increment=_increment;

- (int)length {
    int length = floor((self.max-self.min)/self.increment);
    return length+1;//add one to accomidate index change to counting numbers
}

- (double)xForIndex:(unsigned int)index {
    return self.min+index*self.increment;
}

- (CalculatorBrain *)brain {
    if (!_brain) {
        _brain=[[CalculatorBrain alloc] init];
        _brain.delegate=self.delegate;
    }
    return _brain;
}

- (void)setEquations:(NSArray *)equations {
    if ([equations allObjectsPass:^(id object) {return [object isKindOfClass:[Equation class]];}]) {
        _equations=equations;
    } else if (!equations) {
        _equations=nil;
    }
}

- (void)reloadEquations {
    self.equations=[[self.brain tableEquations] convertToEquations];
    if (_tableViews) [self.tableViews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    self.tableViews=nil;
    [self tableViews];
    [self.tableViews makeObjectsPerformSelector:@selector(reloadData)];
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
    } else if (!tableViews) {
        _tableViews=nil;
    }
}

- (NSArray *)tableViews {
    BOOL notLoadedYet = !_tableViews;
    if (notLoadedYet) {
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
        self.tablesScrollView.contentSize=CGSizeMake(width*tableViews.count, self.tablesScrollView.bounds.size.height/2);
    }
    return _tableViews;
}

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    [[[[segue destinationViewController] viewControllers] lastObject] setDelegate:self.delegate];
}

- (void)scrollViewDidScrollToTop:(UIScrollView *)scrollView {
    for (UIScrollView *scrollView in self.tableViews) {
        scrollView.contentOffset=CGPointZero;
    }
}

- (BOOL)scrollViewShouldScrollToTop:(UIScrollView *)scrollView {
    for (UIScrollView *scrollView in self.tableViews) {
        scrollView.contentOffset=CGPointZero;
    }
    return YES;
}

- (void)setDelegate:(UIViewController<CalculatorViewControllerDelegateProtocol> *)delegate {
    self.min=[delegate valueForSettingTitle:@"Table Minimum"];
    self.max=[delegate valueForSettingTitle:@"Table Maximum"];
    self.increment=[delegate valueForSettingTitle:@"Table Increment"];
    _delegate=delegate;
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
}

- (void)viewDidLoad
{
    [super viewDidLoad];
	// Do any additional setup after loading the view.
}

- (void)viewDidUnload
{
    [self.tableViews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    [self setTableViews:nil];
    [self setTablesScrollView:nil];
    [super viewDidUnload];
    // Release any retained subviews of the main view.
}

- (void)viewWillAppear:(BOOL)animated {
    [self reloadEquations];
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    if ([scrollView isKindOfClass:[UITableView class]]) {
        CGPoint contentOffset = scrollView.contentOffset;
        for (UITableView *tableview in self.tableViews) {
            tableview.contentOffset=contentOffset;
        }
    }
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    int tableViewIndex = [self.tableViews indexOfObject:tableView]-1;
    if (tableViewIndex>=0) {
        Equation *equation = [self.equations objectAtIndex:tableViewIndex];
        if (equation.type==EquationTypeParametric) {
            return [NSString stringWithFormat:@"X=%@, Y=%@", equation.functionString, equation.functionYString];
        } else if (equation.type==EquationTypePolar) {
            return [NSString stringWithFormat:@"r=%@",equation.functionString];
        } else {
            return [NSString stringWithFormat:@"Y=%@", equation.functionString];
        }
    } else {
        return [NSString stringWithFormat:@"x, t, %@", THETA];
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
    int decimalPlaces = [_delegate valueForSettingTitle:@"Round Decimal Place"];
    numberformatter.maximumFractionDigits=decimalPlaces;
    double value = equation.function([self xForIndex:indexPath.row]);
    if (equation.type==EquationTypeParametric) {
        double yValue = equation.functionY([self xForIndex:indexPath.row]);
        if (value==NIL_VALUE||yValue==NIL_VALUE) {
            cell.textLabel.text=@"Invalid";
        } else {
            cell.textLabel.text=[NSString stringWithFormat:@"%@, %@", [numberformatter stringFromNumber:[NSNumber numberWithDouble:value]], [numberformatter stringFromNumber:[NSNumber numberWithDouble:yValue]]];
        }
    } else {
        if (value==NIL_VALUE) {
            cell.textLabel.text=@"Invalid";
        } else {
            cell.textLabel.text=[numberformatter stringFromNumber:[NSNumber numberWithDouble:value]];
        }
    }
    cell.textLabel.textColor=equation.color;
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView cellForRowAtIndexPath:indexPath];
    [self.delegate setVariable:@"Ans" toValue:[cell.textLabel.text analyzeExpressionDelegate:self.delegate]];
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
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
    [self.tableViews makeObjectsPerformSelector:@selector(reloadData)];
}
@end
