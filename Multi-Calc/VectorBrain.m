//
//  VectorBrain.m
//  Multi-Calc
//
//  Created by Lee Danilek on 2/1/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import "VectorBrain.h"
#import "Setting.h"

@implementation VectorBrain
@synthesize inputTitles=_inputTitles;
@synthesize outputTitles=_outputTitles;
@synthesize formula=_formula;
@synthesize name=_name;

- (void)onlyOneVector {
    NumberVector *(^emptyVector)() = ^ {
        return [[NumberVector alloc] initWithX:[NumberValue error:BlankInput] y:[NumberValue error:BlankInput] z:[NumberValue error:BlankInput]];
    };
    dot=[NumberValue error:BlankInput];
    angleBetween=[[NumberAngle alloc] init];
    angleBetween.numberValue=[NumberValue error:BlankInput];
    cross=emptyVector();
}

- (void)computeFromAnswerVector {
    directionAnswer=[answerVector direction];
    magnitude=[answerVector magnitude];
    directionAnswer.numberValue.error=NoError;
    magnitude.error=NoError;
    [self onlyOneVector];
}

- (void)compute
{
    vector1 = [[self.inputs objectAtIndex:0] analyzeVector];
    vector2 = [[self.inputs objectAtIndex:1] analyzeVector];
    point1 = [[self.inputs objectAtIndex:2] analyzePoint];
    point2 = [[self.inputs objectAtIndex:3] analyzePoint];
    magnitude = [[self.inputs objectAtIndex:4] analyzeExpression];
    direction = [[self.inputs objectAtIndex:5] analyzeAngle];
    direction.radians=[Setting valueForSettingTitle:@"Radians"];
    BOOL from2Points=[point1 goodAndNotBlank]&&[point2 goodAndNotBlank];
    BOOL fromMagAndDir = [magnitude goodAndNotBlank]&&[direction goodAndNotBlank];
    BOOL fromVectors= [vector1 goodAndNotBlank]&&[vector2 goodAndNotBlank];
    BOOL fromVector = [vector1 goodAndNotBlank]&&!fromVectors;
	if (!(fromVector||from2Points||fromMagAndDir||fromVectors)) {
        self.outputs=[NSArray arrayWithObjects:@"Bad", @"Points", @"Vectors", @"Or", @"Dimensions", @"Retry", nil];
        return;
    }
    //add programming stuff
    if (from2Points) {//given both points
        //find vector from points
        answerVector=[point1 vectorToPoint:point2];
        [self computeFromAnswerVector];
    } else if (fromMagAndDir) {
        //sin(direction)=y/magnitude
        NumberValue *deltaY= [magnitude multiplyBy:[direction sine]];
        //cos(direction)=y/magnitude
        NumberValue *deltaX= [magnitude multiplyBy:[direction cosine]];
        NumberValue *deltaZ=[NumberValue value:0];
        answerVector=[[NumberVector alloc] initWithX:deltaX y:deltaY z:deltaZ];
        [self computeFromAnswerVector];
    } else if (fromVectors) {
        answerVector=[vector1 sumWithVector:vector2];
        [self computeFromAnswerVector];
        cross=[vector1 crossProduct:vector2];
        dot = [vector1 dotProduct:vector2];
        angleBetween = [vector1 angleWithVector:vector2];
    } else if (fromVector) {
        answerVector=vector1;
        [self computeFromAnswerVector];
    }
    NSString *vectorString=[answerVector display];
    NSString *crossString=[cross display];
    self.outputs=[NSArray arrayWithObjects:vectorString, [directionAnswer display], [magnitude display], [angleBetween display], crossString, [dot display], nil];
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
