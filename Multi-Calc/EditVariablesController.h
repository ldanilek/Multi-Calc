//
//  EditVariablesController.h
//  Calculator
//
//  Created by Lee Danilek on 9/18/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <UIKit/UIKit.h>

@class EditVariablesController;

@protocol EditVariableDelegateProtocol <NSObject>

- (void)editVariableController:(EditVariablesController *)evc changedVariable:(NSString *)variable toVariable:(NSString *)newVariable andValue:(NSString *)value toValue:(NSString *)newValue;

@end

@interface EditVariablesController : UIViewController <UITextFieldDelegate>

@property (strong, nonatomic) IBOutlet UITextField *variableValue;
@property (strong, nonatomic) IBOutlet UITextField *variableName;
@property (strong, nonatomic) IBOutlet UILabel *valueLabel;
@property (strong, nonatomic) IBOutlet UILabel *nameLabel;
@property (weak, nonatomic) id <EditVariableDelegateProtocol> delegate;

@property (strong, nonatomic) NSString *oldVariable;
@property (strong, nonatomic) NSString * oldValue;

- (IBAction)finished;
- (IBAction)cancel:(id)sender;

@end
