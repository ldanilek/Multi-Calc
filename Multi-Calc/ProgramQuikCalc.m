//
//  ProgramQuikCalc.m
//  Calculator
//
//  Created by Lee Danilek on 1/22/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import "ProgramQuikCalc.h"

@implementation ProgramQuikCalc

@synthesize calculateExpression = _calculateExpression;
@synthesize answerLabel = _answerLabel;
@synthesize tapSensitiveView = _tapSensitiveView;

@synthesize picker=_picker;

- (NSArray *)values {
    NSMutableArray *array = [[NSMutableArray alloc] init];
    for (NSString *string in self.outputsAndInputsToUse) {
        int index = [string rangeOfString:@": "].location;
        
        [array addObject:[string substringFromIndex:index+2]];
    }
    return [array copy];
}

- (IBAction)addToComputation:(id)sender {
    NSString *toAdd = [[self values] objectAtIndex:[_picker selectedRowInComponent:0]];
    _calculateExpression.text=[_calculateExpression.text stringByAppendingString:toAdd];
    [_calculateExpression becomeFirstResponder];
}

@synthesize outputsAndInputsToUse=_outputsAndInputsToUse;

- (NSInteger)numberOfComponentsInPickerView:(UIPickerView *)pickerView
{
    return 1;
}

- (NSInteger)pickerView:(UIPickerView *)pickerView
numberOfRowsInComponent:(NSInteger)component {
    if ([pickerView isEqual:_picker]&&component==0) {
        return _outputsAndInputsToUse.count;
    } else {
        return 0;
    }
}

- (NSString *)pickerView:(UIPickerView *)pickerView 
             titleForRow:(NSInteger)row 
            forComponent:(NSInteger)component
{
    if ([pickerView isEqual:self.picker]&&component==0) {
        return [self.outputsAndInputsToUse objectAtIndex:row];
    } else {
        return @"";
    }
}

- (CGFloat)pickerView:(UIPickerView *)pickerView rowHeightForComponent:(NSInteger)component {
    return 35;
}

@synthesize backButton = _backButton;

#pragma mark - View lifecycle

- (void)viewWillDisappear:(BOOL)animated {
    self.view.backgroundColor=[UIColor colorWithRed:0 green:0 blue:0 alpha:.7];
}

@synthesize nameOfProgram=_nameOfProgram;

- (NSString *)nameOfProgram {
    if (!_nameOfProgram) {
        return @"Program";
    }
    return _nameOfProgram;
}

- (void)viewWillAppear:(BOOL)animated
{
    self.picker.delegate=self;
    self.picker.dataSource=self;
    [self.backButton setTitle:[NSString stringWithFormat:@"Back to %@", self.nameOfProgram] forState:UIControlStateNormal];
    self.view.backgroundColor=[UIColor colorWithRed:0 green:0 blue:0 alpha:.7];
}

- (BOOL)textFieldShouldClear:(UITextField *)textField
{
    textField.text=@"";
    return YES;
}

- (void)maybeSaveAnswer:(UITapGestureRecognizer *)tap {
    CGPoint point = [tap locationInView:self.tapSensitiveView];
    if (CGRectContainsPoint(_answerLabel.frame, point)) {
        NSString *setter = [NSString stringWithFormat:@"%@→Ans?", _answerLabel.text];
        UIAlertView *alert = [[UIAlertView alloc] initWithTitle:@"Set Ans" message:setter delegate:self cancelButtonTitle:@"Cancel" otherButtonTitles:@"OK", nil];
        [alert show];
    }
}

@synthesize calculateDelegate;

- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex {
    if (!buttonIndex==[alertView cancelButtonIndex]) {
        [[alertView.message deleteFirst:@"?"] analyzeVariableSetterDelegate:self.calculateDelegate];
    }
}

- (void)viewDidAppear:(BOOL)animated
{
    self.view.backgroundColor=[UIColor colorWithRed:0 green:0 blue:.5 alpha:.7];
    UITapGestureRecognizer *gesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(maybeSaveAnswer:)];
    [_tapSensitiveView addGestureRecognizer:gesture];
    _calculateExpression.returnKeyType=UIReturnKeyGo;
    _calculateExpression.keyboardType=UIKeyboardTypeNumbersAndPunctuation;
    _calculateExpression.clearButtonMode=UITextFieldViewModeWhileEditing;
}

- (void)viewDidLayoutSubviews {
    if (UIUserInterfaceIdiomPhone==UI_USER_INTERFACE_IDIOM()) {
        if (self.interfaceOrientation==UIInterfaceOrientationPortrait||self.interfaceOrientation==UIInterfaceOrientationPortraitUpsideDown) {
            self.answerLabel.textColor=[UIColor whiteColor];
        } else {
            self.answerLabel.textColor=[UIColor blackColor];
        }
    }
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [textField resignFirstResponder];
    NumberValue answer = [[textField.text pad] analyzeExpressionDelegate:self.calculateDelegate];
    NSString *answerString = [NSString displayOfValue:answer delegate:self.calculateDelegate];
    _answerLabel.text=answerString;
    return YES;
}
- (void)viewDidUnload
{
    [self setPicker:nil];
    [self setBackButton:nil];
    [self setCalculateExpression:nil];
    [self setAnswerLabel:nil];
    [self setTapSensitiveView:nil];
    [super viewDidUnload];
    // Release any retained subviews of the main view.
    // e.g. self.myOutlet = nil;
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    // Return YES for supported orientations
    return YES;
}

- (IBAction)backToProgram:(UIButton *)sender {
    [[self presentingViewController] dismissModalViewControllerAnimated:YES];
}

@end
