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
#import "MultiCalcProtocol.h"
#import "WebViewController.h"
#import "NSString+ConvenienceString.h"
#import "NSString+MathematicAnalyzation.h"
#import "ConwayDrawView.h"

#import <CoreMotion/CMMotionManager.h>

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

@interface CalculatorMenu : UIViewController <UIAccelerometerDelegate>

@property (weak, nonatomic) UIViewController *currentViewController;

@property (nonatomic)BOOL histeresisExcited;

@property(strong) UIAcceleration* lastAcceleration;

@property (weak, nonatomic) IBOutlet UIButton *GrapherButton;
@property (weak, nonatomic) IBOutlet UIButton *advancedButton;//actually theoretical
@property (weak, nonatomic) IBOutlet UIButton *scientificButton;
@property (weak, nonatomic) IBOutlet UIButton *convertButton;
@property (weak, nonatomic) IBOutlet UIButton *basicCalcButton;
@property (weak, nonatomic) IBOutlet UIButton *basicProgramButton;//actually practical
@property (weak, nonatomic) IBOutlet UIButton *variablesButton;
@property (weak, nonatomic) IBOutlet UIButton *settingsHelpButton;

- (void)backgroundViewAdd;

- (void)resetRandom;

@property int easterEggSwipeCount;

@property (strong, nonatomic) CMMotionManager *motionManager;

@property (weak, nonatomic) NSTimer *popularityTimer;

@end
