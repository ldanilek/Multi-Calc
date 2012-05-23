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

@interface VectorBrain : ProgramBrain{
	NumberCoordinate *point1;
	NumberCoordinate *point2;
	NumberVector *vector1;
    NumberVector *vector2;
    NumberValue *magnitude;
    NumberAngle *direction;
    NumberVector *answerVector;
    NumberAngle * directionAnswer;
    NumberVector* cross;
    NumberValue *dot;
    NumberAngle *angleBetween;
}
@property (readonly, nonatomic) BOOL onlyOneInput;

@end
