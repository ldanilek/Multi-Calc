//
//  InvestmentBrain.m
//  Multi-Calc
//
//  Created by Lee Danilek on 7/7/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "InvestmentBrain.h"
#import "DecimalNumber+Expression.h"
#import "LogBaseChangeBrain.h"
#import "MathExpressionProtocol.h"
#import "Expression.h"

@implementation InvestmentBrain

@synthesize inputTitles=_inputTitles;
@synthesize outputTitles=_outputTitles;

- (void)loadInputs {
    self.compoundedContinuously=NO;
    self.principal = [self analyzeExpressionInput:0].real;
    if (![[self.inputs objectAtIndex:0] length]) self.principal=[DecimalNumber zero];
    self.rate = [self analyzeExpressionInput:1].real;
    if (![[self.inputs objectAtIndex:1] length]) self.rate=[DecimalNumber zero];
    self.time = [self analyzeExpressionInput:2].real;
    if (![[self.inputs objectAtIndex:2] length]) self.time=[DecimalNumber zero];
    self.compoundedTimesPerYear = [self analyzeExpressionInput:3].real;
    if (![[self.inputs objectAtIndex:3] length]) self.compoundedTimesPerYear=[DecimalNumber numberNotANumber];
    if ([[self.inputs objectAtIndex:3] equals:@"∞"]) {
        self.compoundedContinuously=YES;
    }
    self.total= [self analyzeExpressionInput:4].real;
    if (![[self.inputs objectAtIndex:4] length]) self.total=[DecimalNumber zero];
    self.interest = [self analyzeExpressionInput:5].real;
    if (![[self.inputs objectAtIndex:5] length]) self.interest=[DecimalNumber zero];
}

- (BOOL)autoCalculate {
    return YES;
}

- (void)compute
{
	[self loadInputs];
    NSString *compoundedDisplay = @"∞";
    
    //store one
    static DecimalNumber *one;
    if (!one) one = [DecimalNumber one];
    
    if (self.compoundedContinuously) {//A=Pe^rt
        if ([self.principal doubleValue]) {
            if ([self.total doubleValue]) {
                if ([self.rate doubleValue]) {
                    //solve for time
                    self.time = [[[self.total decimalNumberByDividingBy:self.principal] naturalLog] decimalNumberByDividingBy:self.rate];
                } else {//solve for rate
                    self.rate=[[[self.total decimalNumberByDividingBy:self.principal] naturalLog] decimalNumberByDividingBy:self.time];
                }
            } else {//calculate total
                self.total = [self.principal decimalNumberByMultiplyingBy:[[self.rate decimalNumberByMultiplyingBy:self.time] eToPower]];
            }
        } else {//calculate principal
            self.principal = [self.total decimalNumberByDividingBy:[[self.rate decimalNumberByMultiplyingBy:self.time] eToPower]];
        }
    } else if ([self.compoundedTimesPerYear isZero]) {//I=Prt never compounded
        if ([self.total doubleValue]&&[self.principal doubleValue]) {
            self.interest = [self.total decimalNumberBySubtracting:self.principal];
        }
        if ([self.interest doubleValue]) {
            if ([self.principal doubleValue]) {
                if ([self.rate doubleValue]) {
                    //solve for time
                    self.time = [[self.interest decimalNumberByDividingBy:self.principal] decimalNumberByDividingBy:self.rate];
                } else {//solve for rate
                    self.rate = [[self.interest decimalNumberByDividingBy:self.principal] decimalNumberByDividingBy:self.time];
                }
            } else {//solve for principal
                self.principal=[[self.interest decimalNumberByDividingBy:self.rate] decimalNumberByDividingBy:self.time];
            }
        } else {//solve for interest
            self.interest=[[self.principal decimalNumberByMultiplyingBy:self.rate] decimalNumberByMultiplyingBy:self.time];
        }
    } else if ([self.compoundedTimesPerYear isNotANumber]) {//A=P(1+r/n)^(nt) solve for n
        DecimalNumber *otherSide = [self.total decimalNumberByDividingBy:self.principal];
        otherSide = [otherSide toPower:[one decimalNumberByDividingBy:self.time]];//time root
        //now otherSide = (1+r/n)^n
        //newton's method to find zero of (1+r/x)^x-otherSide around .1
        Expression *x = [Expression variable:@"x"];
        Expression *base = [Expression expressionType:OperationAdd operand:one additionalOperands:@[[Expression expressionType:OperationMultiply operand:self.rate additionalOperands:@[[x reciprocal]]]]];//1+r/x
        Expression *expression = [Expression expressionType:OperationPower operand:base additionalOperands:@[x]];
        RootOneVariable root = [expression solveWhenEqualTo:otherSide];
        double answer = root(.1, 100);//guess .1 because graph works best with newton's method this way. Any guess >1 might make guess go negative, which would take value into imaginary territory
        //it works! I really don't know how.
        self.compoundedTimesPerYear = [DecimalNumber number:answer];
    } else {//A=P(1+r/n)^(nt)
        if ([self.total doubleValue]) {
            if ([self.principal doubleValue]) {
                if ([self.rate doubleValue]) {
                    //solve for time
                    DecimalNumber *logBase = [one decimalNumberByAdding:[self.rate decimalNumberByDividingBy:self.compoundedTimesPerYear]];
                    DecimalNumber *log = [[self.total decimalNumberByDividingBy:self.principal] logBase:logBase];//log==nt
                    self.time=[log decimalNumberByDividingBy:self.compoundedTimesPerYear];
                } else {//solve for rate
                    DecimalNumber *root = [one decimalNumberByDividingBy:[self.compoundedTimesPerYear decimalNumberByMultiplyingBy:self.time]];
                    self.rate = [[[[self.total decimalNumberByDividingBy:self.principal] toPower:root] decimalNumberBySubtracting:one] decimalNumberByMultiplyingBy:self.compoundedTimesPerYear];
                }
            } else {//solve for principal
                self.principal=[self.total decimalNumberByDividingBy:[[one decimalNumberByAdding:[self.rate decimalNumberByDividingBy:self.compoundedTimesPerYear]] toPower:[self.compoundedTimesPerYear decimalNumberByMultiplyingBy:self.time]]];
            }
        } else {//solve for total
            self.total = [self.principal decimalNumberByMultiplyingBy:[[one decimalNumberByAdding:[self.rate decimalNumberByDividingBy:self.compoundedTimesPerYear]] toPower:[self.compoundedTimesPerYear decimalNumberByMultiplyingBy:self.time]]];
        }
    }
    //A=P+I
    if ([self.interest doubleValue]&&[self.principal doubleValue]) {
        self.total=[self.interest decimalNumberByAdding:self.principal];
    }
    if ([self.total doubleValue]&&[self.principal doubleValue]) {
        self.interest = [self.total decimalNumberBySubtracting:self.principal];
    }
    if ([self.total doubleValue]&&[self.interest doubleValue]) {
        self.principal = [self.total decimalNumberBySubtracting:self.interest];
    }
    
    if (!self.compoundedContinuously) {
        compoundedDisplay=[self.compoundedTimesPerYear display];
    }
    self.outputs=[NSArray arrayWithObjects:[self.principal display], [self.rate display], [self.time display], compoundedDisplay, [self.total display], [self.interest display], nil];
}

@synthesize inputs=_inputs;

- (NSArray *)inputs {
    if (!_inputs) {
        _inputs = [NSArray arrayWithObjects:@"", @"", @"", @"∞", @"", @"", nil];
    }
    return _inputs;
}

- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [NSArray arrayWithObjects:@"Principal", @"rate", @"years", @"n (times/yr)", @"Total", @"Interest", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = self.inputTitles;
    }
    return _outputTitles;
}

@synthesize formula=_formula;
@synthesize name=_name;

- (NSString *)name
{
    if (!_name){
        _name = @"Investment";
    }
    return _name;
}

- (NSString *)formula
{
    if (!_formula){
        _formula = @"<p>Use any combination of Principal, rate, time, compounded times per year (n), total, and interest to find all other information.</p><p>n may be ∞ or 0 to signify continuously or never compounded interest.</p>";
    }
    return _formula;
}

- (NSArray *)quikComputingTitles {
    return [self.outputTitles copy];
}

- (NSArray *)quikComputingValues {
    return [self.outputs copy];
}

@end
