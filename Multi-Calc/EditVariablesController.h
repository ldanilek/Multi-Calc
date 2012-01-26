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

@property (retain) UITextField *variableValue;
@property (retain) UITextField *variableName;
@property (weak) id <EditVariableDelegateProtocol> delegate;
@property (weak) id <ProgramBrainDelegateProtocol> calculateDelegate;

@property (retain) NSString *oldVariable;
@property double oldValue;

- (void)finished;

@end
