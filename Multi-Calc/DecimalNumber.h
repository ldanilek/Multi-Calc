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

//also implements hash and isequal:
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

- (BOOL)isEqualTo:(id <MathExpressionProtocol>)other;

- (NSString *)display;

#pragma mark - Operations

//use these operations
- (DecimalNumber *)decimalNumberByAddingDecimalNumber:(DecimalNumber *)decimalNumber;
- (DecimalNumber *)decimalNumberBySubtractingDecimalNumber:(DecimalNumber *)decimalNumber;
- (DecimalNumber *)decimalNumberByMultiplyingByDecimalNumber:(DecimalNumber *)decimalNumber;
- (DecimalNumber *)decimalNumberByDividingByDecimalNumber:(DecimalNumber *)decimalNumber;

- (DecimalNumber *)absoluteValue;
- (DecimalNumber *)squareRoot;
+ (DecimalNumber *)imaginaryNumber:(double)value;

//only call on real numbers. if imaginary, should instead convert to numbervalue and call there
- (DecimalNumber *)integerRoot:(DecimalNumber *)integerRoot;
- (DecimalNumber *)toPower:(DecimalNumber *)power;
#define E_TAYLOR_POWER 30
- (DecimalNumber *)eToPower;
- (DecimalNumber *)naturalLog;
- (DecimalNumber *)logBase10;
- (DecimalNumber *)toIntegerPower:(NSInteger)integerPower;
- (DecimalNumber *)factorial;//can get bigger factorials than calculating factorial as int and converting. takes longer though
#define ARC_TAN_POWER 50 //for taylor series. no factorial is made of the power, which is nice.
- (DecimalNumber *)arctan;//real arctan. use taylor series or something. don't use natural log of complex numbers
#define COSINE_POWER 25
- (DecimalNumber *)cosine;//actual cosine. receiver can be real or imaginary
#define SINE_POWER 25
- (DecimalNumber *)sine;//uses taylor series. or calls sinh if receiver imaginary

- (DecimalNumber *)percent;
- (DecimalNumber *)decimalReciprocal;
- (DecimalNumber *)convertFromDegreesToRadians;
- (DecimalNumber *)madeReal;//gets rid of imaginary tag
- (DecimalNumber *)madePositive;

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
