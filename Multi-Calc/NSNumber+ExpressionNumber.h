//
//  NSNumber+ExpressionNumber.h
//  Multi-Calc
//
//  Created by Lee Danilek on 5/10/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>

typedef double(^RootImplicit)(double x, double guess, int precision);
typedef double(^RootOneVariable)(double guess, int precision);

@class NumberValue;
#import "NSString+FuntionAnalyzation.h"
@protocol NumberWrapper;

@protocol MathExpressionProtocol <NumberWrapper>

@property (nonatomic, readonly) NSSet *factors;
- (id <MathExpressionProtocol>)reciprocal;
- (id <MathExpressionProtocol>)copy;
- (BOOL)isConstant;//varible not included
- (id <MathExpressionProtocol>)factorOut:(id)factor;
- (BOOL)isSquare;
- (id <MathExpressionProtocol>)square;
- (id <MathExpressionProtocol>)squareRoot;
- (BOOL)isEqualTo:(id <MathExpressionProtocol>)expression;
- (id <MathExpressionProtocol>)negative;
- (id <MathExpressionProtocol>)simplified;
- (NumberValue *)numberValue;
- (BOOL)isPowerOf10;
- (id <MathExpressionProtocol>)derivative;
@property (readonly, nonatomic) Function2Inputs function;
@property (readonly, nonatomic) Function xFunction;
@property (readonly, nonatomic) RootImplicit root;//input guess
@property (readonly, nonatomic) RootOneVariable xRoot;
- (Function2Inputs)slopeWithXConstant;
@property (readonly, nonatomic) Function2Inputs slope;
- (BOOL)isConstantWithXConstant:(BOOL)xConstant;

- (id <MathExpressionProtocol>)multiplyBy:(id <MathExpressionProtocol>)other;
- (RootOneVariable)solveWhenEqualTo:(id <MathExpressionProtocol>)other;

- (id <MathExpressionProtocol>)derivativeWithRespectTo:(NSString *)variable;
- (id <MathExpressionProtocol>)derivativeWithXConstant:(BOOL)xConstant withRespectTo:(NSString *)variable;
- (id <MathExpressionProtocol>)derivativeWithXConstant;
- (id <MathExpressionProtocol>)derivativeWithXConstant:(BOOL)xConstant;

@end

@interface NSNumber (ExpressionNumber) <MathExpressionProtocol>

@property (nonatomic) BOOL imaginary;
+ (NSNumber *)imaginaryNumberWithDouble:(double)value;
+ (NSNumber *)one;
+ (NSNumber *)zero;
+ (NSNumber *)i;
+ (NSNumber *)negativeOne;

@end