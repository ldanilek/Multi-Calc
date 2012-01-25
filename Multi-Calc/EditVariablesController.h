//
//  EditVariablesController.h
//  Calculator
//
//  Created by Lee Danilek on 9/18/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <UIKit/UIKit.h>

@class EditVariablesController;

@protocol EditVariables <NSObject>

- (void)editVariableController:(EditVariablesController *)evc changedVariable:(NSString *)variable toVariable:(NSString *)newVariable andValue:(double)value toValue:(double)newValue;

@end

@interface EditVariablesController : UIViewController <UITextFieldDelegate>

@property (retain) UITextField *variableValue;
@property (retain) UITextField *variableName;
@property (assign) id <EditVariables> delegate;

@property (retain) NSString *oldVariable;
@property double oldValue;

- (void)finished;

@end
