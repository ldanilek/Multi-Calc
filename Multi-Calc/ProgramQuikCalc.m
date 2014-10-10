//
//  ProgramQuikCalc.m
//  Calculator
//
//  Created by Lee Danilek on 1/22/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import "ProgramQuikCalc.h"
#import "Variables.h"

@implementation ProgramQuikCalc

@synthesize calculateExpression = _calculateExpression;
@synthesize answerLabel = _answerLabel;
@synthesize tapSensitiveView = _tapSensitiveView;

- (void)addTitleToComputation:(int)indexOfTapped {
    NSString *toAdd = [NSString stringWithFormat:@"(%@)",[self.variableTitles objectAtIndex:indexOfTapped]];
    if (!self.calculateExpression.text) {
        self.calculateExpression.text=toAdd;
    } else {
        self.calculateExpression.text=[self.calculateExpression.text stringByAppendingString:toAdd];
    }
    [_calculateExpression becomeFirstResponder];
}

- (void)addValueToComputation:(int)indexOfTapped {
    NSString *toAdd = [NSString stringWithFormat:@"(%@)",[self.variableValues objectAtIndex:indexOfTapped]];
    if (!self.calculateExpression.text) {
        self.calculateExpression.text=toAdd;
    } else {
        self.calculateExpression.text=[self.calculateExpression.text stringByAppendingString:toAdd];
    }
    [_calculateExpression becomeFirstResponder];
}

#pragma mark - View lifecycle

- (void)viewWillAppear:(BOOL)animated
{
    
    
    self.calculateExpression.returnKeyType=UIReturnKeyGo;
    self.calculateExpression.keyboardType=UIKeyboardTypeNumbersAndPunctuation;
    self.calculateExpression.clearButtonMode=UITextFieldViewModeWhileEditing;
    self.calculateExpression.delegate=self;
    self.titleTableView.backgroundColor=[UIColor blackColor];
    self.valueTableView.backgroundColor=[UIColor blackColor];
    [super viewWillAppear:animated];
    self.valueTableView.delegate=self;
    self.valueTableView.dataSource=self;
    self.titleTableView.delegate=self;
    self.titleTableView.dataSource=self;
    [self.calculateExpression becomeFirstResponder];
    [[NSNotificationCenter defaultCenter] addObserverForName:UITextFieldTextDidChangeNotification object:self.calculateExpression queue:[[NSOperationQueue alloc] init] usingBlock:^(NSNotification *note) {
        [[NSOperationQueue mainQueue] addOperationWithBlock:^{
            [self analyze];
        }];
    }];
}

- (BOOL)textFieldShouldClear:(UITextField *)textField
{
    textField.text=@"";
    return YES;
}
/*
- (void)maybeSaveAnswer:(UITapGestureRecognizer *)tap {
    CGPoint point = [tap locationInView:self.tapSensitiveView];
    if (CGRectContainsPoint(_answerLabel.frame, point)) {
        NSString *setter = [NSString stringWithFormat:@"%@→X?", _answerLabel.text];
        UIAlertView *alert = [[UIAlertView alloc] initWithTitle:@"Set X" message:setter delegate:self cancelButtonTitle:@"Cancel" otherButtonTitles:@"OK", nil];
        [alert show];
    }
}
*/
- (IBAction)maybeSaveAnswer:(UITapGestureRecognizer *)tap
{
    NSString *setter = [self.answerLabel text];
    UIActionSheet *alert = [[UIActionSheet alloc] initWithTitle:setter delegate:self cancelButtonTitle:@"Cancel" destructiveButtonTitle:nil otherButtonTitles:@"Copy", @"Store in X", @"Store in Variable", nil];
    if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM()) {
        [alert showFromRect:self.answerLabel.frame inView:self.view animated:YES];
    } else {
        [alert showInView:self.view];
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
/*
- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex {
    if (!buttonIndex==alertView.cancelButtonIndex) {
        [[alertView.message deleteFirst:@"?"] analyzeVariableSetter];
    }
}*/

- (void)viewDidAppear:(BOOL)animated
{
    [super viewDidAppear:animated];
    UITapGestureRecognizer *gesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(maybeSaveAnswer:)];
    [self.tapSensitiveView addGestureRecognizer:gesture];
}

- (NSString *)toCompute:(NSString *)computation {
    for (NSString *title in self.variableTitles) {
        NSString *correspondingValue = [NSString stringWithFormat:@"(%@)",[self.variableValues objectAtIndex:[self.variableTitles indexOfObject:title]]];
        computation=[computation stringByReplacingOccurrencesOfString:title withString:correspondingValue];
    }
    return computation;
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [textField becomeFirstResponder];
    [self analyze];
    return NO;
}

- (void)analyze {
    NumberValue *answer = [[[self toCompute:self.calculateExpression.text] pad] analyzeExpression];
    NSString *answerString = [answer display];
    self.answerLabel.text=answerString;
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    // Return YES for supported orientations
    return YES;
}

- (IBAction)backToProgram:(UIButton *)sender {
    [[self presentingViewController] dismissViewControllerAnimated:YES completion:nil];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    int count = self.variableTitles.count;
    if ([tableView isEqual:self.valueTableView]) {
        count=self.variableValues.count;
    }
    return count;
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    self.valueTableView.contentOffset=scrollView.contentOffset;
    self.titleTableView.contentOffset=scrollView.contentOffset;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"Variable"];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"Variable"];
    }
    if ([tableView isEqual:self.valueTableView]) {
        cell.textLabel.text=[self.variableValues objectAtIndex:indexPath.row];
    } else {
        cell.textLabel.text=[self.variableTitles objectAtIndex:indexPath.row];
        cell.textLabel.textAlignment=NSTextAlignmentRight;
    }
    cell.textLabel.textColor=[UIColor whiteColor];
    cell.backgroundColor=[UIColor blackColor];
    return cell;
}

#define LANDSCAPE_FACTOR 3.7
#define IPAD_LANDSCAPE_FACTOR 1.65

- (void)viewDidLoad {
    [super viewDidLoad];
    CGRect bounds = self.valueTableView.frame;
    CGRect bounds2 = self.titleTableView.frame;
    double factor = IPAD_LANDSCAPE_FACTOR;
    if (self.navigationController) {
        factor=LANDSCAPE_FACTOR;
    }
    if (UIInterfaceOrientationIsLandscape(self.interfaceOrientation)) {
        bounds.size.height/=factor;
        bounds2.size.height/=factor;
    }
    
    self.valueTableView.frame=bounds;
    self.titleTableView.frame=bounds2;
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
}

- (void)didRotateFromInterfaceOrientation:(UIInterfaceOrientation)fromInterfaceOrientation {
    [super didRotateFromInterfaceOrientation:fromInterfaceOrientation];
    CGRect bounds = self.valueTableView.frame;
    CGRect bounds2 = self.titleTableView.frame;
    
    double factor = IPAD_LANDSCAPE_FACTOR;
    if (self.navigationController) {
        factor=LANDSCAPE_FACTOR;
    }
    if (UIInterfaceOrientationIsLandscape(fromInterfaceOrientation)&&UIInterfaceOrientationIsPortrait(self.interfaceOrientation)) {
        bounds.size.height*=factor;
        bounds2.size.height*=factor;
    } else if (UIInterfaceOrientationIsLandscape(self.interfaceOrientation)&&UIInterfaceOrientationIsPortrait(fromInterfaceOrientation)) {
        bounds.size.height/=factor;
        bounds2.size.height/=factor;
    }
    
    
    
    self.valueTableView.frame=bounds;
    self.titleTableView.frame=bounds2;
    
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if ([tableView isEqual:self.valueTableView]) {
        [self addValueToComputation:indexPath.row];
    } else {
        [self addTitleToComputation:indexPath.row];
    }
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
}

@end
