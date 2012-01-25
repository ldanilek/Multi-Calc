//
//  BasicCalcBrain.m
//  Calculator
//
//  Created by Lee Danilek on 8/12/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "BasicCalcBrain.h"

@implementation BasicCalcBrain

@synthesize operand;
@synthesize waitingOperand;
@synthesize waitingOperation;

- (void)performWaitingOperation
{
    if ([@"+" isEqual:waitingOperation])
    {
        operand = waitingOperand + operand;
    } else if ([@"-" isEqual:waitingOperation])
    {
        operand = waitingOperand - operand;
    } else if ([@"×" isEqual:waitingOperation])
    {
        operand = waitingOperand * operand;
    } else if ([waitingOperation isEqual:@"÷"])
    {
        if (operand) //prevents divide by 0 (only divides if operand is not 0)
        {
            operand = waitingOperand / operand;
        }
    }
}

- (void)performOperation:(NSString *)operation
{
    if ([operation isEqualToString:(@"√")]) 
    {
        if (operand >= 0)
        {operand = sqrt(operand);
        }
        waitingOperand = 0;
        waitingOperation = @"";
    } else if ([operation isEqual:@"⅟x"])
    {
        if (operand)
        {
            operand = (1/operand);
        }
        waitingOperand = 0;
        waitingOperation = @"";
    } else if ([operation isEqualToString:@"C"])
    {
        operand = 0;
        waitingOperand = 0;
        waitingOperation = @"";
    } else if ([operation isEqual:@"±"])
    {
        operand = operand * -1;
    } else {
        [self performWaitingOperation];
        waitingOperation = operation;
        waitingOperand = operand;
    }

}

- (id)init
{
    self = [super init];
    if (self) {
        // Initialization code here.
    }
    
    return self;
}

@end
