//
//  PolynomialBrain.m
//  Multi-Calc
//
//  Created by Lee Danilek on 7/31/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "PolynomialBrain.h"
#import "Expression.h"
#import "DecimalNumber.h"
#import "Equation.h"
#import "MCCancel.h"

@implementation PolynomialBrain

@synthesize inputTitles=_inputTitles;
@synthesize outputTitles=_outputTitles;

- (BOOL)graph {
    return YES;
}

- (NSArray *)equationsForGraphing {
    if (!self.inputExpression) {
        [self compute];
    }
    Equation *input = [self.inputExpression equationColored:[UIColor blackColor]];
    input.displayInfo=YES;
    
    Equation *polynomial = [self.polynomial equationColored:[UIColor blueColor]];
    polynomial.displayInfo=YES;
    
    return @[input, polynomial];
}

- (void)loadInputs {
    self.variable=[self.inputs objectAtIndex:2];
    self.inputExpression=nil;
    self.inputExpression = [Expression expressionForString:[[self.inputs objectAtIndex:0] pad] withVariables:@[self.variable, @"x"]];
    NumberValue *degree = [self analyzeExpressionInput:1];
    self.degree = [[degree real] intValue];
    if (degree.error) {
        self.degree=0;
    }
    self.x=[[self analyzeExpressionInput:3].real doubleValue];
}

- (BOOL)inputsGood {
	/*if (NO) {
        self.outputs=[NSArray arrayWithObject:@"Error"];
        return NO;
    }*/
	return YES;
}

#define MAX_TIME_SIMPLIFYING 10.0 //seconds

- (NSString *)variable {
    if (!_variable.length) {
        if (![self.inputExpression independentVariable]) {
            return @"x";
        }
        return [self.inputExpression independentVariable];
    }
    return _variable;
}

- (void)compute
{
	[self loadInputs];
    
	if (![self inputsGood]) return;
    //add programming stuff
    
    self.polynomial=[self.inputExpression polynomialEstimateAtX:self.x maxDegree:self.degree withVariable:self.variable];
    
    self.outputs=[NSArray arrayWithObject:[self.polynomial display]];
}

- (void)slowCompute:(MCCancel *)cancel {
    self.polynomial=[self.polynomial simplified:cancel];
    self.outputs=[NSArray arrayWithObject:[self.polynomial display]];
}

@synthesize inputs=_inputs;

- (NSArray *)inputTitles
{
    _inputTitles = [NSArray arrayWithObjects:@"Expression", @"Degree", @"Variable", self.variable, nil];
    return _inputTitles;
}

- (NSArray *)inputs {
    if (!_inputs) {
        _inputs=[NSArray arrayWithObjects:@"", @"5", @"", @"0", nil];
    }
    return _inputs;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = [NSArray arrayWithObjects:@"Polynomial", nil];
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
        _name = @"Approximation";
    }
    return _name;
}

- (NSString *)formula
{
    return [NSString stringWithFormat:@"<p>Polynomial estimate of %@ is %@.</p><p>Input any expression, like (x+3)^2, and it will be simplified (in this case to x^2+6x+9). Sometimes the answer can't be exact, so it makes a good approximation. For example, check out the graph when you type cos(x). The second input is for the max degree. This must be small for performance reasons (probably under 30).<p>", [[self.inputs objectAtIndex:0] pad], [[self.outputs objectAtIndex:0] stringByReplacingOccurrencesOfString:@"+" withString:@" + "]];
}

- (BOOL)autoCalculate {
    return NO;//way too slow and lagging
}

@end
