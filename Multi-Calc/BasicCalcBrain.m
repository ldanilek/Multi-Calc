//
//  BasicCalcBrain.m
//  Calculator
//
//  Created by Lee Danilek on 8/12/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "BasicCalcBrain.h"
#import "NSDecimalNumber+AdvancedMath.h"

@implementation BasicCalcBrain

@synthesize operand=_operand;
@synthesize waitingOperand=_waitingOperand;
@synthesize waitingOperation=_waitingOperation;

- (void)performWaitingOperation
{
    if ([@"+" isEqual:self.waitingOperation])
    {
        self.operand = [self.waitingOperand decimalNumberByAdding:self.operand];
    } else if ([@"-" isEqual:self.waitingOperation])
    {
        self.operand = [self.waitingOperand decimalNumberBySubtracting:self.operand];
    } else if ([@"×" isEqual:self.waitingOperation])
    {
        @try {
            self.operand = [self.waitingOperand decimalNumberByMultiplyingBy:self.operand];
        }
        @catch (NSException *exception) {
            if ([exception.name isEqualToString:NSDecimalNumberOverflowException]) {
                self.operand=[NSDecimalNumber infinity];
            }
        }
        
    } else if ([self.waitingOperation isEqual:@"÷"])
    {
        if (self.operand) //prevents divide by 0 (only divides if operand is not 0)
        {
            self.operand = [self.waitingOperand decimalNumberByDividingBy:self.operand];
        }
    }
}

- (void)performOperation:(NSString *)operation
{
    if ([operation isEqualToString:(@"√")]) 
    {
        if ([self.operand doubleValue] >= 0)
        {self.operand = [self.operand squareRoot];
        }
        self.waitingOperand = 0;
        self.waitingOperation = @"";
    } else if ([operation isEqual:@"⅟x"])
    {
        if ([self.operand doubleValue])
        {
            self.operand = [[NSDecimalNumber one] decimalNumberByDividingBy:self.operand];
        }
        self.waitingOperand = [NSDecimalNumber number:0];
        self.waitingOperation = @"";
    } else if ([operation isEqualToString:@"C"])
    {
        self.operand = [NSDecimalNumber number:0];
        self.waitingOperand = [NSDecimalNumber number:0];
        self.waitingOperation = @"";
    } else if ([operation isEqual:@"±"])
    {
        self.operand = [self.operand decimalNumberByMultiplyingBy:[NSDecimalNumber number:-1]];
    } else {
        [self performWaitingOperation];
        self.waitingOperation = operation;
        self.waitingOperand = self.operand;
    }

}

@end
