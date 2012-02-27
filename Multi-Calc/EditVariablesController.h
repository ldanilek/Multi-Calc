//
//  EditVariablesController.h
//  Calculator
//
//  Created by Lee Danilek on 9/18/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "MultiCalcProtocol.h"



@interface EditVariablesController : UIViewController <UITextFieldDelegate>

@property (strong, nonatomic) UITextField *variableValue;
@property (strong, nonatomic) UITextField *variableName;
@property (weak, nonatomic) id <EditVariableDelegateProtocol> delegate;
@property (weak, nonatomic) id <MathematicAnalyzationDelegate> calculateDelegate;

@property (strong, nonatomic) NSString *oldVariable;
@property (nonatomic) NumberValue oldValue;

- (void)finished;

@end
