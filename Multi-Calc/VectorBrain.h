//
//  VectorBrain.h
//  Multi-Calc
//
//  Created by Lee Danilek on 2/1/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//
#import <Foundation/Foundation.h>
#import "NumberValue.h"

typedef enum {
    VectorTypeX,
    VectorTypeY,
    VectorTypeZ,
    VectorTypeMagnitude,
    VectorTypeAzimuth,
    VectorTypeElevation,
} VectorInputOutputType;


typedef enum {
    VectorOperationAdd,
    VectorOperationSubtract,
    VectorOperationDot,
    VectorOperationCross,
    VectorOperationAngle,
} OperationOnVector;

@interface VectorBrain : NSObject

- (void)newVector;
- (void)moveVector:(unsigned int)vectorIndex toIndex:(unsigned int)newPlace;
- (void)deleteVector:(unsigned int)vectorIndex;

- (unsigned int)vectorCount;
- (NSString *)outputForType:(VectorInputOutputType)type forVector:(unsigned int)vectorIndex;
- (NSString *)vectorDisplay:(unsigned int)vectorIndex;
- (void)input:(NSString *)input type:(VectorInputOutputType)type forVector:(unsigned int)vectorIndex;
- (NSString *)nameOfVector:(unsigned int)vectorIndex;
- (NSString *)vectorTitle:(unsigned int)vectorIndex;//for title when picking

- (id <NumberWrapper>)performOperation:(OperationOnVector)operation withVector:(unsigned int)vectorIndex andVector:(unsigned int)secondVectorIndex;

@end
