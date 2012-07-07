//
//  DistanceBrain.m
//  Programs
//
//  Created by Lee Danilek on 8/10/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "DistanceBrain.h"

#import "Equation.h"

@implementation DistanceBrain

- (NSArray *)equationsForGraphing {
    Equation *equation = [Equation lineFromPointA:self.point1 toPointB:self.point2];
    equation.color.uiColor=[UIColor brownColor];
    return [NSArray arrayWithObject:equation];
}

@synthesize formula, name;

- (NSString *)name
{
    if (!name){
        name = @"Distance";
    }
    return name;
}

- (NSString *)formula
{
    if (!formula){
        formula = @"D is Distance between A and B, where A and B are points in 1, 2, or 3 dimensions. Represent points like x or (x,y) or (x,y,z). M is midpoint between A and B. D=sqrt((x1-x0)^2+(y1-y0)^2); M=((x1+x0)/2, (y1-y0)/2).";
    }
    return formula;
}

@synthesize point1, point2, d;

- (void)compute
{
    self.point1 = [[self.inputs objectAtIndex:0] analyzePoint];
    self.point2 = [[self.inputs objectAtIndex:1] analyzePoint];
    if ((![self.point1 good])||(![self.point2 good])) {
        self.outputs=[NSArray arrayWithObject:@"Bad Input"];
        return;
    }
    
    self.d=[point1 distanceToPoint:point2];
    
    NumberCoordinate * midpoint = [point1 midpointWithPoint:point2];
    NSString *midpointOfSegment=[midpoint display];
    self.outputs=[NSArray arrayWithObjects:[self.d display], midpointOfSegment, nil];
}

@synthesize inputTitles=_inputTitles, outputTitles=_outputTitles;

- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [NSArray arrayWithObjects:@"A", @"B", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = [NSArray arrayWithObjects:@"d",@"M", nil];
    }
    return _outputTitles;
}


@end
