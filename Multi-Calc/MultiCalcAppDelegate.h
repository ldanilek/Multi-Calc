//
//  MultiCalcAppDelegate.h
//  Multi-Calc
//
//  Created by Lee Danilek on 1/25/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "CalculatorMenu.h"





@interface MultiCalcAppDelegate : UIResponder <UIApplicationDelegate> {
    
}


- (void)sendMessage:(NSString *)message;



@property (weak) UIViewController  <CalculatorViewControllerDelegate> *currentViewController;

//@property (retain) CalculatorMenu *mainMenu;
//@property (nonatomic, retain) IBOutlet UIWindow *window;

//@property (nonatomic, retain) IBOutlet CalculatorViewController *viewController;
//@property BOOL deviceSupportsBlocks;
- (void)helpViewController:(UIViewController *)controller;


@property (strong, nonatomic) UIWindow *window;

@end
