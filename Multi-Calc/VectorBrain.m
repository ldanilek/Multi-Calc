//
//  VectorBrain.m
//  Multi-Calc
//
//  Created by Lee Danilek on 2/1/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import "VectorBrain.h"
#import "Setting.h"
#import "NSString+MathematicAnalyzation.h"

@interface VectorBrain ()

@property (nonatomic, strong) NSArray *vectors;

@end

@implementation VectorBrain

- (NumberVector *)zeroVector {
    NumberVector *zero = [[NumberVector alloc] initWithX:[NumberValue zero] y:[NumberValue zero] z:[NumberValue zero]];
    zero.name=[self nextAvailableName];
    return zero;
}

- (void)newVector {
    self.vectors=[self.vectors arrayByAddingObject:[self zeroVector]];
}

- (void)deleteVector:(unsigned int)vectorIndex {
    NSMutableArray *vectors = [self.vectors mutableCopy];
    
    [vectors removeObjectAtIndex:vectorIndex];
    
    self.vectors=[vectors copy];
}

- (void)moveVector:(unsigned int)vectorIndex toIndex:(unsigned int)newPlace {
    NSMutableArray *vectors = [self.vectors mutableCopy];
    if (vectorIndex>vectors.count-1) {
        vectorIndex=vectors.count-1;
    }
    NumberVector *vector = [self vector:vectorIndex];
    [vectors removeObjectAtIndex:vectorIndex];
    if (newPlace>vectors.count) {
        newPlace=vectors.count;
    }
    [vectors insertObject:vector atIndex:newPlace];
    
    self.vectors=[vectors copy];
}

- (NumberVector *)vector:(unsigned int)vectorIndex {
    return [self.vectors objectAtIndex:vectorIndex];
}

@synthesize vectors=_vectors;

#define VECTORS_KEY @"Key for retrieving vectors from storage"

- (NSArray *)vectors {
    if (!_vectors) {
        NSArray *vectors=[NSArray array];
        NSData *data = [[NSUserDefaults standardUserDefaults] dataForKey:VECTORS_KEY];
        if (data) {
            vectors = [NSKeyedUnarchiver unarchiveObjectWithData:data];
        }
        
        _vectors=vectors;
        
        for (NumberVector *vector in vectors) {
            if (!vector.name.length) {
                vector.name=[self nextAvailableName];
            }
        }
    }
    return _vectors;
}

- (NSString *)nextAvailableName {
    NSArray *uppercaseLetters = @[@"A", @"B", @"C", @"D", @"E", @"F", @"G", @"H", @"I", @"J", @"K", @"L", @"M", @"N", @"O", @"P", @"Q", @"R", @"S", @"T", @"U", @"V", @"W", @"X", @"Y", @"Z"];
    NSMutableArray *toChooseFrom = [NSMutableArray array];
    [toChooseFrom addObjectsFromArray:uppercaseLetters];
    for (int n=1; n<=100; n++) {
        NSString *nString = [NSString stringWithFormat:@"%d", n];
        [toChooseFrom addObject:nString];
    }
    
    for (NumberVector *list in self.vectors) {
        NSString *titleTaken = list.name;
        [toChooseFrom removeObject:titleTaken];
    }
    if (toChooseFrom.count) {
        return [toChooseFrom objectAtIndex:0];
    } else {
        return @"List";
    }
}

- (void)setVectors:(NSArray *)vectors {
    _vectors=vectors;
    NSData *data = [NSKeyedArchiver archivedDataWithRootObject:vectors];
    [[NSUserDefaults standardUserDefaults] setObject:data forKey:VECTORS_KEY];
    BOOL worked = [[NSUserDefaults standardUserDefaults] synchronize];
    assert(worked);
}

+ (SEL)inputForType:(VectorInputOutputType)type {
    SEL input;
    switch (type) {
        case VectorTypeAzimuth:
            input=@selector(setAzimuth:);
            break;
            
        case VectorTypeElevation:
            input=@selector(setElevation:);
            break;
            
        case VectorTypeMagnitude:
            input=@selector(setMagnitude:);
            break;
            
        case VectorTypeX:
            input=@selector(setX:);
            break;
            
        case VectorTypeY:
            input=@selector(setY:);
            break;
            
        case VectorTypeZ:
            input=@selector(setZ:);
            break;
            
        default:
            break;
    }
    return input;
}

+ (SEL)outputForType:(VectorInputOutputType)type {
    SEL output;
    
    switch (type) {
        case VectorTypeAzimuth:
            output=@selector(azimuth);
            break;
            
        case VectorTypeElevation:
            output=@selector(elevation);
            break;
            
        case VectorTypeMagnitude:
            output=@selector(magnitude);
            break;
            
        case VectorTypeX:
            output=@selector(x);
            break;
            
        case VectorTypeY:
            output=@selector(y);
            break;
            
        case VectorTypeZ:
            output=@selector(z);
            break;
            
        default:
            break;
    }
    
    return output;
}

- (unsigned int)vectorCount {
    return self.vectors.count;
}

- (NSString *)outputForType:(VectorInputOutputType)type forVector:(unsigned int)vectorIndex {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Warc-performSelector-leaks"
    id <NumberWrapper> output = [[self vector:vectorIndex] performSelector:[self.class outputForType:type]];
#pragma clang diagnostic pop
    
    return [output display];
}

- (void)input:(NSString *)input type:(VectorInputOutputType)type forVector:(unsigned int)vectorIndex
{
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Warc-performSelector-leaks"
    
    id <NumberWrapper> inputObject;
    
    id <NumberWrapper> output = [[self vector:vectorIndex] performSelector:[self.class outputForType:type]];
    
    if ([output isKindOfClass:[NumberValue class]]) {
        inputObject=[input analyzeExpression];
    } else {
        inputObject=[input analyzeAngle];
    }
    
    [[self vector:vectorIndex] performSelector:[self.class inputForType:type] withObject:inputObject];
    
    self.vectors=self.vectors;
#pragma clang diagnostic pop
}

- (NSString *)vectorDisplay:(unsigned int)vectorIndex {
    NumberVector *vector = [self vector:vectorIndex];
    return [NSString stringWithFormat:@"%@: %@", vector.name, vector.display];
}

- (NSString *)nameOfVector:(unsigned int)vectorIndex {
    NumberVector *vector = [self vector:vectorIndex];
    NSString *name = vector.name;
    return [@"Vector " stringByAppendingString:name];
}

- (NSString *)vectorTitle:(unsigned int)vectorIndex {
    return [self vector:vectorIndex].display;
}

- (id <NumberWrapper>)performOperation:(OperationOnVector)operation withVector:(unsigned int)vectorIndex andVector:(unsigned int)secondVectorIndex {
    NumberVector *first = [self vector:vectorIndex];
    NumberVector *second = [self vector:secondVectorIndex];
    
    NumberVector *resultVector;
    NumberAngle *resultAngle;
    NumberValue *resultValue;
    
    switch (operation) {
        case VectorOperationAdd:
            resultVector = [first sumWithVector:second];
            resultVector.name = [NSString stringWithFormat:@"%@+%@", first.name, second.name];
            break;
            
        case VectorOperationCross:
            resultVector = [first crossProduct:second];
            resultVector.name = [NSString stringWithFormat:@"%@×%@", first.name, second.name];
            break;
            
        case VectorOperationDot:
            resultValue = [first dotProduct:second];
            break;
            
        case VectorOperationSubtract:
            resultVector = [first differenceWithVector:second];
            resultVector.name = [NSString stringWithFormat:@"%@-%@", first.name, second.name];
            break;
            
        case VectorOperationAngle:
            resultAngle=[first angleWithVector:second];
            break;
    }
    id <NumberWrapper>resultant;
    if (resultValue)resultant=resultValue;
    if (resultAngle)resultant=resultAngle;
    if (resultVector) {
        self.vectors = [self.vectors arrayByAddingObject:resultVector];
    }
    return resultant;//if vector, nil
}

/*
- (void)onlyOneVector {
    NumberVector *(^emptyVector)() = ^ {
        return [[NumberVector alloc] initWithX:[NumberValue error:ERROR_BLANKINPUT] y:[NumberValue error:ERROR_BLANKINPUT] z:[NumberValue error:ERROR_BLANKINPUT]];
    };
    dot=[NumberValue error:ERROR_BLANKINPUT];
    angleBetween=[[NumberAngle alloc] init];
    angleBetween.numberValue=[NumberValue error:ERROR_BLANKINPUT];
    cross=emptyVector();
}

- (void)computeFromAnswerVector {
    directionAnswer=[answerVector direction];
    magnitude=[answerVector magnitude];
    directionAnswer.numberValue.error=nil;
    magnitude.error=nil;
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
    BOOL from2Points=[point1 goodAndNotBlank]&&[point2 goodAndNotBlank];
    BOOL fromMagAndDir = [magnitude goodAndNotBlank]&&[(id)direction goodAndNotBlank];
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
*/

@end
