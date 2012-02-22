//
//  VectorBrain.h
//  Multi-Calc
//
//  Created by Lee Danilek on 2/1/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//
#import <Foundation/Foundation.h>
#import "MultiCalcProtocol.h"
#import "ProgramBrain.h"

static BOOL nonBlankGoodVector(Vector vect) {
    return nonBlankGoodValue(vect.deltaX)&&nonBlankGoodValue(vect.deltaY);
}

@interface VectorBrain : ProgramBrain{
	ThreeD point1;
	ThreeD point2;
	Vector vector1;
    Vector vector2;
    NumberValue magnitude;
    NumberValue direction;
    Vector answerVector;
    NumberValue directionAnswer;
    Vector cross;
    NumberValue dot;
    NumberValue angleBetween;
}

@property (strong, nonatomic) NSMutableArray *inputs;
@property (strong, nonatomic) NSMutableArray *outputs;
@property (strong, nonatomic, readonly) NSString *formula;
@property (strong, nonatomic, readonly) NSString *name;
- (void)compute;
@property (readonly, nonatomic) BOOL onlyOneInput;
- (void)setOutputsToNil;

@end
