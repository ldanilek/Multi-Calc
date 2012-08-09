//
//  SlopeBrain.m
//  Multi-Calc
//
//  Created by Lee Danilek on 8/5/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "SlopeBrain.h"
#import "Expression.h"
#import "Equation.h"

@implementation SlopeBrain

@synthesize inputTitles=_inputTitles;
@synthesize outputTitles=_outputTitles;

- (void)loadInputs {
    self.equation = [Expression expressionForString:[self.inputs objectAtIndex:0]];
    self.x = [[self analyzeExpressionInput:1].real doubleValue];
}

- (void)setEquation:(id<MathExpressionProtocol>)equation {
    _equation=equation;
    self.variable=[equation independentVariable];
    self.slope=[equation slopeWithRespectTo:self.variable];
    self.derivative=[equation derivativeWithRespectTo:self.variable];
}

- (void)setX:(double)x {
    _x=x;
    self.slopeAtX=self.slope(x);
    
    //y=m(x-x1)+y1
    //y=mx+(y1-mx1)
    if (self.slopeAtX) {
        Expression *variable = [[Expression alloc] init];
        variable.variable=self.variable;
        variable.operation=OperationVariable;
        id <MathExpressionProtocol> slope = [[NSDecimalNumber alloc] initWithDouble:self.slopeAtX];
        double pointY = [self.equation functionWithVariable:self.variable](self.x);//value at 0
        double x1TimesSlope = -1*self.x*self.slopeAtX;
        id <MathExpressionProtocol> constant = [[NSDecimalNumber alloc] initWithDouble:x1TimesSlope+pointY];
        Expression *slopeTimesVariable = [Expression expressionType:OperationMultiply operand:slope additionalOperands:@[variable]];
        self.tangent = [Expression expressionType:OperationAdd operand:slopeTimesVariable additionalOperands:@[constant]];
    } else {
        double pointY = [self.equation functionWithVariable:self.variable](self.x);//value at 0
        id <MathExpressionProtocol> constant = [[NSDecimalNumber alloc] initWithDouble:pointY];
        self.tangent = constant;
    }
    
    
}

- (void)compute
{
	[self loadInputs];
    
    self.outputs=[NSArray arrayWithObjects:[NSString displayOfDouble:self.slopeAtX], [self.tangent display], [self.derivative display], nil];
}


- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [NSArray arrayWithObjects:@"Expression", @"x", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = [NSArray arrayWithObjects:@"Slope", @"Tangent", @"Derivative", nil];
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
        _name = @"Slope";
    }
    return _name;
}

- (NSString *)formula
{
    if (!_formula){
        _formula = @"Find the slope of any function at any given x (leave x blank for 0). Also see the equation of the line tangent to the given function at the specified x. In the graph, your expression input is black, the tangent line is orange, and the derivative is yellow.";
    }
    return _formula;
}

- (BOOL)autoCalculate {
    return YES;
}

- (NSArray *)equationsForGraphing {
    [self compute];
    Equation *input = [[Equation alloc] initWithFunction:[[self.inputs objectAtIndex:0] pad] variable:self.variable];
    input.color=[UIColor blackColor];
    Equation *derivative = [[Equation alloc] initWithFunction:[[self.outputs objectAtIndex:2] pad] variable:self.variable];
    derivative.color=[UIColor yellowColor];
    Equation *tangent = [[Equation alloc] initWithFunction:[[self.outputs objectAtIndex:1] pad] variable:self.variable];
    tangent.color=[UIColor orangeColor];
    
    Function function = [self.equation functionWithVariable:[self.equation independentVariable]];
    double y=0;
    if (function)y=function(self.x);
    NumberCoordinate *onXAxis = [[NumberCoordinate alloc] initWithX:[NumberValue value:self.x] y:[NumberValue value:0] z:[NumberValue error:ERROR_BLANKINPUT]];
    NumberCoordinate *onLine = [[NumberCoordinate alloc] initWithX:[NumberValue value:self.x] y:[NumberValue value:y] z:[NumberValue error:ERROR_BLANKINPUT]];
    Equation *xLine = [Equation lineFromPointA:onXAxis toPointB:onLine];
    xLine.color=[UIColor greenColor];
    
    return @[input, derivative, tangent, xLine];
}

@end
