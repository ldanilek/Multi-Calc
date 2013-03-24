//
//  MathExpressionProtocol.h
//  Multi-Calc
//
//  Created by Lee Danilek on 3/19/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>
@protocol NumberWrapper;
@class MCCancel;

@class DecimalNumber;
@class NumberValue;
@class Equation;

@protocol MathExpressionProtocol;
typedef id <MathExpressionProtocol> ExpressionType;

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
typedef double(^Function2Inputs)(double x, double y);
typedef double(^Function3Inputs)(double x, double y, double z);
typedef double(^Root)(double guess, int precision);//gives the root of a function given a guess and a precision

typedef NumberRelationship(^ImplicitFunction)(double, double, double error);
typedef double(^ImplicitValue)(double x, double guess, int precision);//gives the y-value of an implicit equation given x and a y-guess
typedef double(^ImplicitValue2)(double x, double y, double guess, int precision);//gives the y-value of an implicit equation given 2 constants and a y-guess
typedef double(^ImplicitRoot)(double guessX, double guessToZero, int precision);//guess x and y, output root of implicit equation (returns x where y is 0)
typedef double(^ImplicitRoot2)(double guessX, double guessY, double guessToZero, int precision);//guess x and y and z, output root of implicit equation (returns x and y where z is 0)

typedef enum {
    TypeNone,
    TypeMinumum,
    TypeMaximum,
    TypeInflection,
} MaxMinType;

@protocol MathExpressionProtocol <NumberWrapper>

@property (nonatomic, readonly, strong) NSSet *factors;
- (NSSet *)factors:(MCCancel *)cancel;
- (ExpressionType)reciprocal;
- (ExpressionType)copy;
- (BOOL)isConstant;//varible not included
- (ExpressionType)factorOut:(id)factor;
- (BOOL)isSquare;
- (ExpressionType)square;
- (ExpressionType)squareRoot;
- (BOOL)isEqualTo:(ExpressionType)expression;
- (ExpressionType)makeNegative;

@property (nonatomic, readonly) ExpressionType simplified;
- (ExpressionType)simplified:(MCCancel *)cancel;//when *cancel is set to YES, stop simplifying
- (NumberValue *)numberValue;

- (BOOL)isPowerOf10;

- (Function2Inputs)functionWithVariables:(NSString *)var1 :(NSString *)var2;
- (Function3Inputs)functionWithVariables:(NSString *)var1 :(NSString *)var2 :(NSString *)var3;
- (Function)functionWithVariable:(NSString *)variable;//like x+5

- (ImplicitValue2)implicitValueWithInputs:(NSString *)inputVariable :(NSString *)otherInputVariable andGuess:(NSString *)guessVariable;//for 2 constants and one guess to solve for
- (ImplicitValue)implicitValueWithInput:(NSString *)inputVariable andGuess:(NSString *)guessVariable;//like x+y=5 input x, guess at y
- (ImplicitRoot)implicitRootWithGuess:(NSString *)guess toBeZero:(NSString *)toBeZero;//finds where the value of otherGuess is zero. Starts with value of guess and implied value of otherGuess.
- (ImplicitRoot)implicitSlopeWithGuesses:(NSString *)guess :(NSString *)otherGuess;//finds the slope of an implicit equation. does not use partial derivatives
- (ImplicitRoot)implicitExtremaWithGuesses:(NSString *)guess :(NSString *)otherGuess;//extrema of implicit expression
- (ImplicitRoot)implicitInflectionsWithGuesses:(NSString *)guess :(NSString *)otherGuess;//inflection points of implicit equation
- (ImplicitRoot)rootWithVariable:(NSString *)variable constants:(NSString *)const1 :(NSString *)const2;//guesses zero. used in finding slopes
- (ImplicitRoot)solvedForDerivativeOf:(NSString *)independent withRespectTo:(NSString *)dependent;
- (ImplicitValue)rootsOfDerivativeOf:(NSString *)independent withRespectTo:(NSString *)dependent;
- (ImplicitRoot2)implicitRootWithGuesses:(NSString *)guess constant:(NSString *)constantVariable toBeZero:(NSString *)toBeZero;

- (Root)rootWithVariable:(NSString *)variable;//like y=x^2-5. solve for y=0
- (Function)slopeWithRespectTo:(NSString *)variable;
- (Function)concavityWithRespectTo:(NSString *)variable;

- (Function2Inputs)slopeWithIndependentVariable:(NSString *)var1 andOtherVariable:(NSString *)var2;//does partial derivative! other variable is constant

- (BOOL)isConstantWithRespectTo:(NSString *)variables, ... NS_REQUIRES_NIL_TERMINATION;//anything but specified variables are allowed

- (ExpressionType)multiplyBy:(ExpressionType)other;
- (ExpressionType)add:(ExpressionType)other cancel:(MCCancel *)cancel ;//for like terms
- (Root)solveWhenEqualTo:(ExpressionType)other;

- (ExpressionType)derivativeWithRespectTo:(NSString *)variable;
- (ExpressionType)secondDerivativeWithRespectTo:(NSString *)variable;

- (ExpressionType)substituteSubexpression:(ExpressionType)expressionToSubstitute forSubexpression:(ExpressionType)expressionToReplace;

- (Root)maximaAndMinimaWithIndependentVariable:(NSString *)variable;//returns values of independent variable which make math expression a local minimum or maximum
- (MaxMinType)typeOfPoint:(double)x forVariable:(NSString *)variable;//find out whether it's a max, min, or inflection
- (Root)inflectionPointWithVariable:(NSString *)variable;

- (ExpressionType)antiderivativeWithRespectTo:(NSString *)variable;
- (Function2Inputs)definiteIntegralWithRespectTo:(NSString *)variable;
- (Function2Inputs)numericalDefiniteIntegralWithRespectTo:(NSString *)variable;

//for getting variables
- (NSSet *)variables;
- (NSString *)independentVariable;
- (NSString *)dependentVariable;

//storage
- (id)archiveCopy;
+ (ExpressionType)objectForArchive:(id)archive;

//for in polynomial
- (BOOL)isMonomial;//YES if 3, x, 2x, x^2, 3x^3, 2ab etc.
- (BOOL)isLikeTermsWith:(ExpressionType)other;//3 and 5, x and 3x, 3x^3 and 4x^3, etc., anything that can be added together
- (DecimalNumber *)monomialDegreeOfVariable:(NSString *)variable;
- (ExpressionType)monomialCoefficient:(MCCancel *)cancel;
- (ExpressionType)monomialCoefficient;
- (ExpressionType)monomialSimplify:(MCCancel *)cancel;

- (ExpressionType)polynomialEstimateAtX:(double)x maxDegree:(unsigned int)degree withVariable:(NSString *)variable;

- (Equation *)equationColored:(id)color; //returns a FunctionEquation, regardless of independent variable
- (BOOL)isConstantWithRespectToVariables:(NSString *)firstVar :(va_list)variables;

@property (nonatomic, readonly) double value;

- (ExpressionType)partialDerivativeWithRespectTo:(NSString *)independentVariable;
- (ExpressionType)derivativeWithRespectTo:(NSString *)variable partial:(BOOL)partial;

@end
