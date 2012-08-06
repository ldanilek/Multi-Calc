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
- (Function2Inputs)functionWithVariables:(NSString *)var1 :(NSString *)var2;//just colon okay, like x+y
- (Function)functionWithVariable:(NSString *)variable;//like x+5
- (RootImplicit)rootWithInput:(NSString *)inputVariable andGuess:(NSString *)guessVariable;//like x+y=5 input x, guess at y
- (RootOneVariable)rootWithVariable:(NSString *)variable;//like y=x^2-5
- (Function)slopeWithRespectTo:(NSString *)variable;
- (Function)slopeWithConstant:(NSString *)constantVariable withRespectTo:(NSString *)variable;
- (BOOL)isConstantWithConstant:(NSString *)constantVariable;

- (id <MathExpressionProtocol>)multiplyBy:(id <MathExpressionProtocol>)other;
- (RootOneVariable)solveWhenEqualTo:(id <MathExpressionProtocol>)other;

- (id <MathExpressionProtocol>)derivativeWithRespectTo:(NSString *)variable;
- (id <MathExpressionProtocol>)derivativeWithConstant:(NSString *)constantVariable withRespectTo:(NSString *)variable;

- (id <MathExpressionProtocol>)antiderivativeWithRespectTo:(NSString *)variable;

//for getting variables
- (NSSet *)variables;
- (NSString *)independentVariable;
- (NSString *)dependentVariable;

@end

@interface NSNumber (ExpressionNumber) <MathExpressionProtocol>

@property (nonatomic) BOOL imaginary;
+ (NSNumber *)imaginaryNumberWithDouble:(double)value;
+ (NSNumber *)one;
+ (NSNumber *)zero;
+ (NSNumber *)i;
+ (NSNumber *)negativeOne;

@end