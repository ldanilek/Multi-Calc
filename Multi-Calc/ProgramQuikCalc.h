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
@property (strong, nonatomic) IBOutlet UIButton *backButton;
@property (strong, nonatomic) IBOutlet UITextField *calculateExpression;
@property (strong, nonatomic) IBOutlet UILabel *answerLabel;
@property (strong, nonatomic) IBOutlet UIView *tapSensitiveView;
@property (weak) id <MathematicAnalyzationDelegate> calculateDelegate;

@property (strong, nonatomic) NSString *nameOfProgram;

@property (retain) NSArray *outputsAndInputsToUse;

@property (retain, nonatomic) IBOutlet UIPickerView *picker;

- (IBAction)backToProgram:(id)sender;

@end
