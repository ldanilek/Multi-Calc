//
//  VectorBrain.m
//  Multi-Calc
//
//  Created by Lee Danilek on 2/1/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import "VectorBrain.h"

@implementation VectorBrain
@synthesize inputTitles=_inputTitles;
@synthesize outputTitles=_outputTitles;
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
    directionAnswer.error=NoError;
    magnitude.error=NoError;
    [self onlyOneVector];
}

- (void)compute
{
    vector1 = [[self.inputs objectAtIndex:0] analyzeVectorDelegate:self.delegate];
    vector2 = [[self.inputs objectAtIndex:1] analyzeVectorDelegate:self.delegate];
    point1 = [[self.inputs objectAtIndex:2] analyzePointDelegate:self.delegate];
    point2 = [[self.inputs objectAtIndex:3] analyzePointDelegate:self.delegate];
    magnitude = [[self.inputs objectAtIndex:4] analyzeExpressionDelegate:self.delegate];
    direction = [[self.inputs objectAtIndex:5] analyzeAngleOutputDefault:NO delegate:self.delegate];
    direction.unit=Degree;
    if ([self.delegate valueForSettingTitle:@"Radians"]) {
        direction.unit=Radian;
    }
    BOOL from2Points=nonBlankGoodCoordinate(point1)&&nonBlankGoodCoordinate(point2);
    BOOL fromMagAndDir = nonBlankGoodValue(magnitude)&&nonBlankGoodValue(direction);
    BOOL fromVectors= nonBlankGoodVector(vector1)&&nonBlankGoodVector(vector2);
    BOOL fromVector = nonBlankGoodVector(vector1)&&!fromVectors;
	if (!(fromVector||from2Points||fromMagAndDir||fromVectors)) {
        self.outputs=[NSArray arrayWithObjects:@"Bad", @"Points", @"Vectors", @"Or", @"Dimensions", @"Retry", nil];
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
    } else if (fromVector) {
        answerVector=vector1;
        [self computeFromAnswerVector];
    }
    NSString *vectorString=[NSString displayOfVector:answerVector delegate:self.delegate];
    NSString *crossString=[NSString displayOfVector:cross delegate:self.delegate];
    self.outputs=[NSArray arrayWithObjects:vectorString, [NSString displayOfValue:directionAnswer delegate:self.delegate], [NSString displayOfValue:magnitude delegate:self.delegate], [NSString  displayOfValue:angleBetween delegate:self.delegate], crossString, [NSString displayOfValue:dot delegate:self.delegate], nil];
    _formula=[NSString stringWithFormat:@"<p>Vector:%@</p><p>Cross Product:%@</p>", vectorString, crossString];
}

- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [[NSMutableArray alloc] initWithObjects:@"Vector", @"Vector", @"Point", @"Point", @"|m|", @"∠d", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = [[NSMutableArray alloc] initWithObjects:@"V", @"∠d", @"|m|", @"θ", @"cross", @"dot", nil];
    }
    return _outputTitles;
}

@synthesize onlyOneInput;

- (BOOL)onlyOneInput {
    return NO;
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
