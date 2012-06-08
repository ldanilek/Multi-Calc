//
//  NSNumber+ExpressionNumber.h
//  Multi-Calc
//
//  Created by Lee Danilek on 5/10/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>

@class NumberValue;

@protocol MathExpressionProtocol <NSObject>

@property (nonatomic, readonly) NSSet *factors;
@property (nonatomic, readonly) NSString *display;
- (id <MathExpressionProtocol>)reciprocal;
- (id <MathExpressionProtocol>)copy;
- (BOOL)isConstant;//varible not included
- (id <MathExpressionProtocol>)factorOut:(id)factor;
- (BOOL)isSquare;
- (id <MathExpressionProtocol>)square;
- (id <MathExpressionProtocol>)squareRoot;
- (BOOL)isEqualTo:(id <MathExpressionProtocol>)expression;
- (id <MathExpressionProtocol>)copy;
- (id <MathExpressionProtocol>)negative;
- (id <MathExpressionProtocol>)simplified;
- (NumberValue *)numberValue;
- (BOOL)isPowerOf10;
- (id <MathExpressionProtocol>)derivative;

@end

@interface NSNumber (ExpressionNumber) <MathExpressionProtocol>

@property (nonatomic) BOOL imaginary;
+ (NSNumber *)imaginaryNumberWithDouble:(double)value;
+ (NSNumber *)one;
+ (NSNumber *)zero;
+ (NSNumber *)i;
+ (NSNumber *)negativeOne;

@end