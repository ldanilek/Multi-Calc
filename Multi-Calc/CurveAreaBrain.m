//
//  CurveAreaBrain.m
//  Multi-Calc
//
//  Created by Lee Danilek on 8/6/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "CurveAreaBrain.h"
#import "Expression.h"
#import "Equation.h"

@implementation CurveAreaBrain

@synthesize inputTitles=_inputTitles;
@synthesize outputTitles=_outputTitles;

- (void)setCurve:(id<MathExpressionProtocol>)curve {
    _curve=curve;
    self.antidifferentiated=[curve antiderivativeWithRespectTo:[curve independentVariable]];
}

- (void)calculateArea {
    Function antiderivative = [self.antidifferentiated functionWithVariable:[self.curve independentVariable]];
    self.area = antiderivative(self.end)-antiderivative(self.start);
}

- (void)loadInputs {
    self.curve = [Expression expressionForString:[[self.inputs objectAtIndex:0] pad]];
    self.start = [self analyzeExpressionInput:1].value;
    self.end = [self analyzeExpressionInput:1].value;
    [self calculateArea];
}

- (BOOL)inputsGood {
	return YES;
}

- (void)compute
{
	[self loadInputs];
    
	if (![self inputsGood]) return;
    //add programming stuff
    
    self.outputs=[NSArray arrayWithObjects:[NSString displayOfDouble:self.area], [self.antidifferentiated display], nil];
}


- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [NSArray arrayWithObjects:@"Curve", @"start", @"end", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = [NSArray arrayWithObjects:@"Area", @"Antiderivative", nil];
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
        _name = @"Curve Area";
    }
    return _name;
}

- (NSString *)formula
{
    if (!_formula){
        _formula = @"Area under a curve!";
    }
    return _formula;
}

- (BOOL)autoCalculate {
    return YES;
}

- (NSArray *)equationsForGraphing {
    Equation *curve = [[Equation alloc] initWithFunction:[[self.inputs objectAtIndex:0] pad] variable:[self.curve independentVariable]];
    curve.color=[UIColor blackColor];
    Equation *antiderivative = [[Equation alloc] initWithFunction:[self.outputs objectAtIndex:1] variable:[self.curve independentVariable]];
    antiderivative.color=[UIColor yellowColor];
    return @[curve, antiderivative];
}

@end
