//
//  EditVariablesController.m
//  Calculator
//
//  Created by Lee Danilek on 9/18/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "EditVariablesController.h"
#import "ProgramBrain.h"

@implementation EditVariablesController

- (BOOL)textFieldShouldBeginEditing:(UITextField *)textField
{
    if ([textField isEqual:self.variableValue]) textField.keyboardType=UIKeyboardTypeNumbersAndPunctuation;
    else textField.keyboardType=UIKeyboardTypeDefault;
    textField.autocapitalizationType=UITextAutocapitalizationTypeNone;
    textField.autocorrectionType=UITextAutocorrectionTypeNo;
    textField.returnKeyType=UIReturnKeyDone;
    textField.secureTextEntry=NO;
    textField.keyboardAppearance=UIKeyboardAppearanceDefault;
    return YES;
}

- (void)textFieldDidBeginEditing:(UITextField *)textField{
    
}

- (void)textFieldDidEndEditing:(UITextField *)textField{
    
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField{
    if (self.variableValue.text.length&&self.variableName.text.length) {
        [self finished];
    }
    [textField resignFirstResponder];
    return YES;
}

- (void)viewWillAppear:(BOOL)animated {
    self.variableName.text=self.oldVariable;
    self.variableValue.text=self.oldValue;
    self.variableName.clearsOnBeginEditing=NO;
    self.variableValue.clearsOnBeginEditing=NO;
    [super viewWillAppear:animated];
}

#pragma mark - View lifecycle

@synthesize variableName;
@synthesize variableValue;

@synthesize oldVariable;
@synthesize oldValue;

@synthesize delegate;

- (IBAction)cancel:(id)sender{
    [[self presentingViewController] dismissModalViewControllerAnimated:YES];
}

- (IBAction)finished
{
    if (self.variableName.text.length) {
        [self.delegate editVariableController:(EditVariablesController *)self changedVariable:(NSString *)self.oldVariable toVariable:(NSString *)self.variableName.text andValue:self.oldValue toValue:self.variableValue.text];
    }
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    return YES;
}

@end
