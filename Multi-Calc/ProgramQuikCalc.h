//
//  ProgramQuikCalc.h
//  Calculator
//
//  Created by Lee Danilek on 1/22/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "NSString+MathematicAnalyzation.h"

@interface ProgramQuikCalc : UIViewController <UITextFieldDelegate, UIAlertViewDelegate, UITableViewDataSource, UITableViewDelegate, UIActionSheetDelegate>

@property (weak, nonatomic) IBOutlet UITextField *calculateExpression;
@property (weak, nonatomic) IBOutlet UILabel *answerLabel;
@property (weak, nonatomic) IBOutlet UIView *tapSensitiveView;

@property (retain) NSArray *variableTitles;
@property (strong) NSArray *variableValues;//also strings

@property (weak, nonatomic) IBOutlet UITableView *titleTableView;
@property (weak, nonatomic) IBOutlet UITableView *valueTableView;

- (IBAction)backToProgram:(id)sender;

@end
