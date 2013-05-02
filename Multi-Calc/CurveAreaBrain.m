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
}

- (void)calculateArea {
    Function2Inputs antidiff = [self.curve definiteIntegralWithRespectTo:self.variable];
    self.area=antidiff(self.start, self.end);
}

- (void)numericallyCalculateArea {
    Function2Inputs fnInt = [self.curve numericalDefiniteIntegralWithRespectTo:self.variable];
    self.area=fnInt(self.start, self.end);
}

- (void)loadInputs {
    self.variable=[self.inputs objectAtIndex:3];
    self.curve = [Expression expressionForString:[self.inputs objectAtIndex:0]];
    NSString *startString = [self.inputs objectAtIndex:1];//need to manipulate if x=3
    NSString *endString = [self.inputs objectAtIndex:2];
    if ([startString containsString:@"="]) {
        int locationOfEquals = [startString rangeOfString:@"="].location;
        startString = [startString substringFromIndex:locationOfEquals+1];
    }
    if ([endString containsString:@"="]) {
        int locationOfEquals = [endString rangeOfString:@"="].location;
        endString = [endString substringFromIndex:locationOfEquals+1];
    }
    self.start = [startString analyzeExpression].value;
    self.end = [endString analyzeExpression].value;
}

- (void)compute
{
	[self loadInputs];
    //add programming stuff
    
    [self numericallyCalculateArea];
    
    self.outputs=[NSArray arrayWithObjects:[NSString displayOfDouble:self.area], @"Please wait...", nil];
}

- (void)slowCompute { //uses indefinite integrals
    self.antidifferentiated=[self.curve antiderivativeWithRespectTo:self.variable];
    NSString *antiderivativeDisplay = [[self.antidifferentiated display] stringByAppendingString:@"+c"];
    if (!antiderivativeDisplay) {
        antiderivativeDisplay=@"Difficult integral. Updates will fix.";
    }
    
    [self calculateArea];
    
    self.outputs=[NSArray arrayWithObjects:[NSString displayOfDouble:self.area], antiderivativeDisplay, nil];
}


- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [NSArray arrayWithObjects:@"Curve", @"start", @"end", @"variable", nil];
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
    return [NSString stringWithFormat:@"Area under a curve! Indefinite integral is %@. Input curve expression like x^2+5 and find the area beneath it from x=2 to x=4. Not all curves will work, mostly because the developer is currently taking Calculus in school (full coverage coming soon).", [self.antidifferentiated display]];
}

- (BOOL)autoCalculate {
    return NO; //don't autocalculate! antiderivatives might be slow or impossible
}

- (NSString *)variable {
    if (!_variable.length) {
        return [self.curve independentVariable];
    }
    return _variable;
}

#define DENSITY 20.0

- (BOOL)graph {
    return YES;
}

- (NSArray *)equationsForGraphing {
    if (!self.curve) {
        [self compute];
    }
    NSMutableArray *equations = [NSMutableArray arrayWithCapacity:DENSITY+5];
    
    Equation *curve= [self.curve equationColored:[UIColor blackColor]];
    curve.displayInfo=YES;
    [equations addObject:curve];
    Equation *antiderivative = [self.antidifferentiated equationColored:[UIColor yellowColor]];
    antiderivative.displayInfo=YES;
    if (antiderivative) [equations addObject:antiderivative];
    
    Function function = [self.curve functionWithVariable:[self.curve independentVariable]];
    double increment = (self.end-self.start)/DENSITY;
    //double increment = INCREMENT;
    if (increment) {//otherwise increment is 0 and leads to infinite loop
        for (double x=self.start; x<=(self.end+increment); x+=increment) {//draw lines
            double y=0;
            if (function) {
                y = function(x);
            }
            
            NumberCoordinate *topCoord =[[NumberCoordinate alloc] initWithX:[NumberValue value:x] y:[NumberValue value:y] z:[NumberValue error:ERROR_BLANKINPUT]];
            NumberCoordinate *bottomCoord = [[NumberCoordinate alloc] initWithX:[NumberValue value:x] y:[NumberValue value:0] z:[NumberValue error:ERROR_BLANKINPUT]];
            Equation *line = [Equation lineFromPointA:topCoord toPointB:bottomCoord];
            line.color=[UIColor orangeColor];
            if (x==self.start||x>=self.end) {//endpoints
                line.color=[UIColor blackColor];
            }
            [equations addObject:line];
        }
    }
    
    
    return [equations copy];
}

@end
