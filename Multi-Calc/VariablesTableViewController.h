//
//  VariablesTableViewController.h
//  Calculator
//
//  Created by Lee Danilek on 9/18/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "MultiCalcProtocol.h"
#import "CalculatorMenu.h"
#import "EditVariablesController.h"

@protocol WorksWithVariables <MathematicAnalyzationDelegate>

- (void)deleteVariable:(NSString *)variable;
- (void)setVariable:(NSString *)variable toValue:(NumberValue)newMemoryValue;
- (void)dismissModalViewControllerAnimated:(BOOL)animated;
- (NSDictionary *)constants;
- (NSArray *)password;

@end

@interface VariablesTableViewController : UITableViewController <EditVariableDelegateProtocol>

- (IBAction)backToMenu:(id)sender;
- (IBAction)constantViewControllerAdd;
@property (assign) id <WorksWithVariables> delegate;
@property (retain) NSDictionary *variableDictionary;
- (id)initWithVariables:(NSDictionary *)variables;
- (void)editVariableController:(EditVariablesController *)evc changedVariable:(NSString *)variable toVariable:(NSString *)newVariable andValue:(NumberValue)value toValue:(NumberValue)newValue;

@end
