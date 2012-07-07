//
//  PolygonAreaBrain.m
//  Multi-Calc
//
//  Created by Lee Danilek on 2/5/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import "PolygonAreaBrain.h"
#import "Equation.h"

@implementation PolygonAreaBrain

@synthesize points=_points;

@synthesize equationsForGraphing=_equationsForGraphing;

- (NSMutableArray *)equationsForGraphing {
    if (!_equationsForGraphing) {
        _equationsForGraphing=[[NSMutableArray alloc] initWithCapacity:self.possiblePoints];
    }
    return _equationsForGraphing;
}

@synthesize possiblePoints=_possiblePoints;

- (unsigned int)possiblePoints {
    if (!_possiblePoints) {
        _possiblePoints=20;
    }
    return _possiblePoints;
}

- (void)compute
{
    self.equationsForGraphing=nil;
    self.points=[[NSMutableArray alloc] initWithCapacity:self.possiblePoints];
    for (NSString *input in self.inputs) {
        if (input.length) {
            [self.points addObject:input];
        }
    }
    perimeter=[NumberValue value:0];
    area=[NumberValue value:0];
    //add programming stuff
    
    NumberMatrix *(^matrixFromPoints)(NumberCoordinate *, NumberCoordinate *) = ^(NumberCoordinate * first, NumberCoordinate * second) {
        NumberMatrix * matrix = [[NumberMatrix alloc] initWithColumns:2 rows:2];
        matrix.topLeft=first.x.value;
        matrix.topRight=first.y.value;
        matrix.bottomLeft=second.x.value;
        matrix.bottomRight=second.y.value;
        return matrix;
    };
    
    for (int n=0; n<self.points.count; n++) {
        NumberCoordinate * firstPoint = [[self.points objectAtIndex:n] analyzePoint];
        NumberCoordinate * secondPoint;
        if (n==self.points.count-1) {
            secondPoint=[[self.points objectAtIndex:0] analyzePoint];
        } else {
            secondPoint=[[self.points objectAtIndex:n+1] analyzePoint];
        }
        Equation *equationBetweenFirstAndSecond = [Equation lineFromPointA:firstPoint toPointB:secondPoint];
        equationBetweenFirstAndSecond.color.uiColor=[UIColor orangeColor];
        [self.equationsForGraphing addObject:equationBetweenFirstAndSecond];
        perimeter.value+= [firstPoint distanceToPoint:secondPoint].value;
        area.value+=[matrixFromPoints(firstPoint, secondPoint) determinant].value;
    }
    area=[area divideBy:[NumberValue value:2]];
    if (area.value<0) {
        area=[[NumberValue value:-1] multiplyBy:area];
    }
    
    self.outputs=[NSArray arrayWithObjects:[area display], [perimeter display], nil];
}

@synthesize inputTitles=_inputTitles;
@synthesize outputTitles=_outputTitles;

- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [[NSMutableArray alloc] initWithObjects:@"P", @"P", @"P", @"P", @"P", @"P",@"P", @"P",@"P", @"P",@"P", @"P",@"P", @"P",@"P", @"P",@"P", @"P",@"P", @"P", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = [[NSMutableArray alloc] initWithObjects:@"A", @"P", nil];
    }
    return _outputTitles;
}

@synthesize onlyOneInput;

- (BOOL)onlyOneInput {
    return NO;
}

@synthesize formula=_formula;
@synthesize name=_name;

- (NSString *)name
{
    if (!_name){
        _name = @"Polygon Area";
    }
    return _name;
}

- (NSString *)formula
{
    if (!_formula){
        _formula = @"Area and perimeter of polygon given 2D coordinates of vertices in order.";
    }
    return _formula;
}


@end
