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
    if ((!GoodValue(x0))||(!GoodValue(x1))||(!GoodValue(y0))||(!GoodValue(y1))||(!GoodValue(z0))||(!GoodValue(z1))) {
        [self setOutputsToNil];
        return;
    }
    
    NumberValue(^square)(NumberValue) = ^(NumberValue toSquare) {
        return Multiply(toSquare, toSquare);
    };
    NumberValue(^average)(NumberValue, NumberValue) = ^(NumberValue first, NumberValue second) {
        return Divide(Add(first,second),value(2));
    };
    
    NumberValue zChangeSquared = square(Subtract(z1,z0));
    NumberValue xChangeSquared = square(Subtract(x1,x0));
    NumberValue yChangeSquared = square(Subtract(y1,y0));
    NumberValue distance = value(sqrt(Add(Add(xChangeSquared,yChangeSquared),zChangeSquared).value));
    self.d=distance;
    
    NumberValue averageX=average(x0,x1);
    NumberValue averageY=average(y0,y1);
    NumberValue averageZ=average(z0,z1);
    NSString *midpointOfSegment=[NSString stringWithFormat:@"(%@, %@, %@)", [self.class displayForValue:averageX delegate:self.delegate], [self.class displayForValue:averageY delegate:self.delegate], [self.class displayForValue:averageZ delegate:self.delegate]];
    [self.outputs replaceObjectAtIndex:0 withObject:[self.class displayForValue:self.d delegate:self.delegate]];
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
