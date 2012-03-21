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

@synthesize calculateDelegate;

- (void)viewDidLoad
{
    self.field.text = [NSString stringWithFormat:@"%g", self.changing];
    self.field.returnKeyType=UIReturnKeyDone;
    self.label.text=self.settingTitle;
    [super viewDidLoad];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    double value = [self.field.text analyzeExpressionDelegate:self.calculateDelegate].value;
    [textField resignFirstResponder];
    [self.delegate returnedWithValue:value forIndexPath:self.edittingIndexPath];
    return YES;
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    // Return YES for supported orientations
    return YES;
}

@end
