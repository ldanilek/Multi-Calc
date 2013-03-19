//
//  DecimalNumber+Expression.h
//  Multi-Calc
//
//  Created by Lee Danilek on 10/24/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "DecimalNumber.h"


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
- (Function)concavityWithRespectTo:(NSString *)variable;
- (Function2Inputs)slopeWithIndependentVariable:(NSString *)var1 andOtherVariable:(NSString *)var2;

- (BOOL)isConstantWithRespectTo:(NSString *)variables, ... NS_REQUIRES_NIL_TERMINATION;//anything but specified variables

- (id <MathExpressionProtocol>)multiplyBy:(id <MathExpressionProtocol>)other;
- (id <MathExpressionProtocol>)add:(id <MathExpressionProtocol>)other;//for like terms
- (RootOneVariable)solveWhenEqualTo:(id <MathExpressionProtocol>)other;

- (id <MathExpressionProtocol>)derivativeWithRespectTo:(NSString *)variable;
- (id <MathExpressionProtocol>)secondDerivativeWithRespectTo:(NSString *)variable;

- (id <MathExpressionProtocol>)substituteSubexpression:(id <MathExpressionProtocol>)expressionToSubstitute forSubexpression:(id <MathExpressionProtocol>)expressionToReplace;

- (RootOneVariable)maximaAndMinimaWithIndependentVariable:(NSString *)variable;//returns values of independent variable which make math expression a local minimum or maximum
- (MaxMinType)typeOfPoint:(double)x forVariable:(NSString *)variable;//find out whether it's a max, min, or inflection
- (RootOneVariable)inflectionPointWithVariable:(NSString *)variable;

- (id <MathExpressionProtocol>)antiderivativeWithRespectTo:(NSString *)variable;
- (Function2Inputs)definiteIntegralWithRespectTo:(NSString *)variable;
- (Function2Inputs)numericalDefiniteIntegralWithRespectTo:(NSString *)variable;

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

- (Equation *)equationColored:(id)color; //returns a FunctionEquation, regardless of independent variable
- (BOOL)isConstantWithRespectToVariables:(NSString *)firstVar :(va_list)variables;

@property (nonatomic, readonly) double value;

- (id <MathExpressionProtocol>)partialDerivativeWithRespectTo:(NSString *)independentVariable;
- (id <MathExpressionProtocol>)derivativeWithRespectTo:(NSString *)variable partial:(BOOL)partial;

@end

@interface DecimalNumber (Expression) <MathExpressionProtocol>

@end
