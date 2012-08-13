//
//  NSDecimalNumber+AdvancedMath.h
//  Multi-Calc
//
//  Created by Lee Danilek on 5/22/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>
@protocol MathExpressionProtocol;

@interface NSDecimalNumber (AdvancedMath)

- (NSDecimalNumber *)absoluteValue;
- (NSDecimalNumber *)squareRoot;
+ (NSDecimalNumber *)imaginaryNumber:(double)value;
+ (NSDecimalNumber *)number:(double)value;
- (NSDecimalNumber *)integerRoot:(NSDecimalNumber *)integerRoot;
- (NSDecimalNumber *)toPower:(NSDecimalNumber *)power;
- (NSDecimalNumber *)naturalLog;
- (NSDecimalNumber *)logBase10;
- (NSDecimalNumber *)toIntegerPower:(long long int)integerPower;
- (NSDecimalNumber *)factorial;
- (NSDecimalNumber *)percent;
- (BOOL)isEqualTo:(id <MathExpressionProtocol>)expression;
+ (NSDecimalNumber *)twoPi;
- (NSDecimalNumber *)sine;
- (NSDecimalNumber *)convertFromDegreesToRadians;
+ (NSDecimalNumber *)e;
+ (NSDecimalNumber *)infinity;
+ (NSDecimalNumber *)pi;

- (BOOL)isInfinity;

@end
