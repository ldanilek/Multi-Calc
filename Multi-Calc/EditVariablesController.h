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

@property (strong, nonatomic) IBOutlet UITextField *variableValue;
@property (strong, nonatomic) IBOutlet UITextField *variableName;
@property (weak, nonatomic) id <EditVariableDelegateProtocol> delegate;
@property (weak, nonatomic) id <MathematicAnalyzationDelegate> calculateDelegate;

@property (strong, nonatomic) NSString *oldVariable;
@property (nonatomic) NumberValue oldValue;

- (IBAction)finished;
- (IBAction)cancel:(id)sender;

@end
