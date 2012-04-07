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

@interface VariablesTableViewController : UITableViewController <EditVariableDelegateProtocol>

- (IBAction)backToMenu:(id)sender;
@property (strong) NSDictionary *variableDictionary;
- (id)initWithVariables:(NSDictionary *)variables;
- (void)editVariableController:(EditVariablesController *)evc changedVariable:(NSString *)variable toVariable:(NSString *)newVariable andValue:(NumberValue)value toValue:(NumberValue)newValue;

@end
