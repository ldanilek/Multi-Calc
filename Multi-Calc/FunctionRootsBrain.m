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

- (BOOL)autoCalculate {
    return YES;
}

- (NSString *)variable {
    NSString *variable=[self.expression independentVariable];
    return variable;
}

- (NSArray *)equationsForGraphing {
    [self compute];
    Equation *equation = [[Equation alloc] initWithExpression:self.expression];
    return @[equation];
}

- (void)loadInputs {
    self.expression = [Expression expressionForString:[self.inputs objectAtIndex:0]];
    self.guess = [self analyzeExpressionInput:1].value;
}

- (BOOL)inputsGood {
	return YES;
}

#define PRECISION 100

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
        _inputTitles = [NSArray arrayWithObjects:@"Expression", @"Guess", nil];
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
        _formula = @"Type in expression which equals zero like 3x+2. Enter a guess (or leave blank for guess 0) at where the root is. The guess doesn't have to be near the root, but to find different roots you need to change your guess.";
    }
    return _formula;
}


@end
