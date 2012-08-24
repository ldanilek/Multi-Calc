//
//  BasicCalcBrain.m
//  Calculator
//
//  Created by Lee Danilek on 8/12/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "BasicCalcBrain.h"
#import "NSDecimalNumber+AdvancedMath.h"
#import "NSString+MathematicAnalyzation.h"
#import "NSString+FuntionAnalyzation.h"

#import "CalculatorBrain.h"

@implementation BasicCalcBrain

@synthesize operand=_operand;
@synthesize waitingOperand=_waitingOperand;
@synthesize waitingOperation=_waitingOperation;

- (BOOL)rpn {
    return [self.rpnBrain rpn];
}

@synthesize rpnBrain=_rpnBrain;

- (id)rpnBrain {
    if (!_rpnBrain) {
        CalculatorBrain *brain = [[CalculatorBrain alloc] init];
        _rpnBrain=brain;
    }
    return _rpnBrain;
}

- (void)setOperand:(NSDecimalNumber *)operand {
    if ([_operand doubleValue]!=[operand doubleValue]) {
        //[self.rpnBrain digitPressed:[operand display]];
    }
    _operand=operand;
    
    
}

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
    if ([self rpn]) {
        
        if ([operation isEqualToString:@"C"]) {
            self.operand=[NSDecimalNumber zero];
            [self.rpnBrain clearPressed];
        } else if ([operation isEqualToString:@"="]) {
            [self.rpnBrain pushOperand:[NumberValue number:self.operand]];
        } else {
            if ([operation equals:@"÷"]) {
                operation=@"/";
            } else if ([operation equals:@"×"]) operation=@"*";
            else if ([operation equals:@"√"]) operation=@"sqrt";
            
            [self.rpnBrain operationPressed:operation];
            self.operand=[self.rpnBrain lastOperand].real;
        }
    } else {
        if ([operation isEqualToString:(@"√")])
        {
            if ([self.operand doubleValue] >= 0)
            {self.operand = [self.operand squareRoot];
            }
            self.waitingOperand = 0;
            self.waitingOperation = nil;
        } else if ([operation isEqual:@"⅟x"])
        {
            if ([self.operand doubleValue])
            {
                self.operand = [[NSDecimalNumber one] decimalNumberByDividingBy:self.operand];
            }
            self.waitingOperand = [NSDecimalNumber number:0];
            self.waitingOperation = nil;
        } else if ([operation isEqualToString:@"C"])
        {
            self.operand = [NSDecimalNumber zero];
            self.waitingOperand = [NSDecimalNumber zero];
            self.waitingOperation = nil;
        } else if ([operation isEqual:@"±"])
        {
            self.operand = [self.operand decimalNumberByMultiplyingBy:[NSDecimalNumber number:-1]];
        } else {
            [self performWaitingOperation];
            self.waitingOperation = operation;
            self.waitingOperand = self.operand;
        }
    }
    

}

@end
