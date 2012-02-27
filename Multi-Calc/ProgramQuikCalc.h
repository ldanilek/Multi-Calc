//
//  ProgramQuikCalc.h
//  Calculator
//
//  Created by Lee Danilek on 1/22/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "NSString+MathematicAnalyzation.h"

@interface ProgramQuikCalc : UIViewController <UIPickerViewDelegate, UIPickerViewDataSource, UITextFieldDelegate, UIAlertViewDelegate>
@property (retain, nonatomic) IBOutlet UIButton *backButton;
@property (retain, nonatomic) IBOutlet UITextField *calculateExpression;
@property (retain, nonatomic) IBOutlet UILabel *answerLabel;
@property (retain, nonatomic) IBOutlet UIView *tapSensitiveView;

@property (assign) UIViewController *delegate;
@property (weak) id <MathematicAnalyzationDelegate> calculateDelegate;

@property (retain) NSArray *outputsAndInputsToUse;

@property (retain) NSArray *orderedListOutputInputTitles;

@property (retain, nonatomic) IBOutlet UIPickerView *picker;

- (IBAction)backToProgram:(id)sender;

@end
