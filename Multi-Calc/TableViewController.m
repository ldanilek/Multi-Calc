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
#import "Variables.h"
#import "CalculatorBrain.h"
#import "MultiCalcProtocol.h"
#import "NumberValue.h"
#import "Setting.h"
#import "NSString+ConvenienceString.h"
#import "NSString+MathematicAnalyzation.h"

@interface TableViewController () <UITableViewDelegate, UITableViewDataSource, UITextFieldDelegate, UIAlertViewDelegate, UIActionSheetDelegate>

@end

@implementation TableViewController
@synthesize tableViews=_tableViews;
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

//if negative, custom independent variable
- (double)xForIndex:(int)index {
    if (index<0) {
        return self.customIndependent;
    }
    return self.min+index*self.increment;
}

- (CalculatorBrain *)brain {
    if (!_brain) {
        _brain=[[CalculatorBrain alloc] init];
    }
    return _brain;
}

- (void)setEquations:(NSArray *)equations {
    if ([equations allObjectsAreOfClass:[Equation class]]) {
        _equations=equations;
    } else if (!equations) {
        _equations=nil;
    }
}

- (void)reloadEquations {
    self.equations=[self.brain tableEquations];
    if (_tableViews) {
        [self.tableViews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    }
    
    self.tableViews=nil;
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

#define TABLE_OFFSET 33

- (UILabel *)labelForSectionHeaderOfEquation:(Equation *)equation {
    NSString *text = [self sectionHeaderForEquation:equation];
    if (!equation) {
        text=[@"x, t, " stringByAppendingString:THETA];
    }
    UIFont *font = [UIFont boldSystemFontOfSize:18];
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(TABLE_OFFSET, 0, [text sizeWithFont:font].width , [text sizeWithFont:font].width)];
    label.backgroundColor=[UIColor lightGrayColor];
    if (equation) {
        label.textColor=equation.color;
    }
    label.text=text;
    label.font=font;
    return label;
}

- (double)widthOfEquation:(Equation *)equation {
    UILabel *headerLabel = [self labelForSectionHeaderOfEquation:equation];
    double maxWidth = headerLabel.bounds.size.width+headerLabel.bounds.origin.x;
    maxWidth+=40;
    return maxWidth;
}

- (NSArray *)tableViews {
    if (!_tableViews) {
        double independentVariableWidth = self.tablesScrollView.frame.origin.x-2;
        NSMutableArray *tableViews = [[NSMutableArray alloc] initWithCapacity:self.equations.count];
        UITableView *xTableView = [[UITableView alloc] initWithFrame:CGRectMake(0, self.tablesScrollView.frame.origin.y, independentVariableWidth, self.tablesScrollView.bounds.size.height) style:UITableViewStylePlain];
        
        xTableView.delegate=self;
        xTableView.dataSource=self;
        xTableView.showsVerticalScrollIndicator=NO;
        [self.view addSubview:xTableView];
        
        [tableViews addObject:xTableView];
        double width = 0;
        for (Equation *equation in self.equations) {
            double equationWidth = [self widthOfEquation:equation];
            CGRect frame = CGRectMake(width, 0, equationWidth, self.tablesScrollView.bounds.size.height);
            UITableView *tableView = [[UITableView alloc] initWithFrame:frame style:UITableViewStylePlain];
            
            tableView.delegate=self;
            tableView.dataSource=self;
            [self.tablesScrollView addSubview:tableView];
            
            [tableViews addObject:tableView];
            width+=equationWidth+1;
        }
        _tableViews=[tableViews copy];
        self.tablesScrollView.contentSize=CGSizeMake(width, 2);
    }
    return _tableViews;
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:YES];
}

- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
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

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
}

- (void)viewDidLoad
{
    [self.tablesScrollView setDelegate:self];
    self.tablesScrollView.scrollsToTop=NO;
    self.min=[Setting valueForSettingTitle:@"Table Minimum"];
    self.max=[Setting valueForSettingTitle:@"Table Maximum"];
    self.increment=[Setting valueForSettingTitle:@"Table Increment"];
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
    [super viewWillAppear:animated];
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    if ([scrollView isKindOfClass:[UITableView class]]) {
        CGPoint contentOffset = scrollView.contentOffset;
        for (UITableView *tableview in self.tableViews) {
            tableview.contentOffset=contentOffset;
        }
        
    }
}

@synthesize customIndependent=_customIndependent;

- (NSString *)sectionHeaderForEquation:(Equation *)equation {
    if ([equation isKindOfClass:[ParametricEquation class]]) {
        return [NSString stringWithFormat:@" X=%@, Y=%@ ", equation.functionString, [(ParametricEquation *)equation functionYString]];
    } else if ([equation isKindOfClass:[PolarEquation class]]) {
        return [NSString stringWithFormat:@" r=%@ ",equation.functionString];
    } else if ([equation isKindOfClass:[ImplicitEquation class]]) {
        return equation.functionString;
    } else {
        return [NSString stringWithFormat:@" Y=%@ ", equation.functionString];
    }
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    int tableViewIndex = [self.tableViews indexOfObject:tableView]-1;
    Equation *equation;
    if (tableViewIndex>=0) {
        equation = [self.equations objectAtIndex:tableViewIndex];
    }
    return [self labelForSectionHeaderOfEquation:equation];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.length+1;
}

- (NSString *)valueStringForEquation:(Equation *)equation atIndex:(int)index {
    NSNumberFormatter *numberformatter = [[NSNumberFormatter alloc] init];
    int decimalPlaces = [Setting valueForSettingTitle:@"Round Decimal Place"];
    numberformatter.maximumFractionDigits=decimalPlaces;
    [numberformatter setNotANumberSymbol:@"Invalid"];
    double x= [self xForIndex:index];
    double value;
    
    if ([equation isKindOfClass:[ImplicitEquation class]]) {
        ImplicitEquation *theEquation = (ImplicitEquation *)equation;
        value = theEquation.implicitValues(x, 2, 25);//if guess zero, doesn't always work. Have to make precision large when root is zero multiplicity 2
    } else {
        value = equation.function(x);
    }
    if (isnan(value)) {
        return @"Invalid";
    }
    if ([equation isKindOfClass:[ParametricEquation class]]) {
        double value = equation.function(x);
        ParametricEquation *parametricEquation = (ParametricEquation *)equation;
        double yValue = parametricEquation.functionY(x);
        if (isnan(yValue)) {
            return @"Invalid";
        } else {
            return [NSString stringWithFormat:@"(%@, %@)", [numberformatter stringFromNumber:[NSNumber numberWithDouble:value]], [numberformatter stringFromNumber:[NSNumber numberWithDouble:yValue]]];
        }
    } else {
        return [numberformatter stringFromNumber:[NSNumber numberWithDouble:value]];
    }
}

- (NSString *)customEquationOutput:(Equation *)equation {
    return [self valueStringForEquation:equation atIndex:-1];
}

- (UITextField *)customInputField {
    if (!_customInputField) {
        double height = 30;
        
        UITextField *field = [[UITextField alloc] initWithFrame:CGRectMake(2, 7, self.tablesScrollView.frame.origin.x-6, height)];
        field.text=[NSString string];
        field.returnKeyType=UIReturnKeyDone;
        field.keyboardType=UIKeyboardTypeNumbersAndPunctuation;
        field.borderStyle=UITextBorderStyleRoundedRect;
        field.clearsOnBeginEditing=NO;
        field.placeholder=[@"x, t, " stringByAppendingString:THETA];
        
        field.delegate=self;
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(textChanged:) name:UITextFieldTextDidChangeNotification object:field];
        _customInputField=field;
    }
    return _customInputField;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    int tableViewIndex = [self.tableViews indexOfObject:tableView]-1;
    Equation *equation = [[FunctionEquation alloc] initWithFunction:@"x"];
    if (tableViewIndex>=0) {
        equation = [self.equations objectAtIndex:tableViewIndex];
    }
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:equation.functionString];
    if (!cell) {
        cell=[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:equation.functionString];
    }
    
    cell.textLabel.textColor=equation.color;
    if (!indexPath.row) {
        if (tableViewIndex>=0) {
            cell.textLabel.text=[self customEquationOutput:equation];
        } else {//independent variable column
            cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"Custom Input Cell"];
            [cell addSubview:self.customInputField];
            cell.textLabel.text=@"";
        }
    } else {
        cell.textLabel.text=[self valueStringForEquation:equation atIndex:indexPath.row-1];
    }
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView cellForRowAtIndexPath:indexPath];
    [self store:cell];
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
}

- (void)store:(UITableViewCell *)cell
{
    UIActionSheet *alert = [[UIActionSheet alloc] initWithTitle:cell.textLabel.text delegate:self cancelButtonTitle:@"Cancel" destructiveButtonTitle:nil otherButtonTitles:@"Copy", @"Store in X", @"Store in Variable", nil];
    if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM()) {
        [alert showFromRect:cell.bounds inView:cell animated:YES];
    } else {
        [alert showFromTabBar:self.tabBarController.tabBar];
    }
}

- (void)actionSheet:(UIActionSheet *)actionSheet clickedButtonAtIndex:(NSInteger)buttonIndex {
    if (buttonIndex!=[actionSheet cancelButtonIndex]) {
        NSString *toStore = actionSheet.title;
        NSString *buttonTitle = [actionSheet buttonTitleAtIndex:buttonIndex];
        if ([buttonTitle isEqualToString:@"Copy"]) {
            copyString(toStore);
        } else if ([buttonTitle isEqualToString:@"Store in X"]) {
            [Variables setVariable:@"X" toValue:[toStore analyzeExpression]];
        } else if ([buttonTitle containsString:@"Variable"]) {
            UIAlertView *nameOfVariable = [[UIAlertView alloc] initWithTitle:@"Input Variable Name" message:[NSString stringWithFormat:@"Where to store '%@'", toStore] delegate:self cancelButtonTitle:@"Cancel" otherButtonTitles:@"Store", nil];//if change message, change interpretation below
            nameOfVariable.alertViewStyle=UIAlertViewStylePlainTextInput;
            [nameOfVariable show];
        }
    }
}

- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex {
    if (buttonIndex!=[alertView cancelButtonIndex]) {
        NSString *toStore = [[alertView.message substringFromIndex:16] deleteLastCharacter];
        NSString *variableName = [alertView textFieldAtIndex:0].text;
        [Variables setVariable:variableName toValue:[toStore analyzeExpression]];
    }
}

- (BOOL)alertViewShouldEnableFirstOtherButton:(UIAlertView *)alertView {
    return [alertView textFieldAtIndex:0].text.length;
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    return YES;
}

- (void)didRotateFromInterfaceOrientation:(UIInterfaceOrientation)fromInterfaceOrientation {
    [super didRotateFromInterfaceOrientation:fromInterfaceOrientation];
    [self reloadEquations];
}

- (BOOL)shouldAutorotate {
    return YES;
}
- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskAll;
}


- (IBAction)menu:(id)sender {
    [[self presentingViewController] dismissViewControllerAnimated:YES completion:nil];
}

- (IBAction)refresh:(id)sender {
    [self reloadEquations];
}

- (void)textChanged:(NSNotification *)change {
    [self customInput:change.object];
}

- (void)reloadFunctions {
    self.equations=[self.brain tableEquations];
    [[self.tableViews subarrayWithRange:NSMakeRange(1, self.tableViews.count-1)] makeObjectsPerformSelector:@selector(reloadData)];
}

- (void)customInput:(UITextField *)textField {
    self.customIndependent = [textField.text analyzeExpression].value;
    [self reloadFunctions];//not x values
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [textField resignFirstResponder];
    [self customInput:textField];
    return YES;
}

@end
