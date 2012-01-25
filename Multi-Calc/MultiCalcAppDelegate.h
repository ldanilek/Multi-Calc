//
//  MultiCalcAppDelegate.h
//  Multi-Calc
//
//  Created by Lee Danilek on 1/25/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "CalculatorMenu.h"

@protocol CalculatorViewControllerDelegate <NSObject>

- (void)sendMessage:(NSArray *)message;

@end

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

@interface MultiCalcAppDelegate : UIResponder <UIApplicationDelegate, UIApplicationDelegate, UIAccelerometerDelegate> {
    BOOL histeresisExcited;
    UIAcceleration* lastAcceleration;
}


- (void)sendMessage:(NSString *)message;

@property(retain) UIAcceleration* lastAcceleration;

@property (assign) UIViewController  <CalculatorViewControllerDelegate> *currentViewController;

@property (retain) CalculatorMenu *mainMenu;
//@property (nonatomic, retain) IBOutlet UIWindow *window;

//@property (nonatomic, retain) IBOutlet CalculatorViewController *viewController;
@property BOOL deviceSupportsBlocks;
- (void)helpViewController:(UIViewController *)controller;


@property (strong, nonatomic) UIWindow *window;

@end
