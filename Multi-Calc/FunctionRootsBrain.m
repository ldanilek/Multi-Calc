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
@synthesize function=_function;
@synthesize expression=_expression;

@synthesize inputTitles=_inputTitles;
@synthesize outputTitles=_outputTitles;

- (NSString *)variable {
    for (NSString *variable in [NSArray arrayWithObjects:@"x", @"y", @"z", @"a", @"b", @"c", @"r", @"n", @"t", nil]) {
        if ([self.function containsString:variable]) {
            return variable;
        }
    }
    return nil;
}

- (NSArray *)equationsForGraphing {
    Equation *equation = [[Equation alloc] initWithFunction:self.function variable:[self variable]];
    if ([[self variable] equals:@"x"]||![self variable]) {
        return @[equation];
    }
    return nil;
}

- (void)loadInputs {
    self.function = [self.inputs objectAtIndex:0];
    self.guess = [self analyzeExpressionInput:1].value;
}

- (BOOL)inputsGood {
	return YES;
}

- (void)compute
{
	[self loadInputs];
    
	if (![self inputsGood]) return;
    //add programming stuff
    self.expression = [Expression expressionForString:self.function];
    NSString *variable = [self.function variable];
    RootOneVariable rootsBlock = [self.expression rootWithVariable:variable];
    
    double root = rootsBlock(self.guess, 100);
    
    self.outputs=[NSArray arrayWithObjects:[NSString displayOfDouble:root], nil];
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
