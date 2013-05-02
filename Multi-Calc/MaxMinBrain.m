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

- (NSString *)variable {
    if (!_variable.length) {
        return [self.expression independentVariable];
    }
    return _variable;
}

- (void)loadInputs {
    self.variable=[self.inputs objectAtIndex:2];
    self.expression = [Expression expressionForString:[self.inputs objectAtIndex:0]];
    self.guess = [self analyzeExpressionInput:1].value;
}

- (void)setExpression:(id<MathExpressionProtocol>)expression {
    _expression=expression;
    self.minMaxFinder = [expression maximaAndMinimaWithIndependentVariable:self.variable];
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
    if (isnan(self.minMaxValue)) {
        self.minMaxValue=self.minMaxFinder(guess+1, PRECISION);//if exact, won't work, so move by 1
    }
}

- (void)setMinMaxValue:(double)minMaxValue {
    _minMaxValue=minMaxValue;
    self.y = [self.expression functionWithVariable:self.variable](minMaxValue);
    self.minMaxType = [self.expression typeOfPoint:minMaxValue forVariable:self.variable];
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
    NSString *yDisplay;
    if (isnan(self.minMaxValue)) {
        valueDisplay=@"None";
        yDisplay=@"None";
        typeString=@"None";
    } else {
        yDisplay=[NSString displayOfDouble:self.y];
    }
    
    self.outputs=[NSArray arrayWithObjects:valueDisplay, yDisplay, typeString, [[self.expression derivativeWithRespectTo:self.variable] display], [[self.expression secondDerivativeWithRespectTo:self.variable] display], nil];
}


- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [NSArray arrayWithObjects:@"Expression", @"Guess", @"variable", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = [NSArray arrayWithObjects:@"x", @"y", @"Type", @"Derivative", @"2nd Deriv", nil];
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
        _formula = @"Find the Maximums, Minimums, and Inflection Points of any expression. Enter expression and a guess. In graph, your input is black, the min/max/inflection is orange, the first derivative is green, and the second derivative is yellow. At the point of interest, the derivative will be at a root (dy/dx=0) and the second derivative will determine whether it is a minimum, maximum, or inflection point.";
    }
    return _formula;
}

- (BOOL)autoCalculate {
    return NO;
}

- (BOOL)graph {
    return YES;
}

- (NSArray *)equationsForGraphing {
    if (!self.expression) {
        [self compute];
    }
    Equation *expression = [self.expression equationColored:[UIColor blackColor]];
    expression.displayInfo=YES;
    
    NumberCoordinate *onAxis = [[NumberCoordinate alloc] initWithX:self.minMaxValue y:0];
    NumberCoordinate *onFunction = [[NumberCoordinate alloc] initWithX:self.minMaxValue y:self.y];
    
    Equation *minMaxLine = [Equation lineFromPointA:onAxis toPointB:onFunction];
    minMaxLine.color=[UIColor orangeColor];
    
    Expression *firstDeriv = [self.expression derivativeWithRespectTo:self.variable];
    Expression *secondDeriv = [self.expression secondDerivativeWithRespectTo:self.variable];
    Equation *first = [firstDeriv equationColored:[UIColor greenColor]];
    first.displayInfo = YES;
    Equation *second = [secondDeriv equationColored:[UIColor yellowColor]];
    second.displayInfo=YES;
    
    return @[expression, minMaxLine, first, second];
}

@end
