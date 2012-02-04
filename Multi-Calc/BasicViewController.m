//
//  BasicViewController.m
//  Calculator
//
//  Created by Lee Danilek on 8/12/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "BasicViewController.h"

@implementation BasicViewController

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    self.modalTransitionStyle=UIModalTransitionStyleFlipHorizontal;
    return self;
}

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

@synthesize delegate;

- (IBAction)back
{
    [self.delegate dismissModalViewControllerAnimated:YES];
}

- (IBAction)digitPressed:(UIButton *)sender
{
    NSString *digit = sender.titleLabel.text;
    
    if ([digit isEqualToString:@"X"]) {
        digit = [NSString stringWithFormat:@"%g", [self.delegate variable:@"X"]];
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
            } else if ([digit isEqualToString:@"A"]) {
                userIsInTheMiddleOfTypingANumber=NO;
                [self.delegate setVariable:@"A" toValue:[display.text doubleValue]];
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
    if ([self.delegate supportsBlocks]) {
        dispatch_queue_t calculateQueue = dispatch_queue_create("Basic Compute", NULL);
        [spinner startAnimating];
        NSString *displayText = display.text;
        dispatch_async(calculateQueue, ^{
            self.brain.operand = [displayText doubleValue];
            [self.brain performOperation:operation];
            dispatch_async(dispatch_get_main_queue(), ^{
                display.text = [NSString stringWithFormat:@"%g", self.brain.operand];
                [self.delegate setVariable:@"Ans" toValue:self.brain.operand];
                [spinner stopAnimating];
            });
        });
        dispatch_release(calculateQueue);
    } else {
        NSString *displayText = display.text;
        self.brain.operand = [displayText doubleValue];
        [self.brain performOperation:operation];
        display.text = [NSString stringWithFormat:@"%g", self.brain.operand];
    }
    
}


- (void)didReceiveMemoryWarning
{
    // Releases the view if it doesn't have a superview.
    [super didReceiveMemoryWarning];
    
    // Release any cached data, images, etc that aren't in use.
}

#pragma mark - View lifecycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
}

- (void)viewDidUnload
{
    [super viewDidUnload];
    // Release any retained subviews of the main view.
    // e.g. self.myOutlet = nil;
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    // Return YES for supported orientations
    return (interfaceOrientation == UIInterfaceOrientationPortrait)||(interfaceOrientation==UIInterfaceOrientationPortraitUpsideDown);
}

@end
