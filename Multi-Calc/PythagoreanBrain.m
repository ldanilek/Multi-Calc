//
//  PythagoreanBrain.m
//  Programs
//
//  Created by Lee Danilek on 8/2/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "PythagoreanBrain.h"

#import "Equation.h"

typedef struct {
    double x;
    double y;
} Cartesian;

@implementation PythagoreanBrain

- (BOOL)onlyOneInput {
    return NO;
}

- (BOOL)autoCalculate {
    return YES;
}

@synthesize formula, name;

- (NSString *)name
{
    if (!name){
        name = @"Right Triangle";
    }
    return name;
}

- (Cartesian)pointA {
    Cartesian point;
    point.x=self.b.value+1;
    point.y=1;
    return point;
}

- (Cartesian)pointB {
    Cartesian point;
    point.x=1;
    point.y=self.a.value+1;
    return point;
}

- (Cartesian)pointC {
    Cartesian point;
    point.x=1;
    point.y=1;
    return point;
}

- (BOOL)graph {
    return YES;
}

- (NSArray *)equationsForGraphing {
    NumberCoordinate *(^coordinateFromCartesian)(Cartesian) = ^(Cartesian point) {
        return [[NumberCoordinate alloc] initWithX:[NumberValue value:point.x] y:[NumberValue value:point.y] z:[NumberValue error:ERROR_BLANKINPUT]];
    };
    Equation *aEquation = [Equation lineFromPointA:coordinateFromCartesian([self pointB]) toPointB:coordinateFromCartesian([self pointC])];
    aEquation.color=[UIColor blueColor];
    Equation *bEquation = [Equation lineFromPointA:coordinateFromCartesian([self pointA]) toPointB:coordinateFromCartesian([self pointC])];
    bEquation.color=[UIColor blueColor];
    Equation *cEquation = [Equation lineFromPointA:coordinateFromCartesian([self pointA]) toPointB:coordinateFromCartesian([self pointB])];
    cEquation.color=[UIColor blueColor];
    return [NSArray arrayWithObjects:aEquation, bEquation, cEquation, nil];
}

- (NSString *)formula
{
    if (!formula){
        formula = @"a²+b²=c². Input 2 of three values";
    }
    return formula;
}

@synthesize a, b, c;

- (void)compute
{
    self.a = [[self.inputs objectAtIndex:0] analyzeExpression];
    self.b = [[self.inputs objectAtIndex:1] analyzeExpression];
    self.c = [[self.inputs objectAtIndex:2] analyzeExpression];
    if ((![a goodNumber])||(![b goodNumber])||(![c goodNumber])) {
        self.outputs=[NSArray arrayWithObjects:@"Bad", @"Input", @"Retry", nil];
        return;
    }
    if (self.a.error&&self.b.error&&self.c.error) {
        return;
    }
    if (!self.c.value){
        self.c = [[[a multiplyBy:a] add:[b multiplyBy:b]] squareRoot];
    }
    if (!self.b.value){
        self.b = [[[c multiplyBy:c] subtract:[a multiplyBy:a]] squareRoot];
    }
    if (!self.a.value){
        self.a = [[[c multiplyBy:c] subtract:[b multiplyBy:b]] squareRoot];
    }
    self.outputs=[NSArray arrayWithObjects:[self.a display], [self.b display], [self.c display], nil];
}

@synthesize inputTitles=_inputTitles;
@synthesize outputTitles=_outputTitles;

- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [NSArray arrayWithObjects:@"a", @"b", @"c", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = [NSArray arrayWithObjects:@"a", @"b", @"c", nil];
    }
    return _outputTitles;
}

@end
