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

@synthesize outputTitles=_outputTitles;

- (void)loadInputs {
    self.variable=[self.inputs objectAtIndex:2];
    self.equation = [Expression expressionForString:[self.inputs objectAtIndex:0] withVariables:@[self.variable]];
    self.x = [[self analyzeExpressionInput:1].real doubleValue];
}

- (NSString *)variable {
    if (!_variable.length) {
        if (![self.equation independentVariable]) {
            return @"x";
        }
        return [self.equation independentVariable];//don't set variable
    }
    return _variable;
}

- (void)setEquation:(id<MathExpressionProtocol>)equation {
    _equation=equation;
    self.slope=[equation slopeWithRespectTo:self.variable]; //this uses partial derivative
    self.derivative=[equation derivativeWithRespectTo:self.variable]; //this uses implicit differentiation
}

- (void)setX:(double)x {
    _x=x;
    self.slopeAtX=self.slope(x);
    self.perpendicularSlopeAtX=-1/self.slopeAtX;
    
    //y=m(x-x1)+y1
    //y=mx+(y1-mx1)
    if (self.slopeAtX) {
        Expression *variable = [[Expression alloc] init];
        variable.variable=self.variable;
        variable.operation=OperationVariable;
        id <MathExpressionProtocol> slope = [[DecimalNumber alloc] initWithDouble:self.slopeAtX];
        id <MathExpressionProtocol> perpendicularSlope = [[DecimalNumber alloc] initWithDouble:self.perpendicularSlopeAtX];
        double pointY = [self.equation functionWithVariable:self.variable](self.x);//value at 0
        if (isnan(pointY)) {
            //value, and therefore slope, should not exist
            self.tangent = [DecimalNumber numberNotANumber];
            self.perpendicular = [DecimalNumber numberNotANumber];
            self.slopeAtX=nan("no slope");
            return;
        }
        double x1TimesSlope = -1*self.x*self.slopeAtX;
        double perpX1TimesSlope = -1*self.x*self.perpendicularSlopeAtX;
        id <MathExpressionProtocol> constant = [[DecimalNumber alloc] initWithDouble:x1TimesSlope+pointY];
        id <MathExpressionProtocol> perpConstant = [[DecimalNumber alloc] initWithDouble:perpX1TimesSlope+pointY];
        Expression *slopeTimesVariable = [Expression expressionType:OperationMultiply operand:slope additionalOperands:@[variable]];
        Expression *perpSlopeTimesVariable = [Expression expressionType:OperationMultiply operand:perpendicularSlope additionalOperands:@[variable]];
        self.tangent = [[Expression expressionType:OperationAdd operand:slopeTimesVariable additionalOperands:@[constant]] simplified];
        self.perpendicular=[[Expression expressionType:OperationAdd operand:perpSlopeTimesVariable additionalOperands:@[perpConstant]] simplified];
    } else {
        double pointY = [self.equation functionWithVariable:self.variable](self.x);//value at 0
        id <MathExpressionProtocol> constant = [[DecimalNumber alloc] initWithDouble:pointY];
        self.tangent = constant;
        self.perpendicular=[Expression expressionForString:@"0"];
    }
    
    
}

- (void)compute
{
	[self loadInputs];
    
    self.outputs=[NSArray arrayWithObjects:[NSString displayOfDouble:self.slopeAtX], [self.derivative display], [self.tangent display], [self.perpendicular display], nil];
}


- (NSArray *)inputTitles
{
    return [NSArray arrayWithObjects:@"Expression", self.variable, @"variable", nil];;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = [NSArray arrayWithObjects:@"Slope", @"Derivative", @"Tangent", @"Normal", nil];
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
        _formula = @"Find the slope of any function at any given x (leave x blank for 0). Also see the equation of the line tangent to the given function at the specified x and the equation of the normal line (perpendicular to the tangent) at the given x. In the graph, your expression input is black, the tangent line is orange, and the derivative is yellow.";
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
    Equation *input = [self.equation equationColored:[UIColor blackColor]];
    input.displayInfo=YES;
    
    Equation *derivative = [self.derivative equationColored:[UIColor yellowColor]];
    derivative.displayInfo=YES;
    
    Equation *tangent = [self.tangent equationColored:[UIColor orangeColor]];
    Equation *perpendicular = [self.perpendicular equationColored:[UIColor orangeColor]];
    
    Function function = [self.equation functionWithVariable:[self.equation independentVariable]];
    double y=0;
    if (function) y=function(self.x);
    NumberCoordinate *onXAxis = [[NumberCoordinate alloc] initWithX:[NumberValue value:self.x] y:[NumberValue value:0] z:[NumberValue error:ERROR_BLANKINPUT]];
    NumberCoordinate *onLine = [[NumberCoordinate alloc] initWithX:[NumberValue value:self.x] y:[NumberValue value:y] z:[NumberValue error:ERROR_BLANKINPUT]];
    Equation *xLine = [Equation lineFromPointA:onXAxis toPointB:onLine];
    xLine.color=[UIColor greenColor];
    
    return @[input, derivative, tangent, perpendicular, xLine];
}

@end
