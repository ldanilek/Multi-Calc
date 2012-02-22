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
@synthesize formula=_formula;
@synthesize name=_name;

- (void)onlyOneVector {
    Vector(^emptyVector)() = ^ {
        NumberValue x=value(NIL_VALUE);
        x.error=BlankInput;
        NumberValue y=value(NIL_VALUE);
        y.error=BlankInput;
        NumberValue z=value(NIL_VALUE);
        z.error=BlankInput;
        return VectorWithComponents(x, y, z);
    };
    dot=value(NIL_VALUE);
    angleBetween=value(NIL_VALUE);
    cross=emptyVector();
}

- (void)computeFromAnswerVector {
    directionAnswer=[self.class directionOfVector:answerVector];
    magnitude=[self.class magnitudeOfVector:answerVector];
    [self onlyOneVector];
}


- (void)compute
{
    vector1 = [[self class] analyzeVector:[self.inputs objectAtIndex:0] delegate:self.delegate];
    vector2 = [[self class] analyzeVector:[self.inputs objectAtIndex:1] delegate:self.delegate];
    point1 = [[self class] analyzeCoordinate:[self.inputs objectAtIndex:2] delegate:self.delegate];
    point2 = [[self class] analyzeCoordinate:[self.inputs objectAtIndex:3] delegate:self.delegate];
    magnitude = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:4] delegate:self.delegate];
    direction = [ProgramBrain analyzeAngle:[self.inputs objectAtIndex:5] outputDefault:NO delegate:self.delegate];
    direction.unit=Degree;
    if ([self.delegate valueForSettingTitle:@"Radian"]) {
        direction.unit=Radian;
    }
    BOOL from2Points=nonBlankGoodCoordinate(point1)&&nonBlankGoodCoordinate(point2);
    BOOL fromMagAndDir = nonBlankGoodValue(magnitude)&&nonBlankGoodValue(direction);
    BOOL fromVectors= nonBlankGoodVector(vector1)&&nonBlankGoodVector(vector2);
	if (!(from2Points||fromMagAndDir||fromVectors)) {
        [self setOutputsToNil];
        return;
    }
    //add programming stuff
    if (from2Points) {//given both points
        //find vector from points
        answerVector=VectorFromAToB(point1, point2);
        [self computeFromAnswerVector];
    } else if (fromMagAndDir) {
        //sin(direction)=y/magnitude
        NumberValue deltaY= Multiply(magnitude,value(sin(direction.value)));
        //cos(direction)=y/magnitude
        NumberValue deltaX= Multiply(magnitude, value(cos(direction.value)));
        NumberValue deltaZ=value(0);
        answerVector=VectorWithComponents(deltaX, deltaY, deltaZ);
        [self computeFromAnswerVector];
    } else if (fromVectors) {
        answerVector=[self.class sumOfVector1:vector1 andVector2:vector2];
        [self computeFromAnswerVector];
        cross=CrossProduct(vector1, vector2);
        dot = DotProduct(vector1, vector2);
        angleBetween = [self.class angleBetweenVector1:vector1 andVector:vector2];
    }
    NSString *vectorString=[self.class displayOfVector:answerVector delegate:self.delegate];
    NSString *crossString=[self.class displayOfVector:cross delegate:self.delegate];
    [_outputs replaceObjectAtIndex:0 withObject:vectorString];
    [_outputs replaceObjectAtIndex:1 withObject:[self.class displayForValue:directionAnswer delegate:self.delegate]];
    [_outputs replaceObjectAtIndex:2 withObject:[self.class displayForValue:magnitude delegate:self.delegate]];
    [_outputs replaceObjectAtIndex:3 withObject:[self.class displayForValue:angleBetween delegate:self.delegate]];
    [_outputs replaceObjectAtIndex:4 withObject:crossString];
    [_outputs replaceObjectAtIndex:5 withObject:[self.class displayForValue:dot delegate:self.delegate]];
    _formula=[NSString stringWithFormat:@"Vector:%@\nCross Product:%@", vectorString, crossString];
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
        _formula = @"Find a vector from start point to endpoint, magnitude and direction, or sum of 2 other vectors, and find the dot product and cross product of two vectors as well as the angle between them. Vectors have magnitude and direction and can be described as <∆x,∆y,∆z>, because they have no location. Velocity is a vector, including speed and direction. Vectors can be represented by arrows in 2D or 3D space.";
    }
    return _formula;
}


@end
