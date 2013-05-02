//
//  FunctionRootsBrain.m
//  Multi-Calc
//
//  Created by Lee Danilek on 6/14/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "FunctionRootsBrain.h"
#import "Expression.h"
#import "Equation.h"

@implementation FunctionRootsBrain

@synthesize guess=_guess;
@synthesize expression=_expression;

@synthesize inputTitles=_inputTitles;
@synthesize outputTitles=_outputTitles;

@synthesize variable=_variable;

- (BOOL)autoCalculate {
    return NO;
}

- (NSString *)variable {
    if (!_variable.length) {
        return [self.expression independentVariable];
    }
    return _variable;
}

- (BOOL)graph {
    return YES;
}

- (NSArray *)equationsForGraphing {
    if (!self.expression) {
        [self compute];
    }
    Equation *equation = [self.expression equationColored:[UIColor blueColor]];
    equation.displayInfo=YES;
    return @[equation];
}

- (void)loadInputs {
    self.variable=self.inputs[2];
    self.expression = [Expression expressionForString:[self.inputs objectAtIndex:0]];
    self.guess = [self analyzeExpressionInput:1].value;
}

- (BOOL)inputsGood {
	return YES;
}

#define PRECISION 200

- (void)setExpression:(id<MathExpressionProtocol>)expression {
    _expression=expression;
    self.rootFinder=[expression rootWithVariable:self.variable];
}

- (void)setGuess:(double)guess {
    _guess=guess;
    self.root=self.rootFinder(guess, PRECISION);
}

- (void)compute
{
	[self loadInputs];
    
	if (![self inputsGood]) return;
    //add programming stuff
    
    self.outputs=[NSArray arrayWithObjects:[NSString displayOfDouble:self.root], nil];
}


- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [NSArray arrayWithObjects:@"Expression", @"Guess", @"Variable", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = [NSArray arrayWithObjects:@"root", nil];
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
        _name = @"Roots";
    }
    return _name;
}

- (NSString *)formula
{
    if (!_formula){
        _formula = [NSString stringWithFormat:@"Type in expression which equals zero like 3x+2. Enter a guess (or leave blank for guess 0) at where the root is. The guess doesn't have to be near the root, but to find different roots you need to change your guess. The expression must be differentiable between the guess and the root because Newton's method is used. From what the dev can understand from the Wikipedia page animation for Newton's method, it finds the roots of tangent lines in a repeating pattern to follow the slope toward the destination root. In this calculation, the pattern is repeated %d times.", PRECISION];
    }
    return _formula;
}


@end
