//
//  MaxMinBrain.m
//  Multi-Calc
//
//  Created by Lee Danilek on 8/8/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "MaxMinBrain.h"
#import "Expression.h"
#import "Equation.h"

@implementation MaxMinBrain

@synthesize inputTitles=_inputTitles;
@synthesize outputTitles=_outputTitles;

- (void)loadInputs {
    self.expression = [Expression expressionForString:[self.inputs objectAtIndex:0]];
    self.guess = [self analyzeExpressionInput:1].value;
}

- (void)setExpression:(id<MathExpressionProtocol>)expression {
    _expression=expression;
    self.minMaxFinder = [expression maximaAndMinimaWithIndependentVariable:[expression independentVariable]];
}

#define PRECISION 80

- (void)setGuess:(double)guess {
    _guess=guess;
    self.minMaxValue=self.minMaxFinder(guess, PRECISION);
    if (self.minMaxValue<pow(10, -10)) {
        if (self.minMaxValue>-1*pow(10, -10)) {
            self.minMaxValue=0;
        }
    }
    if (self.minMaxValue==NIL_VALUE) {
        self.minMaxValue=self.minMaxFinder(guess+1, PRECISION);//if exact, won't work, so move by 1
    }
}

- (void)setMinMaxValue:(double)minMaxValue {
    _minMaxValue=minMaxValue;
    self.minMaxType = [self.expression typeOfPoint:minMaxValue forVariable:[self.expression independentVariable]];
}

- (BOOL)inputsGood {
	return YES;
}

- (void)compute
{
	[self loadInputs];
    
	if (![self inputsGood]) return;
    //add programming stuff
    
    [self loadOutputs];
}

- (void)loadOutputs {
    NSString *typeString;
    switch (self.minMaxType) {
        case TypeInflection:
            typeString=@"Inflection";
            break;
            
        case TypeMaximum:
            typeString=@"Maximum";
            break;
            
        case TypeMinumum:
            typeString=@"Minimum";
            break;
            
        default:
            typeString=@"None";
            break;
    }
    NSString *valueDisplay = [NSString displayOfDouble:self.minMaxValue];
    if (self.minMaxValue == NIL_VALUE) {
        valueDisplay=@"None";
    }
    self.outputs=[NSArray arrayWithObjects:valueDisplay, typeString, [[self.expression derivativeWithRespectTo:[self.expression independentVariable]] display], [[self.expression secondDerivativeWithRespectTo:[self.expression independentVariable]] display], nil];
}


- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [NSArray arrayWithObjects:@"Expression", @"Guess", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = [NSArray arrayWithObjects:@"Value", @"Type", @"Derivative", @"2nd Deriv", nil];
    }
    return _outputTitles;
}
/*//uncomment to be like a conversion
 - (BOOL)onlyOneInput {
 return YES;
 }*/

@synthesize formula=_formula;
@synthesize name=_name;

- (NSString *)name
{
    if (!_name){
        _name = @"Max & Min";
    }
    return _name;
}

- (NSString *)formula
{
    if (!_formula){
        _formula = @"Find the Maximums, Minimums, and Inflection Points of any expression. Enter expression and a guess.";
    }
    return _formula;
}

- (BOOL)autoCalculate {
    return YES;
}

- (NSArray *)equationsForGraphing {
	[self compute];
    Equation *expression = [[Equation alloc] initWithFunction:[[self.inputs objectAtIndex:0] pad] variable:[self.expression independentVariable]];
    expression.color=[UIColor blackColor];
    NumberCoordinate *onAxis = [[NumberCoordinate alloc] initWithX:[NumberValue value:self.minMaxValue] y:[NumberValue value:0] z:[NumberValue error:ERROR_BLANKINPUT]];
    NumberCoordinate *onFunction = [[NumberCoordinate alloc] initWithX:[NumberValue value:self.minMaxValue] y:[NumberValue value:[self.expression functionWithVariable:[self.expression independentVariable]](self.minMaxValue)] z:[NumberValue error:ERROR_BLANKINPUT]];
    
    Equation *minMaxLine = [Equation lineFromPointA:onAxis toPointB:onFunction];
    minMaxLine.color=[UIColor yellowColor];
    return @[expression, minMaxLine];
}

@end
