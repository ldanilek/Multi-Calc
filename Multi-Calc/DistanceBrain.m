//
//  DistanceBrain.m
//  Programs
//
//  Created by Lee Danilek on 8/10/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "DistanceBrain.h"

@implementation DistanceBrain

@synthesize formula, name;

- (NSString *)name
{
    if (!name){
        name = @"Distance";
    }
    return name;
}

- (void)setOutputsToNil
{
    for (int n=0; n<self.outputs.count; n++) {
        [self.outputs replaceObjectAtIndex:n withObject:[NSNumber numberWithDouble:NIL_VALUE]];
    }
}

- (NSString *)formula
{
    if (!formula){
        formula = @"D is Distance between A and B, where A and B are points in 1, 2, or 3 dimensions. Represent points like x or (x,y) or (x,y,z). M is midpoint between A and B. D=sqrt((x1-x0)^2+(y1-y0)^2); M=((x1+x0)/2, (y1-y0)/2).";
    }
    return formula;
}

@synthesize x1, x0, y1, y0, z1, z0, d;

- (void)compute
{
    self.x0 = [ProgramBrain analyzeCoordinateX:[self.inputs objectAtIndex:0] delegate:self.delegate];
    self.y0 = [ProgramBrain analyzeCoordinateY:[self.inputs objectAtIndex:0] delegate:self.delegate];
    self.z0 = [ProgramBrain analyzeCoordinateZ:[self.inputs objectAtIndex:0] delegate:self.delegate];
    self.x1 = [ProgramBrain analyzeCoordinateX:[self.inputs objectAtIndex:1] delegate:self.delegate];
    self.y1 = [ProgramBrain analyzeCoordinateY:[self.inputs objectAtIndex:1] delegate:self.delegate];
    self.z1 = [ProgramBrain analyzeCoordinateZ:[self.inputs objectAtIndex:1] delegate:self.delegate];
    if ((x0==NIL_VALUE)||(x1==NIL_VALUE)||(y0==NIL_VALUE)||(y1==NIL_VALUE)||(z0==NIL_VALUE)||(z1==NIL_VALUE)) {
        [self setOutputsToNil];
        return;
    }
    
    double(^square)(double) = ^(double toSquare) {
        return toSquare*toSquare;
    };
    double(^average)(double, double) = ^(double first, double second) {
        return (first+second)/2;
    };
    
    double zChangeSquared = square(z1-z0);
    double xChangeSquared = square(x1-x0);
    double yChangeSquared = square(y1-y0);
    double distance = sqrt(xChangeSquared + yChangeSquared + zChangeSquared);
    self.d=distance;
    
    double averageX=average(x0,x1);
    double averageY=average(y0,y1);
    double averageZ=average(z0,z1);
    NSString *midpointOfSegment=[NSString stringWithFormat:@"(%g ,%g ,%g)", averageX,averageY,averageZ];
    
    [self.outputs replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%g", self.d]];
    [self.outputs replaceObjectAtIndex:1 withObject:midpointOfSegment];
}

@synthesize inputs, outputs;

- (NSArray *)inputs
{
    if (!inputs){
        inputs = [[NSMutableArray alloc] initWithObjects:@"A", @"B", nil];
    }
    return inputs;
}

- (NSArray *)outputs
{
    if (!outputs){
        outputs = [[NSMutableArray alloc] initWithObjects:@"d",@"M", nil];
    }
    return outputs;
}


@end
