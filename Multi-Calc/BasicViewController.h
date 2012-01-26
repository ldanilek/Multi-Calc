//
//  BasicViewController.h
//  Calculator
//
//  Created by Lee Danilek on 8/12/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//
#import "BasicCalcBrain.h"
#import <UIKit/UIKit.h>
#import "MultiCalcProtocol.h"



@interface BasicViewController : UIViewController

@property (retain) IBOutlet UIActivityIndicatorView *spinner;
@property (retain) IBOutlet UILabel * display;
@property (retain, nonatomic) BasicCalcBrain *brain;
@property (retain) id <BasicCalculatorDelegateProtocol> delegate;

- (IBAction)digitPressed:(UIButton *)sender;
- (IBAction)operationPressed:(UIButton *)sender;
- (IBAction)back;

@property BOOL userIsInTheMiddleOfTypingANumber;

@end
