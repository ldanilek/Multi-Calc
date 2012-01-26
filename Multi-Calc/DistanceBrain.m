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
        formula = @"Distance between A and B";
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
    
    
    double zChangeSquared = pow((z1-z0), 2);
    double xChangeSquared = pow((x1-x0), 2);
    double yChangeSquared = pow((y1-y0), 2);
    double distance = sqrt(xChangeSquared + yChangeSquared + zChangeSquared);
    self.d=distance;
    
    [self.outputs replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%g", self.d]];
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
        outputs = [[NSMutableArray alloc] initWithObjects:@"d", nil];
    }
    return outputs;
}

- (id)init
{
    self = [super init];
    if (self) {
        // Initialization code here.
    }
    
    return self;
}

- (void)dealloc
{/*
    [name release];
    [formula release];
    [inputs release];
    [outputs release];
    [super dealloc];*/
}

@end
