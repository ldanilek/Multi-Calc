//
//  DecimalNumber.h
//  Multi-Calc
//
//  Created by Lee Danilek on 9/22/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//


#import <Foundation/Foundation.h>

//immutable (for use in static variables)
@protocol MathExpressionProtocol;

static double absolute(double value) {
    if (value<0) {
        return 0-value;
    }
    return value;
}

@interface DecimalNumber : NSObject <NSCoding, NSCopying>

- (BOOL)isLessThan:(DecimalNumber *)other;
- (BOOL)isGreaterThan:(DecimalNumber *)other;

@property (nonatomic, getter = isImaginary) BOOL imaginary;
@property (nonatomic) NSInteger significantFigures;//stored. transfered through calculations but not interfering with calculations. just display. NSIntegerMax means exact number, like counting number
@property (nonatomic) NSInteger significantDecimalPlaces;//not stored
- (BOOL)isInteger;
- (BOOL)isZero;

- (DecimalNumber *)decimalCopy;

- (id)initWithDouble:(double)doubleValue;
- (double)doubleValue;

- (id)initWithInt:(long long)intValue;
- (long long)intValue;

- (id)initWithString:(NSString *)string;
- (NSString *)stringValue;

- (DecimalNumber *)decimalNumberByAddingDecimalNumber:(DecimalNumber *)decimalNumber;
- (DecimalNumber *)decimalNumberBySubtractingDecimalNumber:(DecimalNumber *)decimalNumber;
- (DecimalNumber *)decimalNumberByMultiplyingByDecimalNumber:(DecimalNumber *)decimalNumber;
- (DecimalNumber *)decimalNumberByDividingByDecimalNumber:(DecimalNumber *)decimalNumber;

- (BOOL)isEqualTo:(id <MathExpressionProtocol>)other;

- (DecimalNumber *)absoluteValue;
- (DecimalNumber *)squareRoot;
+ (DecimalNumber *)imaginaryNumber:(double)value;
- (DecimalNumber *)integerRoot:(DecimalNumber *)integerRoot;
- (DecimalNumber *)toPower:(DecimalNumber *)power;
- (DecimalNumber *)eToPower;
- (DecimalNumber *)naturalLog;
- (DecimalNumber *)logBase10;
- (DecimalNumber *)toIntegerPower:(long long int)integerPower;
- (DecimalNumber *)factorial;
- (DecimalNumber *)percent;
- (DecimalNumber *)convertFromDegreesToRadians;


#pragma mark - Constants

+ (DecimalNumber *)e;
+ (DecimalNumber *)infinity;
+ (DecimalNumber *)numberNotANumber;
+ (DecimalNumber *)pi;
+ (DecimalNumber *)one;
+ (DecimalNumber *)zero;
+ (DecimalNumber *)imaginaryZero;
+ (DecimalNumber *)negativeOne;
+ (DecimalNumber *)oneHalf;
+ (DecimalNumber *)twoPi;
+ (DecimalNumber *)two;
+ (DecimalNumber *)i;
+ (DecimalNumber *)negativeI;//-i

#pragma mark - Copying NSDecimalNumber Methods

+ (DecimalNumber *)decimalNumberWithString:(NSString *)string;
- (NSComparisonResult)compare:(DecimalNumber *)other;

- (DecimalNumber *)decimalNumberByAdding:(DecimalNumber *)decimalNumber;
- (DecimalNumber *)decimalNumberBySubtracting:(DecimalNumber *)decimalNumber;
- (DecimalNumber *)decimalNumberByMultiplyingBy:(DecimalNumber *)decimalNumber;
- (DecimalNumber *)decimalNumberByDividingBy:(DecimalNumber *)decimalNumber;

+ (DecimalNumber *)number:(double)value;
+ (DecimalNumber *)integer:(long long)value;
- (BOOL)isNotANumber;
@property (nonatomic) BOOL negative;
@property (nonatomic, getter = isInfinite) BOOL infinite;

- (BOOL)numericallyEqualTo:(DecimalNumber *)decimalNumber;//is very close to

+ (DecimalNumber *)nsDecimalNumber:(NSDecimalNumber *)decimalNumber;

- (id)archiveCopy;
+ (id)objectForArchive:(id)archive;

@end
