//
//  BasicViewController.m
//  Calculator
//
//  Created by Lee Danilek on 8/12/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "BasicViewController.h"
#import "Variables.h"

@implementation BasicViewController

- (void)viewWillAppear:(BOOL)animated
{
    [UIApplication sharedApplication].statusBarStyle=UIStatusBarStyleDefault;
    [super viewWillAppear:animated];
}

- (void)viewWillDisappear:(BOOL)animated
{
    [UIApplication sharedApplication].statusBarStyle=UIStatusBarStyleBlackOpaque;
    [super viewWillDisappear:animated];
}

@synthesize spinner;
@synthesize display;
@synthesize userIsInTheMiddleOfTypingANumber;
@synthesize brain;

- (BasicCalcBrain *)brain
{
    if (!brain) {
        brain = [[BasicCalcBrain alloc] init];
    }
    return brain;
}

- (IBAction)back
{
    [[self presentingViewController] dismissModalViewControllerAnimated:YES];
}

- (IBAction)digitPressed:(UIButton *)sender
{
    NSString *digit = sender.titleLabel.text;
    
    if ([digit isEqualToString:@"X"]) {
        digit = [NSString stringWithFormat:@"%g", [Variables variable:@"X"].value];
        userIsInTheMiddleOfTypingANumber=NO;
        display.text=digit;
    } else {
        if (userIsInTheMiddleOfTypingANumber) {
            if ([digit isEqualToString:@"."]) {
                double aDouble = [display.text doubleValue];
                int anInt = [display.text intValue];
                if (aDouble == anInt) {
                    display.text = [display.text stringByAppendingString:@"."];
                }
            } else {
                display.text = [display.text stringByAppendingString:digit];
            }
        } else {
            userIsInTheMiddleOfTypingANumber = YES;
            display.text = digit;
        }
    }
}

- (IBAction)operationPressed:(UIButton *)sender
{
    NSString *operation = sender.titleLabel.text;
    userIsInTheMiddleOfTypingANumber = NO;
    dispatch_queue_t calculateQueue = dispatch_queue_create("Basic Compute", NULL);
    [spinner startAnimating];
    NSString *displayText = display.text;
    dispatch_async(calculateQueue, ^{
        self.brain.operand = [displayText doubleValue];
        [self.brain performOperation:operation];
        dispatch_async(dispatch_get_main_queue(), ^{
            display.text = [NSString stringWithFormat:@"%g", self.brain.operand];
            [Variables setVariable:@"Ans" toValue:value(self.brain.operand)];
            [spinner stopAnimating];
        });
    });
    dispatch_release(calculateQueue);
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    // Return YES for supported orientations
    return (interfaceOrientation == UIInterfaceOrientationPortrait)||(interfaceOrientation==UIInterfaceOrientationPortraitUpsideDown);
}

@end
