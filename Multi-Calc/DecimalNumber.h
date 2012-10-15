//
//  DecimalNumber.h
//  Multi-Calc
//
//  Created by Lee Danilek on 9/22/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>

@protocol NumberWrapper;
@class DecimalNumber;
@class NumberValue;
@class Equation;

typedef enum {
    equalTo,
    greaterThan,
    lessThan
} NumberRelationship;

typedef enum {
    isEqualTo,
    isGreaterThan,
    isLessThan,
    isGreaterThanOrEqualTo,
    isLessThanOrEqualTo
} Relationship;//to test for

typedef double(^Function)(double);
typedef NumberRelationship(^ImplicitFunction)(double, double, double error);
typedef double(^Function2Inputs)(double x, double y);

typedef double(^RootImplicit)(double x, double guess, int precision);
typedef double(^RootOneVariable)(double guess, int precision);

typedef enum {
    TypeNone,
    TypeMinumum,
    TypeMaximum,
    TypeInflection,
} MaxMinType;

@protocol MathExpressionProtocol <NumberWrapper>

@property (nonatomic, readonly, strong) NSSet *factors;
- (id <MathExpressionProtocol>)reciprocal;
- (id <MathExpressionProtocol>)copy;
- (BOOL)isConstant;//varible not included
- (id <MathExpressionProtocol>)factorOut:(id)factor;
- (BOOL)isSquare;
- (id <MathExpressionProtocol>)square;
- (id <MathExpressionProtocol>)squareRoot;
- (BOOL)isEqualTo:(id <MathExpressionProtocol>)expression;
- (id <MathExpressionProtocol>)makeNegative;
@property (nonatomic, readonly) id <MathExpressionProtocol> simplified;
- (NumberValue *)numberValue;
- (BOOL)isPowerOf10;

- (Function2Inputs)functionWithVariables:(NSString *)var1 :(NSString *)var2;//just colon okay, like x+y
- (Function)functionWithVariable:(NSString *)variable;//like x+5
- (RootImplicit)rootWithInput:(NSString *)inputVariable andGuess:(NSString *)guessVariable;//like x+y=5 input x, guess at y
- (RootOneVariable)rootWithVariable:(NSString *)variable;//like y=x^2-5
- (Function)slopeWithRespectTo:(NSString *)variable;
- (Function2Inputs)slopeWithIndependentVariable:(NSString *)var1 andOtherVariable:(NSString *)var2;

- (BOOL)isConstantWithRespectTo:(NSString *)variables, ... NS_REQUIRES_NIL_TERMINATION;//anything but specified variables

- (id <MathExpressionProtocol>)multiplyBy:(id <MathExpressionProtocol>)other;
- (id <MathExpressionProtocol>)add:(id <MathExpressionProtocol>)other;//for like terms
- (RootOneVariable)solveWhenEqualTo:(id <MathExpressionProtocol>)other;

- (id <MathExpressionProtocol>)derivativeWithRespectTo:(NSString *)variable;
- (id <MathExpressionProtocol>)secondDerivativeWithRespectTo:(NSString *)variable;

- (RootOneVariable)maximaAndMinimaWithIndependentVariable:(NSString *)variable;//returns values of independent variable which make math expression a local minimum or maximum
- (MaxMinType)typeOfPoint:(double)x forVariable:(NSString *)variable;//find out whether it's a max, min, or inflection

- (id <MathExpressionProtocol>)antiderivativeWithRespectTo:(NSString *)variable;
- (Function2Inputs)definiteIntegralWithRespectTo:(NSString *)variable;

//for getting variables
- (NSSet *)variables;
- (NSString *)independentVariable;
- (NSString *)dependentVariable;

//storage
- (id)archiveCopy;
+ (id <MathExpressionProtocol>)objectForArchive:(id)archive;

//for in polynomial
- (BOOL)isMonomial;//YES if 3, x, 2x, x^2, 3x^3, 2ab etc.
- (BOOL)isLikeTermsWith:(id <MathExpressionProtocol>)other;//3 and 5, x and 3x, 3x^3 and 4x^3, etc., anything that can be added together
- (DecimalNumber *)monomialDegreeOfVariable:(NSString *)variable;
- (id <MathExpressionProtocol>)monomialCoefficient;
- (id <MathExpressionProtocol>)monomialSimplify;

- (id <MathExpressionProtocol>)polynomialEstimateAtX:(double)x maxDegree:(unsigned int)degree withVariable:(NSString *)variable;

- (Equation *)equationColored:(id)color;
- (BOOL)isConstantWithRespectToVariables:(NSString *)firstVar :(va_list)variables;

@property (nonatomic, readonly) double value;

- (id <MathExpressionProtocol>)partialDerivativeWithRespectTo:(NSString *)independentVariable;
- (id <MathExpressionProtocol>)derivativeWithRespectTo:(NSString *)variable partial:(BOOL)partial;

@end

@interface DecimalNumber : NSObject <MathExpressionProtocol>

@property (nonatomic) BOOL imaginary;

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

- (BOOL)isEqualTo:(DecimalNumber *)other;

- (DecimalNumber *)absoluteValue;
- (DecimalNumber *)squareRoot;
+ (DecimalNumber *)imaginaryNumber:(double)value;
- (DecimalNumber *)integerRoot:(DecimalNumber *)integerRoot;
- (DecimalNumber *)toPower:(DecimalNumber *)power;
- (DecimalNumber *)naturalLog;
- (DecimalNumber *)logBase10;
- (DecimalNumber *)toIntegerPower:(long long int)integerPower;
- (DecimalNumber *)factorial;
- (DecimalNumber *)percent;
- (DecimalNumber *)convertFromDegreesToRadians;


#pragma mark - Constants

+ (DecimalNumber *)e;
+ (DecimalNumber *)infinity;
+ (DecimalNumber *)pi;
+ (DecimalNumber *)one;
+ (DecimalNumber *)zero;
+ (DecimalNumber *)negativeOne;
+ (DecimalNumber *)oneHalf;
+ (DecimalNumber *)twoPi;
+ (DecimalNumber *)two;
+ (DecimalNumber *)i;

#pragma mark - Copying NSDecimalNumber Methods

+ (DecimalNumber *)decimalNumberWithString:(NSString *)string;
- (NSComparisonResult)compare:(DecimalNumber *)other;

- (DecimalNumber *)decimalNumberByAdding:(DecimalNumber *)decimalNumber;
- (DecimalNumber *)decimalNumberBySubtracting:(DecimalNumber *)decimalNumber;
- (DecimalNumber *)decimalNumberByMultiplyingBy:(DecimalNumber *)decimalNumber;
- (DecimalNumber *)decimalNumberByDividingBy:(DecimalNumber *)decimalNumber;

+ (DecimalNumber *)number:(double)value;
- (BOOL)isNotANumber;
- (BOOL)isInfinite;

- (BOOL)numericallyEqualTo:(DecimalNumber *)decimalNumber;

+ (DecimalNumber *)nsDecimalNumber:(NSDecimalNumber *)decimalNumber;

@end
