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

- (IBAction)addToComputation:(id)sender {
    NSString *toAdd = [self.outputsAndInputsToUse objectAtIndex:[_picker selectedRowInComponent:0]];
    _calculateExpression.text=[_calculateExpression.text stringByAppendingString:toAdd];
    [_calculateExpression becomeFirstResponder];
}

@synthesize outputsAndInputsToUse=_outputsAndInputsToUse;

@synthesize orderedListOutputInputTitles=_orderedListOutputInputTitles;

- (NSInteger)numberOfComponentsInPickerView:(UIPickerView *)pickerView
{
    return 1;
}
/*
- (NSArray *)orderedListOutputInputTitles {
    return [[_outputsAndInputsToUse allKeys] sortedArrayUsingSelector:@selector(localizedCaseInsensitiveCompare:)];
}*/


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
    if ([pickerView isEqual:_picker]&&component==0) {
        NSString *name = [[self orderedListOutputInputTitles] objectAtIndex:row];
        return [name stringByAppendingFormat:@" %@", [self.outputsAndInputsToUse objectAtIndex:row]];
    } else {
        return @"";
    }
}

- (CGFloat)pickerView:(UIPickerView *)pickerView rowHeightForComponent:(NSInteger)component {
    return 35;
}

@synthesize backButton = _backButton;

@synthesize delegate;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (void)didReceiveMemoryWarning
{
    // Releases the view if it doesn't have a superview.
    [super didReceiveMemoryWarning];
    
    // Release any cached data, images, etc that aren't in use.
}

#pragma mark - View lifecycle

- (void)viewWillDisappear:(BOOL)animated {
    self.view.backgroundColor=[UIColor colorWithRed:0 green:0 blue:0 alpha:.7];
}

- (void)viewWillAppear:(BOOL)animated
{
    self.picker.delegate=self;
    self.picker.dataSource=self;
    [self.backButton setTitle:[NSString stringWithFormat:@"Back to %@", self.delegate.title] forState:UIControlStateNormal];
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
    //[_calculateExpression becomeFirstResponder];
}

- (void)willRotateToInterfaceOrientation:(UIInterfaceOrientation)toInterfaceOrientation duration:(NSTimeInterval)duration {
    if (UIUserInterfaceIdiomPhone==UI_USER_INTERFACE_IDIOM()) {
        if (toInterfaceOrientation==UIInterfaceOrientationPortrait||toInterfaceOrientation==UIInterfaceOrientationPortraitUpsideDown) {
            self.answerLabel.textColor=[UIColor whiteColor];
        } else {
            self.answerLabel.textColor=[UIColor blackColor];
        }
    }
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [textField resignFirstResponder];
    NumberValue answer = [textField.text analyzeExpressionDelegate:self.calculateDelegate];
    NSString *answerString = [NSString displayOfValue:answer delegate:self.calculateDelegate];
    _answerLabel.text=answerString;
    return YES;
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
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
    return (interfaceOrientation == UIInterfaceOrientationPortrait)||(interfaceOrientation==UIInterfaceOrientationPortraitUpsideDown);
}

- (void)dealloc {/*
    [_picker release];
    [_backButton release];
    [_calculateExpression release];
    [_answerLabel release];
    [_tapSensitiveView release];
    [super dealloc];*/
}

- (IBAction)backToProgram:(UIButton *)sender {
    [self.delegate dismissModalViewControllerAnimated:YES];
}
@end
