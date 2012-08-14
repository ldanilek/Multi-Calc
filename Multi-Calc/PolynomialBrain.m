//
//  PolynomialBrain.m
//  Multi-Calc
//
//  Created by Lee Danilek on 7/31/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "PolynomialBrain.h"
#import "Expression.h"
#import "NSDecimalNumber+AdvancedMath.h"
#import "Equation.h"

@implementation PolynomialBrain

@synthesize inputTitles=_inputTitles;
@synthesize outputTitles=_outputTitles;

- (NSArray *)equationsForGraphing {
    if (!self.polynomial) {
        [self compute];
    }
    
    Equation *input = [[Equation alloc] initWithExpression:self.inputExpression];
    input.color=[UIColor blackColor];
    Equation *output = [[Equation alloc] initWithExpression:self.polynomial];
    output.color=[UIColor blueColor];
    return [NSArray arrayWithObjects:input, output, nil];
}

- (void)loadInputs {
    self.variable=[self.inputs objectAtIndex:2];
    self.inputExpression = [Expression expressionForString:[self.inputs objectAtIndex:0]];
    NumberValue *degree = [self analyzeExpressionInput:1];
    self.degree = [[degree real] unsignedIntValue];
    if (degree.error) {
        self.degree=0;
    }
}

- (BOOL)inputsGood {
	if (NO) {
        self.outputs=[NSArray arrayWithObject:@"Error"];
        return NO;
    }
	return YES;
}

#define MAX_TIME_SIMPLIFYING 10.0 //seconds

- (NSString *)variable {
    if (!_variable.length) {
        return [self.inputExpression independentVariable];
    }
    return _variable;
}

- (void)compute
{
	[self loadInputs];
    NSDate *startTime = [NSDate date];
    
	if (![self inputsGood]) return;
    //add programming stuff
    
    NSMutableArray *additionalOperands = [NSMutableArray arrayWithCapacity:self.degree];
    self.polynomial=[Expression expressionType:OperationAdd operand:[[Expression alloc] init] additionalOperands:additionalOperands];
    id <MathExpressionProtocol> currentDerivative = self.inputExpression;
    Expression *variable = [[Expression alloc] init];
    variable.variable=self.variable;
    variable.operation=OperationVariable;
    for (int power=0; power<=self.degree; power++) {
        Function derivativeFunction = [currentDerivative functionWithVariable:self.variable];
        double valueAtZero = derivativeFunction(0);
        NSDecimalNumber *coefficient = [[NSDecimalNumber alloc] initWithDouble:valueAtZero];
        if (valueAtZero && power) {//don't do it if 0
            Expression *variableToPower;
            if (power==1) {
                variableToPower = variable;
            } else {
                NSDecimalNumber *exponent = [NSDecimalNumber decimalNumberWithMantissa:power exponent:0 isNegative:NO];
                NSDecimalNumber *divide = [exponent factorial];
                variableToPower = [Expression expressionType:OperationMultiply operand:[Expression expressionType:OperationPower operand:variable additionalOperands:@[exponent]] additionalOperands:@[[divide reciprocal]]];
            }
            Expression *multipliedByCoefficient =[Expression expressionType:OperationMultiply operand:coefficient additionalOperands:@[variableToPower]];
            
            if (valueAtZero==1) {
                multipliedByCoefficient=variableToPower;
            }
            [additionalOperands addObject:multipliedByCoefficient];
            
        }
        
        if (!power) {
            self.polynomial.operand=coefficient;
        }
        currentDerivative = [currentDerivative derivativeWithRespectTo:self.variable];
    }
    [self.polynomial reverseAllOperands];
    
    NSOperationQueue *queue = [[NSOperationQueue alloc] init];
    NSBlockOperation *simplifyOperation = [NSBlockOperation blockOperationWithBlock:^{
        @autoreleasepool {
            self.polynomial=[self.polynomial simplified];
        }
    }];
    [queue addOperation:simplifyOperation];
    
    BOOL(^shortTime)(void) = ^(void) {
        NSDate *now = [NSDate date];
        NSTimeInterval interval = [now timeIntervalSinceDate:startTime];
        return (BOOL)(interval<MAX_TIME_SIMPLIFYING);
    };
    while (shortTime()&&queue.operationCount) {//it hasn't been too long and simplifying isn't finished
        sleep(.2);
        //do nothing
    }
    if (queue.operationCount) {
        [simplifyOperation cancel];//how to get this to work?
        if (queue.operationCount)[queue cancelAllOperations];//does this do everything to cancel it?
    }
    
    self.outputs=[NSArray arrayWithObject:[self.polynomial display]];
}

@synthesize inputs=_inputs;

- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [NSArray arrayWithObjects:@"Expression", @"Degree", @"Variable", nil];
    }
    return _inputTitles;
}

- (NSArray *)inputs {
    if (!_inputs) {
        _inputs=[NSArray arrayWithObjects:@"", @"5", @"", nil];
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
        _name = @"Polynomial";
    }
    return _name;
}

- (NSString *)formula
{
    return [NSString stringWithFormat:@"<p>Polynomial estimate of %@ is %@.</p><p>Input any expression, like (x+3)^2, and it will be simplified (in this case to x^2+6x+9). Sometimes the answer can't be exact, so it makes a good approximation. For example, check out the graph when you type cos(x). The second input is for the max degree. This must be small for performance reasons (probably under 30). The maximum computation time is 10 seconds.<p>", [[self.inputs objectAtIndex:0] pad], [[self.outputs objectAtIndex:0] stringByReplacingOccurrencesOfString:@"+" withString:@" + "]];
}

- (BOOL)autoCalculate {
    return YES;
}

@end
