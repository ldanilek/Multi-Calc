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
#import "MultiCalcProtocol.h"
#import "WebViewController.h"
#import "NSString+ConvenienceString.h"
#import "NSString+MathematicAnalyzation.h"
#import "ConwayDrawView.h"

static BOOL L0AccelerationIsShaking(UIAcceleration* last, UIAcceleration* current, double threshold) {
    double
    deltaX = fabs(last.x - current.x),
    deltaY = fabs(last.y - current.y),
    deltaZ = fabs(last.z - current.z);
    
    return
    (deltaX > threshold && deltaY > threshold) ||
    (deltaX > threshold && deltaZ > threshold) ||
    (deltaY > threshold && deltaZ > threshold);
}

@interface CalculatorMenu : UIViewController <UIAccelerometerDelegate, MathematicAnalyzationDelegate>{
    BOOL supportsBlocks;
    BOOL histeresisExcited;
    unsigned int timesSwiped;
}

@property(strong) UIAcceleration* lastAcceleration;

@property (weak, nonatomic) IBOutlet UIButton *GrapherButton;
@property (weak, nonatomic) IBOutlet UIButton *advancedButton;
@property (weak, nonatomic) IBOutlet UIButton *scientificButton;
@property (weak, nonatomic) IBOutlet UIButton *convertButton;
@property (weak, nonatomic) IBOutlet UIButton *basicCalcButton;
@property (weak, nonatomic) IBOutlet UIButton *basicProgramButton;
@property (weak, nonatomic) IBOutlet UIButton *variablesButton;
@property (weak, nonatomic) IBOutlet UIButton *settingsHelpButton;

@property (weak, nonatomic) id <CalculatorAppDelegate> delegate;

- (void)stopLife;
- (void)setStarterVariables;
- (void)resetAllSettings;
- (void)messUpStuff;
- (void)setVariable:(NSString *)variable toValue:(NumberValue)value;
- (double)valueForSettingTitle:(NSString *)settingTitle;
- (NumberValue)variable:(NSString *)variable;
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

- (void)resetRandom;

@end
