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
    Equation *input = [[Equation alloc] initWithFunction:[[self.inputs objectAtIndex:0] pad] variable:self.variable];
    Equation *output = [[Equation alloc] initWithFunction:[self.outputs objectAtIndex:0] variable:self.variable];
    output.color=[UIColor blueColor];
    return [NSArray arrayWithObjects:input, output, nil];
}

- (void)loadInputs {
    self.inputExpression = [Expression expressionForString:[[self.inputs objectAtIndex:0] pad]];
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

- (void)compute
{
	[self loadInputs];
    
	if (![self inputsGood]) return;
    //add programming stuff
    
    self.variable=nil;
    if ([self.inputExpression respondsToSelector:@selector(independentVariable)]) {
        self.variable = [(Expression *)self.inputExpression independentVariable];
    }
    if (!self.variable) {
        self.variable=@"x";
    }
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
            NSDecimalNumber *exponent = [NSDecimalNumber decimalNumberWithMantissa:power exponent:0 isNegative:NO];
            NSDecimalNumber *divide = [exponent factorial];
            Expression *variableToPower = [Expression expressionType:OperationDivide operand:[Expression expressionType:OperationPower operand:variable additionalOperands:@[exponent]] additionalOperands:@[divide]];
            Expression *multipliedByCoefficient =[Expression expressionType:OperationMultiply operand:coefficient additionalOperands:@[variableToPower]];
            [additionalOperands addObject:multipliedByCoefficient];
        }
        
        if (!power) {
            self.polynomial.operand=coefficient;
        }
        currentDerivative = [currentDerivative derivativeWithRespectTo:self.variable];
    }
    /*
    id newOperand = [additionalOperands lastObject];
    [additionalOperands removeLastObject];
    id newLastOperand = self.polynomial.operand;
    self.polynomial.operand=newOperand;
     
    
    [additionalOperands addObject:newLastOperand];*/
    [self.polynomial reverseAllOperands];
    
    self.polynomial=[self.polynomial simplified];
    self.outputs=[NSArray arrayWithObjects:[self.polynomial display], nil];
}

@synthesize inputs=_inputs;

- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [NSArray arrayWithObjects:@"Equation", @"Degree", nil];
    }
    return _inputTitles;
}

- (NSArray *)inputs {
    if (!_inputs) {
        _inputs=[NSArray arrayWithObjects:@"", @"5", nil];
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
    return [NSString stringWithFormat:@"<p>Polynomial estimate of %@ is %@.</p><p>Input any expression, like (x+3)^2, and it will be simplified (in this case to x^2+6x+9). Sometimes the answer can't be exact, so it makes a good approximation. For example, check out the graph when you type cos(x). The second input is for the max degree. This must be small for performance reasons (probably under 20).<p>", [[self.inputs objectAtIndex:0] pad], [self.outputs objectAtIndex:0]];
}

- (BOOL)autoCalculate {
    return YES;
}

@end
