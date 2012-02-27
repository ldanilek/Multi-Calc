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

@synthesize point1, point2, d;

- (void)compute
{
    self.point1 = [[self.inputs objectAtIndex:0] analyzePointDelegate:self.delegate];
    self.point2 = [[self.inputs objectAtIndex:1] analyzePointDelegate:self.delegate];
    if ((!GoodCoordinate(self.point1))||(!GoodCoordinate(self.point2))) {
        [self setOutputsToNil];
        return;
    }
    
    NumberValue(^square)(NumberValue) = ^(NumberValue toSquare) {
        return Multiply(toSquare, toSquare);
    };
    NumberValue(^average)(NumberValue, NumberValue) = ^(NumberValue first, NumberValue second) {
        return Divide(Add(first,second),value(2));
    };
    
    NumberValue zChangeSquared = square(Subtract(point2.z,point1.z));
    NumberValue xChangeSquared = square(Subtract(point2.x,point1.x));
    NumberValue yChangeSquared = square(Subtract(point2.y,point1.y));
    NumberValue distance = value(sqrt(Add(Add(xChangeSquared,yChangeSquared),zChangeSquared).value));
    self.d=distance;
    
    NumberValue averageX=average(point1.x,point2.x);
    NumberValue averageY=average(point1.y,point2.y);
    NumberValue averageZ=average(point1.z,point2.z);
    NSString *midpointOfSegment=[NSString stringWithFormat:@"(%@, %@, %@)", [NSString displayOfValue:averageX delegate:self.delegate], [NSString displayOfValue:averageY delegate:self.delegate], [NSString displayOfValue:averageZ delegate:self.delegate]];
    [self.outputs replaceObjectAtIndex:0 withObject:[NSString displayOfValue:self.d delegate:self.delegate]];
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
