//
//  PlaneBrain.m
//  Multi-Calc
//
//  Created by Lee Danilek on 2/14/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import "PlaneBrain.h"

@implementation PlaneBrain



@synthesize inputs=_inputs;
@synthesize outputs=_outputs;
@synthesize formula=_formula;
@synthesize name=_name;

- (void)compute
{
    point1=[ProgramBrain analyzeCoordinate:[self.inputs objectAtIndex:0] delegate:self.delegate];
    point2=[ProgramBrain analyzeCoordinate:[self.inputs objectAtIndex:1] delegate:self.delegate];
    point3=[ProgramBrain analyzeCoordinate:[self.inputs objectAtIndex:2] delegate:self.delegate];
    //add programming stuff
    Vector vector1=VectorFromAToB(point1, point2);
    Vector vector2=VectorFromAToB(point1, point3);
    Vector cross=CrossProduct(vector1, vector2);
    a=cross.deltaX;
    b=cross.deltaY;
    c=cross.deltaZ;
    d=Add(Add(Multiply(a,point1.x),Multiply(b,point1.y)),Multiply(c,point1.z));
    
    NSString *astring=[self.class displayForValue:a delegate:self.delegate];
    NSString *bstring=[self.class displayForValue:b delegate:self.delegate];
    NSString *cstring=[self.class displayForValue:c delegate:self.delegate];
    NSString *dstring=[self.class displayForValue:d delegate:self.delegate];
    NSString *plane=[NSString stringWithFormat:@"%@x+%@y+%@z=%@", astring, bstring, cstring, dstring];
    [_outputs replaceObjectAtIndex:0 withObject:astring];
    [_outputs replaceObjectAtIndex:1 withObject:bstring];
    [_outputs replaceObjectAtIndex:2 withObject:cstring];
    [_outputs replaceObjectAtIndex:3 withObject:dstring];
    _formula=plane;
}


- (NSArray *)inputs
{
    if (!_inputs){
        _inputs = [[NSMutableArray alloc] initWithObjects:@"P", @"P", @"P", nil];
    }
    return _inputs;
}

- (NSArray *)outputs
{
    if (!_outputs){
        _outputs = [[NSMutableArray alloc] initWithObjects:@"a", @"b", @"c", @"d", nil];
    }
    return _outputs;
}




- (void)setOutputsToNil
{
    for (int n=0; n<self.outputs.count; n++) {
        [_outputs replaceObjectAtIndex:n withObject:[NSNumber numberWithDouble:NIL_VALUE]];
    }
}

- (NSString *)name
{
    if (!_name){
        _name = @"Plane";
    }
    return _name;
}

- (NSString *)formula
{
    if (!_formula){
        _formula = @"Find plane from 3 points in 3D space. To do this longhand, find the cross-product of 2 vectors formed by the points. The components of the cross-product are the coefficients of x, y, and z in the plane. Plug in any point to find the plane equation's constant. To find the cross product, set up a matrix with the following rows: 3 cardinal unit vectors, coefficients of first vector, coefficients of second vector. The determinant of this 3x3 matrix is the cross product, a vector with special relationships to its crossed vectors.";
    }
    return _formula;
}


@end
