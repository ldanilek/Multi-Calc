//
//  BasicViewController.m
//  Calculator
//
//  Created by Lee Danilek on 8/12/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "BasicViewController.h"
#import "Variables.h"
#import "NSNumber+ExpressionNumber.h"
#import "NSString+MathematicAnalyzation.h"
#import "NSNumberFormatter+DecimalNumber.h"
#import "NSArray+Convenience.h"

@implementation BasicViewController

- (BOOL)shouldAutorotate {
    return NO;
}

#ifdef __IPHONE_6_0

- (NSUInteger)supportedInterfaceOrientations {

    return UIInterfaceOrientationMaskPortrait;
}
#endif

/*//why does this crash?
- (UIInterfaceOrientation)preferredInterfaceOrientationForPresentation {
    return UIInterfaceOrientationPortrait;
}
*/
- (void)viewWillAppear:(BOOL)animated
{
    [UIApplication sharedApplication].statusBarStyle=UIStatusBarStyleDefault;
    if ([self.brain rpn]) {
        CGRect frame = CGRectMake(10, 35, 40, 40);
        if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM()) {
            frame.origin.y*=2;
            frame.origin.x*=2;
        }
        UILabel *indication = [[UILabel alloc]initWithFrame:frame];
        indication.backgroundColor=[UIColor clearColor];
        indication.text=@"RPN";
        indication.textColor=[UIColor lightGrayColor];
        [self.view addSubview:indication];
    } else {
        UILabel *indication = [[self.view.subviews filter:^BOOL(UIView *subview) {
            BOOL isIndication=NO;
            if ([subview respondsToSelector:@selector(text)]) {
                isIndication=[[(UILabel *)subview text] isEqualToString:@"RPN"];
            }
            return isIndication;
        }] lastObject];
        [indication removeFromSuperview];
    }
    [super viewWillAppear:animated];
}

- (void)viewWillDisappear:(BOOL)animated
{
    if (BETA_TESTING) {
        [TestFlight passCheckpoint:@"Used Basic Calculator"];
    }
    [UIApplication sharedApplication].statusBarStyle=UIStatusBarStyleBlackOpaque;
    [super viewWillDisappear:animated];
}

@synthesize spinner=_spinner;
@synthesize display=_display;
@synthesize userIsInTheMiddleOfTypingANumber=_userIsInTheMiddleOfTypingANumber;
@synthesize brain=_brain;

- (BasicCalcBrain *)brain
{
    if (!_brain) {
        _brain = [[BasicCalcBrain alloc] init];
    }
    return _brain;
}

- (IBAction)back
{
    [[self presentingViewController] dismissModalViewControllerAnimated:YES];
}

- (IBAction)digitPressed:(UIButton *)sender
{
    NSString *digit = sender.titleLabel.text;
    
    if ([digit isEqualToString:@"X"]) {
        digit = [NSString displayOfDouble:[Variables variable:@"X"].value];
        self.userIsInTheMiddleOfTypingANumber=NO;
        self.display.text=digit;
    } else {
        if (self.userIsInTheMiddleOfTypingANumber) {
            BOOL badDecimal = NO;
            if ([digit isEqualToString:@"."]) {
                if ([self.display.text containsString:@"."]) {
                    badDecimal=YES;
                }
            }
            
            if (!badDecimal) {
                self.display.text = [self.display.text stringByAppendingString:digit];
            }
        } else {
            self.userIsInTheMiddleOfTypingANumber = YES;
            self.display.text = digit;
        }
    }
}

- (IBAction)operationPressed:(UIButton *)sender
{
    NSString *operation = sender.titleLabel.text;
    if ([operation isEqualToString:@"C"]&&self.userIsInTheMiddleOfTypingANumber) {
        self.display.text=@"0";
    } else {
        [self.spinner startAnimating];
        BOOL hitEnterAutomatically = self.userIsInTheMiddleOfTypingANumber&&[self.brain rpn]&&![operation isEqualToString:@"="];
        NSOperationQueue *calculateQueue = [[NSOperationQueue alloc] init];
        NSBlockOperation *calculation = [NSBlockOperation blockOperationWithBlock:^{
            self.brain.operand = [self.display.text analyzeExpression].real;
            if (hitEnterAutomatically) {
                [self.brain performOperation:@"="];
            }
            [self.brain performOperation:operation];
            NSString *answerString = [NSNumberFormatter stringFromDecimal:self.brain.operand];
            [[NSOperationQueue mainQueue] addOperationWithBlock:^{
                self.display.text = answerString;
                NSLog(@"4-Function calculator answer:%@", answerString);
                NumberValue *newAnswer = [NumberValue value:0];
                newAnswer.real=self.brain.operand;
                [Variables setVariable:@"Ans" toValue:newAnswer];
                [self.spinner stopAnimating];
            }];
        }];
        [calculateQueue addOperation:calculation];
    }
    self.userIsInTheMiddleOfTypingANumber = NO;
    
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    // Return YES for supported orientations
    return (interfaceOrientation == UIInterfaceOrientationPortrait)||(interfaceOrientation==UIInterfaceOrientationPortraitUpsideDown);
}

@end
