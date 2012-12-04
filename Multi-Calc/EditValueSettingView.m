//
//  EditValueSettingView.m
//  Calculator
//
//  Created by Lee Danilek on 10/14/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "EditValueSettingView.h"
#import "NSString+MathematicAnalyzation.h"

@implementation EditValueSettingView

@synthesize changing;
@synthesize edittingIndexPath;
@synthesize delegate=_delegate;
@synthesize settingTitle=_settingTitle;

#pragma mark - View lifecycle

@synthesize field=_field;
@synthesize label=_label;

- (void)viewDidLoad
{
    self.field.text = [NSString displayOfDouble:self.changing];
    self.field.returnKeyType=UIReturnKeyDone;
    self.field.placeholder=@"Setting Value";
    self.label.text=self.settingTitle;
    [super viewDidLoad];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    double value = [self.field.text analyzeExpression].value;
    [textField resignFirstResponder];
    [self.delegate returnedWithValue:value forIndexPath:self.edittingIndexPath];
    return YES;
}

- (void)textFieldDidBeginEditing:(UITextField *)textField {
    if ([textField.text isEqualToString:@"0"]) {
        textField.text=[NSString string];
    }
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    // Return YES for supported orientations
    return YES;
}

@end
