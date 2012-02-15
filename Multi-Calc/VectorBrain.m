//
//  VectorBrain.m
//  Multi-Calc
//
//  Created by Lee Danilek on 2/1/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import "VectorBrain.h"

@implementation VectorBrain
@synthesize inputs=_inputs;
@synthesize outputs=_outputs;

- (void)compute
{
    vector1 = [[self class] analyzeVector:[self.inputs objectAtIndex:0] delegate:self.delegate];
    vector2 = [[self class] analyzeVector:[self.inputs objectAtIndex:1] delegate:self.delegate];
    point1 = [[self class] analyzeCoordinate:[self.inputs objectAtIndex:2] delegate:self.delegate];
    point2 = [[self class] analyzeCoordinate:[self.inputs objectAtIndex:3] delegate:self.delegate];
    magnitude = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:4] delegate:self.delegate];
    direction = [ProgramBrain analyzeAngle:[self.inputs objectAtIndex:5] outputDefault:NO delegate:self.delegate];
    
	if ((vector1.deltaX==NIL_VALUE)||(vector1.deltaY==NIL_VALUE)||(vector1.deltaZ==NIL_VALUE)||(vector2.deltaX==NIL_VALUE)||(vector2.deltaY==NIL_VALUE)||(vector2.deltaZ==NIL_VALUE)||(magnitude==NIL_VALUE)||(direction==NIL_VALUE)) {
        [self setOutputsToNil];
        return;
    }
    //add programming stuff
    if (point1.x!=NIL_VALUE && point2.x!=NIL_VALUE) {//given both points
        //find vector from points
        answerVector=VectorFromAToB(point1, point2);
        directionAnswer=[self.class directionOfVector:answerVector];
        magnitude=[self.class magnitudeOfVector:answerVector];
    } else if (vector1.deltaX!=NIL_VALUE && vector2.deltaX!=NIL_VALUE) {
        cross=CrossProduct(vector1, vector2);
        dot = DotProduct(vector1, vector2);
    }
    
    [_outputs replaceObjectAtIndex:0 withObject:[self.class displayOfVector:answerVector]];
    [_outputs replaceObjectAtIndex:1 withObject:[self.class displayForValue:directionAnswer delegate:self.delegate]];
    [_outputs replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%g", magnitude]];
}



- (NSArray *)inputs
{
    if (!_inputs){
        _inputs = [[NSMutableArray alloc] initWithObjects:@"V", @"V", @"P0", @"P1", @"|m|", @"∠d", nil];
    }
    return _inputs;
}

- (NSArray *)outputs
{
    if (!_outputs){
        _outputs = [[NSMutableArray alloc] initWithObjects:@"V", @"∠d", @"|m|", @"θ", @"cross", @"dot", nil];
    }
    return _outputs;
}

@synthesize onlyOneInput;

- (BOOL)onlyOneInput {
    return NO;
}

@synthesize formula=_formula;
@synthesize name=_name;

- (void)setOutputsToNil
{
    for (int n=0; n<self.outputs.count; n++) {
        [_outputs replaceObjectAtIndex:n withObject:[NSNumber numberWithDouble:NIL_VALUE]];
    }
}

- (NSString *)name
{
    if (!_name){
        _name = @"Vector";
    }
    return _name;
}

- (NSString *)formula
{
    if (!_formula){
        _formula = @"Find a vector from start point to endpoint, magnitude, or direction (any working combination), and find the dot product and cross product of two vectors as well as the angle between them. Vectors have magnitude and direction and can be described as <∆x,∆y>, because they have no location. Velocity is a vector, including speed and direction. Vectors can be represented by arrows in 2D or 3D space.";
    }
    return _formula;
}


@end
