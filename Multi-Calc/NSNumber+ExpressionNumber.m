//
//  NSNumber+ExpressionNumber.m
//  Multi-Calc
//
//  Created by Lee Danilek on 5/10/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "NSNumber+ExpressionNumber.h"
#import <objc/runtime.h>
#import "NSString+MathematicAnalyzation.m"
#import "Expression.h"
#import "NumberValue.h"
#import "Equation.h"

@implementation NSNumber (ExpressionNumber)

- (BOOL)isLikeTermsWith:(id<MathExpressionProtocol>)other {
    return [[Expression expressionType:OperationAdd operand:self additionalOperands:@[other]] niceNumber];
}

- (id <MathExpressionProtocol>)add:(id<MathExpressionProtocol>)other {
    if ([self isLikeTermsWith:other]) {
        return [Expression expressionForValue:[[Expression expressionType:OperationAdd operand:self additionalOperands:@[other]] numberValue]];
    } else {
        return nil;
    }
}

- (id)archiveCopy {
    return [NSNumber numberWithDouble:[self doubleValue]];
}

- (id <MathExpressionProtocol>)secondDerivativeWithRespectTo:(NSString *)variable {
    return [NSDecimalNumber zero];
}

- (NSDecimalNumber *)monomialDegreeOfVariable:(NSString *)variable {
    return [NSDecimalNumber zero];
}

- (id <MathExpressionProtocol>)monomialCoefficient {
    return [self copy];
}

- (RootOneVariable)maximaAndMinimaWithIndependentVariable:(NSString *)variable {//none
    RootOneVariable maxMin = ^double(double guess, int precision) {
        return NIL_VALUE;//nil
    };
    return maxMin;
}

- (MaxMinType)typeOfPoint:(double)x forVariable:(NSString *)variable {
    return TypeNone;
}

+ (id <MathExpressionProtocol>)objectForArchive:(id)archive {
    return archive;//archive is number
}

- (NSSet *)variables {//strings
    return nil;
}

- (NSString *)independentVariable {
    return @"x";//just to avoid crashes
}

- (NSString *)dependentVariable {
    return @"y";
}


- (id <MathExpressionProtocol>)derivativeWithConstant:(NSString *)constantVariable withRespectTo:(NSString *)variable {
    return [self derivative];
}

- (id <MathExpressionProtocol>)derivativeWithRespectTo:(NSString *)variable {
    return [self derivative];
}

- (Function)slopeWithConstant:(NSString *)constantVariable withRespectTo:(NSString *)variable {
    return [self slope];
}

- (Function)slopeWithRespectTo:(NSString *)variable {
    return [self slope];
}

- (Function2Inputs)function {
    double myValue=[self doubleValue];
    return ^(double x, double y) {
        return myValue;
    };
}

- (Function)slope {
    double mySlope=0;
    return ^(double x) {
        return mySlope;
    };
}

- (RootImplicit)rootWithInput:(NSString *)inputVariable andGuess:(NSString *)guessVariable {
    double myDoubleValue = [self doubleValue];
    BOOL isARoot = !myDoubleValue;
    RootImplicit root;
    if (isARoot) {
        root = ^(double x, double guess, int precision) {
            return guess;
        };
    } else {
        root = ^(double x, double guess, int precision) {
            return NIL_VALUE;
        };
    }
    return root;
}

- (RootOneVariable)rootWithVariable:(NSString *)variable {
    double myDoubleValue = [self doubleValue];
    BOOL isARoot = !myDoubleValue;
    RootOneVariable root;
    if (isARoot) {
        root = ^(double guess, int precision) {
            return guess;
        };
    } else {
        root = ^(double guess, int precision) {
            return NIL_VALUE;
        };
    }
    return root;
}

- (Function)functionWithVariable:(NSString *)variable {
    double myValue = [self doubleValue];
    return ^(double x) {
        return myValue;
    };
}

- (Function2Inputs)functionWithVariables:(NSString *)var1 :(NSString *)var2 {
    double myValue = [self doubleValue];
    return ^(double x, double y) {
        return myValue;
    };
}

- (RootOneVariable)xRoot {
    double myDoubleValue = [self doubleValue];
    BOOL isARoot = !myDoubleValue;
    RootOneVariable root = ^(double guess, int precision) {
        double answer = NIL_VALUE;
        if (isARoot) {
            answer = guess;
        }
        return answer;
    };
    return root;
}

- (BOOL)isPowerOf10 {
    return NO;
}

+ (NSNumber *)one {
    return [NSNumber numberWithDouble:1];
}

+ (NSNumber *)zero {
    return [NSNumber numberWithDouble:0];
}

+ (NSNumber *)i {
    return [NSNumber imaginaryNumberWithDouble:1];
}

+ (NSNumber *)negativeOne {
    return [NSNumber numberWithDouble:-1];
}

- (id <MathExpressionProtocol>)simplified {
    return [self copy];
}

- (id <MathExpressionProtocol>)negative {
    NSNumber *negative = [NSNumber numberWithDouble:-1*[self doubleValue]];
    negative.imaginary=self.imaginary;
    return negative;
}

- (id <MathExpressionProtocol>)squareRoot {
    double value = [self doubleValue];
    NSNumber *number = [NSNumber numberWithDouble:sqrt(value)];
    if (self.imaginary) {
        double realValue = value*sqrt(2)/2;
        double imaginaryValue = realValue;
        NSNumber *realNumber = [NSNumber numberWithDouble:realValue];
        NSNumber *imaginaryNumber = [NSNumber numberWithDouble:imaginaryValue];
        Expression *expression = [[Expression alloc] init];
        expression.operation=OperationAdd;
        expression.operand = realNumber;
        expression.additionalOperands=@[imaginaryNumber];
        return expression;
    }
    return number;
}

- (id <MathExpressionProtocol>)multiplyBy:(id<MathExpressionProtocol>)other {
    return [Expression expressionForValue:[[self numberValue] multiplyBy:[other numberValue]]];
}

- (BOOL)niceNumber {
    return [self doubleValue]==[self intValue];
}

- (id <MathExpressionProtocol>)square {
    NSNumber *squared = [NSNumber numberWithDouble:[self doubleValue]*[self doubleValue]];
    return squared;
}

- (BOOL)isSquare {
    double value = [self doubleValue];
    return floor(sqrt(value))==sqrt(value)&&!self.imaginary;
}

- (NSDecimalNumber *)derivative {
    return [NSDecimalNumber zero];
}

- (BOOL)isConstant {
    return YES;
}

- (BOOL)isConstantWithConstant:(NSString *)constantVariable {
    return YES;
}

- (NSNumber *)factorOut:(NSNumber *)factor {
    double value = [self doubleValue]/[factor doubleValue];
    if (factor.imaginary) {
        value*=-1;
    }
    NSNumber *factoredOut = [NSNumber numberWithDouble:value];
    factoredOut.imaginary=self.imaginary;
    return factoredOut;
}

- (NSNumber *)copy {
    NSNumber *copy = [NSNumber numberWithDouble:[self doubleValue]];
    copy.imaginary=self.imaginary;
    return copy;
}

- (id <MathExpressionProtocol>)reciprocal {
    NSNumber *reciprocal = [NSNumber numberWithDouble:1/[self doubleValue]];
    reciprocal.imaginary=self.imaginary;
    return reciprocal;
}

- (double)value {
    return [self doubleValue];
}

- (BOOL)isConstantWithRespectTo:(NSString *)variables, ... NS_REQUIRES_NIL_TERMINATION {
    return YES;
}

- (BOOL)isConstantWithRespectToVariables:(NSString *)firstVar :(va_list)variables {
    return YES;
}

- (Equation *)equationColored:(id)color {
    Equation *equation = [[Equation alloc] initWithExpression:self];
    equation.color=color;
    return equation;
}

- (id <MathExpressionProtocol>)polynomialEstimateAtX:(double)x maxDegree:(unsigned int)degree withVariable:(NSString *)variable {
    return [self copy];
}

- (NumberValue *)numberValue {
    NumberValue *numberValue;
    NSLog(@"NSNUMBER WHERE SHOULD BE ONLY NSDECIMALNUMBER");
    numberValue = [NumberValue value:[self doubleValue]];
    if (self.imaginary) {
        numberValue.imaginaryPart=[self doubleValue];
        numberValue.value=0;
    }
    return numberValue;
}

- (RootOneVariable)solveWhenEqualTo:(id<MathExpressionProtocol>)other {
    if ([self isEqualTo:other]) {
        double myNumber = [self doubleValue];
        return ^double(double x, int precision) {
            return myNumber;
        };
    } else {
        return ^double(double x, int precision) {
            return NIL_VALUE;
        };
    }
}

+ (NSNumber *)imaginaryNumberWithDouble:(double)value {
    NSNumber *real = [self numberWithDouble:value];
    real.imaginary=YES;
    return real;
}

+ (NSSet *)factorsOfDouble:(double)number {//not including 1
    NSMutableSet *factorSet = [NSMutableSet set];
    if (number==1) {
        return [NSSet set];
    }
    if (floor(number)==number) {
        int positiveNumber = number;
        if (positiveNumber<0) {
            positiveNumber*=-1;
        }
        for (int possibleFactor=2; possibleFactor<=positiveNumber; possibleFactor++) {
            int remainder = (int)positiveNumber%possibleFactor;
            if (!remainder) {//is factor because no remainder
                int factor = possibleFactor;
                NSNumber *expressionNumber = [NSNumber numberWithDouble:factor];
                [factorSet addObject:expressionNumber];
            }
        }
    }
    if (number<0) {
        number*=-1;
        [factorSet addObject:[NSNumber numberWithDouble:-1]];//factor out negative
    }
    [factorSet addObject:[NSNumber numberWithDouble:number]];//in case not int
    
    return [factorSet copy];
}

- (BOOL)isEqualTo:(id<MathExpressionProtocol>)expression {
    if ([expression isKindOfClass:[self class]]) {
        NSNumber *number= (NSNumber *)expression;
        return ([number doubleValue]==[self doubleValue]&&number.imaginary==self.imaginary);
    }
    return NO;
}

- (id <MathExpressionProtocol>)monomialSimplify {
    return self;
}

- (id <MathExpressionProtocol>)antiderivativeWithRespectTo:(NSString *)variable {//∫(c)dx = cx
    Expression *x = [Expression variable:variable];
    Expression *multiplyByX = [Expression expressionType:OperationMultiply operand:self additionalOperands:@[x]];
    return multiplyByX;
}

- (NSSet *)factors {
    NSSet *factors = [self.class factorsOfDouble:[self doubleValue]];
    if (self.imaginary) factors=[factors setByAddingObject:[self.class i]];// to factor out i
    return factors;
}

- (BOOL)isMonomial {
    return YES;
}

- (NSString *)display {
    NumberValue *value = [self numberValue];
    return [value display];
}

#define DEFINITE_INTEGRAL 10000

- (Function2Inputs)definiteIntegralWithRespectTo:(NSString *)variable {
    Function2Inputs definiteIntegral;
    id <MathExpressionProtocol> antiderivative = [self antiderivativeWithRespectTo:variable];
    if (antiderivative) {
        Function antidiff = [antiderivative functionWithVariable:variable];
        definiteIntegral = ^double (double start, double end) {
            return antidiff(end)-antidiff(start);
        };
    } else {
        Function myFunction = [self functionWithVariable:variable];
        definiteIntegral = ^double (double start, double end) {
            double increment = (end-start)/DEFINITE_INTEGRAL;
            double sum = 0;
            if (increment>0) {
                for (double n = start; n<end; n+=increment) {
                    double valueAtN = myFunction(n);
                    double area = valueAtN*increment;
                    sum+=area;
                }
            } else {
                for (double n = start; n>end; n+=increment) {
                    double valueAtN = myFunction(n);
                    double area = valueAtN*increment;
                    sum+=area;
                }
            }
            return sum;
        };
    }
    return definiteIntegral;
}

static char const *imaginaryNumberKey = "NSNumber is imaginary key";

- (BOOL)imaginary {
    id value = objc_getAssociatedObject(self, imaginaryNumberKey);
    return (BOOL)[value length];
}

- (void)setImaginary:(BOOL)imaginary {
    NSString *value;
    if (imaginary) {
        value = @"a";
    }
    objc_setAssociatedObject(self, imaginaryNumberKey, value, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

@end
