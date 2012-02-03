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
    vector1 = ThreeDCoordinate([ProgramBrain analyzeCoordinateX:[self.inputs objectAtIndex:0]  delegate:self.delegate], [ProgramBrain analyzeCoordinateY:[self.inputs objectAtIndex:0]  delegate:self.delegate], [ProgramBrain analyzeCoordinateZ:[self.inputs objectAtIndex:0]  delegate:self.delegate]);
    vector2 = ThreeDCoordinate([ProgramBrain analyzeCoordinateX:[self.inputs objectAtIndex:1]  delegate:self.delegate], [ProgramBrain analyzeCoordinateY:[self.inputs objectAtIndex:1]  delegate:self.delegate], [ProgramBrain analyzeCoordinateZ:[self.inputs objectAtIndex:1]  delegate:self.delegate]);
    point1 = ThreeDCoordinate([ProgramBrain analyzeCoordinateX:[self.inputs objectAtIndex:2]  delegate:self.delegate], [ProgramBrain analyzeCoordinateY:[self.inputs objectAtIndex:2]  delegate:self.delegate], [ProgramBrain analyzeCoordinateZ:[self.inputs objectAtIndex:2]  delegate:self.delegate]);
    point2 = ThreeDCoordinate([ProgramBrain analyzeCoordinateX:[self.inputs objectAtIndex:3]  delegate:self.delegate], [ProgramBrain analyzeCoordinateY:[self.inputs objectAtIndex:3]  delegate:self.delegate], [ProgramBrain analyzeCoordinateZ:[self.inputs objectAtIndex:3]  delegate:self.delegate]);
    magnitude = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:4] delegate:self.delegate];
    direction = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:5] delegate:self.delegate];
    
	if ((vector1.x==NIL_VALUE)||(vector1.y==NIL_VALUE)||(vector1.z==NIL_VALUE)||(vector2.x==NIL_VALUE)||(vector2.y==NIL_VALUE)||(vector2.z==NIL_VALUE)||(point1.x==NIL_VALUE)||(point1.y==NIL_VALUE)||(point1.z==NIL_VALUE)||(point2.x==NIL_VALUE)||(point2.y==NIL_VALUE)||(point2.z==NIL_VALUE)||(magnitude==NIL_VALUE)||(direction==NIL_VALUE)) {
        [self setOutputsToNil];
        return;
    }
    //add programming stuff
    
    //[_outputs replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%g", <#output variable#>]];
    //[_outputs replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%g", <#output variable#>]];
}



- (NSArray *)inputs
{
    if (!_inputs){
        _inputs = [[NSMutableArray alloc] initWithObjects:@"V", @"V", @"P", @"P", @"|m|", @"∠d", nil];
    }
    return _inputs;
}

- (NSArray *)outputs
{
    if (!_outputs){
        _outputs = [[NSMutableArray alloc] initWithObjects:@"<#output variable#>", @"<#output variable#>", nil];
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
        _formula = @"Vectors have magnitude and direction and can be described as <∆x,∆y>, because they have no location. Velocity is a vector, including speed and direction. Vectors can be represented by arrows in 2D or 3D space.";
    }
    return _formula;
}


@end
