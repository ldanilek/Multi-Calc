//
//  BasicViewController.h
//  Calculator
//
//  Created by Lee Danilek on 8/12/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//
#import "BasicCalcBrain.h"
#import <UIKit/UIKit.h>
#import "CalculatorMenu.h"

@protocol canSaveMemory <NSObject>

- (void)setVariable:(NSString *)variable toValue:(double)value;
- (double)variable:(NSString *)variable;
- (void)dismissModalViewControllerAnimated:(BOOL)animated;
- (BOOL)supportsBlocks;

@end


@interface BasicViewController : UIViewController

@property (retain) IBOutlet UIActivityIndicatorView *spinner;
@property (retain) IBOutlet UILabel * display;
@property (retain, nonatomic) BasicCalcBrain *brain;
@property (retain) id <canSaveMemory> delegate;

- (IBAction)digitPressed:(UIButton *)sender;
- (IBAction)operationPressed:(UIButton *)sender;
- (IBAction)back;

@property BOOL userIsInTheMiddleOfTypingANumber;

@end
