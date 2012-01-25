//
//  CalculatorMenu.h
//  Calculator
//
//  Created by Lee Danilek on 8/23/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "CalculatorViewController.h"
#import "BasicViewController.h"
#import "ScientificCalcController.h"
#import "VariablesTableViewController.h"
#import "LifeView.h"

@interface CalculatorMenu : UIViewController {
    BOOL supportsBlocks;
}

- (void)stopLife;
- (void)setStarterVariables;
- (void)resetAllSettings;
- (void)messUpStuff;
- (void)setVariable:(NSString *)variable toValue:(double)value;
- (double)valueForSettingTitle:(NSString *)settingTitle;
- (double)variable:(NSString *)variable;
- (void)deleteVariable:(NSString *)variable;
@property (retain, nonatomic) NSDictionary *variables;
- (NSDictionary *)constants;
- (NSDictionary *)hiddenConstants;
- (NSArray *)password;

@property (nonatomic, retain) IBOutlet LifeView *lifeView;
- (void)backgroundViewAdd;

- (IBAction)basic;
- (IBAction)graphing;
- (IBAction)program;
- (IBAction)basicProgram;
- (IBAction)convertProgram;

- (BOOL)isLowMemoryDevice;
- (BOOL)supportsBlocks;
- (BOOL)calculateSupportsBlocks;

@end
