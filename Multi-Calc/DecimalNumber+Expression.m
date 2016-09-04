//
//  DecimalNumber+Expression.m
//  Multi-Calc
//
//  Created by Lee Danilek on 10/24/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "DecimalNumber+Expression.h"
#import "NumberValue.h"
#import "Expression.h"
#import "Equation.h"
#import "NSSet+Expression.h"
#import "MCCancel.h"

@implementation DecimalNumber (Expression)

- (NSUInteger)numberHash {
    return [self hash];
}

- (DecimalNumber *)square {
    return [self decimalNumberByMultiplyingByDecimalNumber:self];
}

- (BOOL)isPowerOf10 {
    DecimalNumber *log = [self logBase10];
    return [log isInteger];
}

- (NumberValue *)numberValue {
    NumberValue *numberValue;
    if (self.imaginary) {
        numberValue=[NumberValue value:0];
        numberValue.imaginary=[self decimalCopy];
    } else {
        numberValue = [NumberValue number:[self decimalCopy]];
    }
    return numberValue;
}

#pragma mark - Expression

- (BOOL)isLikeTermsWith:(id<MathExpressionProtocol>)other {
    return [[Expression expressionType:OperationAdd operand:self additionalOperands:@[other]] niceNumber];
}

- (ExpressionType)add:(id<MathExpressionProtocol>)other cancel:(MCCancel *)cancel {
    if ([self isLikeTermsWith:other]) {
        return [Expression expressionForValue:[[Expression expressionType:OperationAdd operand:self additionalOperands:@[other]] numberValue]];
    } else {
        return nil;
    }
}

- (ExpressionType)secondDerivativeWithRespectTo:(NSString *)variable {
    return [DecimalNumber zero];
}

- (DecimalNumber *)monomialDegreeOfVariable:(NSString *)variable {
    return [DecimalNumber zero];
}

- (ExpressionType)monomialCoefficient {
    return [self monomialCoefficient:nil];
}

- (ExpressionType)monomialCoefficient:(MCCancel *)cancel {
    return [self copy];
}

- (Root)maximaAndMinimaWithIndependentVariable:(NSString *)variable {//none
    Root maxMin = ^double(double guess, Precision precision) {
        return nan("constant has no max or min");//error
    };
    return maxMin;
}

- (MaxMinType)typeOfPoint:(double)x forVariable:(NSString *)variable {
    return TypeNone;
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

- (ExpressionType)partialDerivativeWithRespectTo:(NSString *)independentVariable {
    return [self derivative];
}

- (ExpressionType)derivativeWithRespectTo:(NSString *)variable partial:(BOOL)partial {
    return [self derivative];
}

- (ExpressionType)derivativeWithRespectTo:(NSString *)variable {
    return [self derivative];
}

- (Function)slopeWithRespectTo:(NSString *)variable {
    return [self slope];
}

- (Function)concavityWithRespectTo:(NSString *)variable {
    return [[self secondDerivativeWithRespectTo:variable] functionWithVariable:variable];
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

//derivative is always 0
- (ImplicitValue)rootsOfDerivativeOf:(NSString *)independent withRespectTo:(NSString *)dependent {
    return ^double(double guessX, double guessY, Precision precision) {
        return guessX;
    };
}

//no inflection points
- (ImplicitValue)implicitInflectionsWithGuesses:(NSString *)guess :(NSString *)otherGuess {
    return ^double(double guessX, double guessY, Precision precision) {
        return nan("constant has no inflections");
    };
}

//no extrema
- (ImplicitValue)implicitExtremaWithGuesses:(NSString *)guess :(NSString *)otherGuess {
    return ^double(double guessX, double guessY, Precision precision) {
        return nan("constant has no extremes");
    };
}

//slope of constant is zero
- (ImplicitValue)implicitSlopeWithGuesses:(NSString *)guess :(NSString *)otherGuess {
    return ^double(double guessX, double guessY, Precision precision) {
        return 0.0;
    };
}

//system is like value
- (ImplicitSystem)systemWithVariable:(NSString *)variable input:(NSString *)input {
    double myDoubleValue = [self doubleValue];
    BOOL isARoot = !myDoubleValue;
    ImplicitSystem root;
    if (isARoot) {
        root = ^double(ImplicitValue xval, double guessX, double guess, Precision precision) {
            return guess;
        };
    } else {
        root = ^double(ImplicitValue xval, double guessX, double guessY, Precision precision) {
            return nan("nonzero constant has no roots");
        };
    }
    return root;
}

//system is like value
- (ImplicitSystem2)systemWithVariable:(NSString *)variable inputs:(NSString *)input1 :(NSString *)input2{
    double myDoubleValue = [self doubleValue];
    BOOL isARoot = !myDoubleValue;
    ImplicitSystem2 root;
    if (isARoot) {
        root = ^double(ImplicitValue xval, double guessX, ImplicitValue yval, double guessY, double guess, Precision precision) {
            return guess;
        };
    } else {
        root = ^double(ImplicitValue xval, double guessX, ImplicitValue yval, double guessY, double guess, Precision precision) {
            return nan("nonzero constant has no roots");
        };
    }
    return root;
}

- (ImplicitValue)implicitRootWithGuess:(NSString *)guess toBeZero:(NSString *)toBeZero {
    double myDoubleValue = [self doubleValue];
    BOOL isARoot = !myDoubleValue;
    ImplicitValue root;
    if (isARoot) {
        root = ^double(double guessX, double guessY, Precision precision) {
            return guessX;
        };
    } else {
        root = ^double(double guessX, double guessY, Precision precision) {
            return nan("nonzero constant has no roots");
        };
    }
    return root;
}

- (ImplicitValue)solvedForDerivativeOf:(NSString *)independent withRespectTo:(NSString *)dependent {
    //slope is zero
    return ^(double x, double y, Precision precision) {
        return 0.0;
    };
}

- (ImplicitValue)implicitValueWithInputs:(NSString *)inputVariable :(NSString *)otherInputVariable andGuess:(NSString *)guessVariable {
    double myDoubleValue = [self doubleValue];
    BOOL isARoot = !myDoubleValue;
    ImplicitValue root;
    if (isARoot) {
        root = ^(double x, double guess, Precision precision) {
            return guess;
        };
    } else {
        root = ^(double x, double guess, Precision precision) {
            return nan("nonzero constant has no roots");
        };
    }
    return root;
}

- (ImplicitValue)implicitValueWithInput:(NSString *)inputVariable andGuess:(NSString *)guessVariable {
    double myDoubleValue = [self doubleValue];
    BOOL isARoot = !myDoubleValue;
    ImplicitValue root;
    if (isARoot) {
        root = ^(double x, double guess, Precision precision) {
            return guess;
        };
    } else {
        root = ^(double x, double guess, Precision precision) {
            return nan("nonzero constant has no roots");
        };
    }
    return root;
}

- (Root)rootWithVariable:(NSString *)variable {
    double myDoubleValue = [self doubleValue];
    BOOL isARoot = !myDoubleValue;
    Root root;
    if (isARoot) {
        root = ^(double guess, Precision precision) {
            return guess;
        };
    } else {
        root = ^(double guess, Precision precision) {
            return nan("nonzero constant has no root");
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

- (Function3Inputs)functionWithVariables:(NSString *)var1 :(NSString *)var2 :(NSString *)var3 {
    double myValue = [self doubleValue];
    return ^(double x, double y, double z) {
        return myValue;
    };
}

- (BOOL)containsSubexpression:(ExpressionType)subexpression {
    return [self isEqualTo:subexpression];
}

- (ImplicitValue)rootWithVariable:(NSString *)variable constants:(NSString *)const1 :(NSString *)const2 {
    double myDoubleValue = [self doubleValue];
    BOOL isARoot = !myDoubleValue;
    ImplicitValue root;
    if (isARoot) {
        root = ^(double x, double guess, Precision precision) {
            return guess;
        };
    } else {
        root = ^(double x, double guess, Precision precision) {
            return nan("nonzero constant has no roots");
        };
    }
    return root;
}

- (ExpressionType)simplified {
    return [self simplified:nil];
}

- (ExpressionType)simplified:(MCCancel *)cancel {
    return [self copy];
}

- (ExpressionType)makeNegative {
    DecimalNumber *negative = [self decimalCopy];
    negative.negative=!negative.negative;
    return negative;
}

- (ExpressionType)multiplyBy:(id<MathExpressionProtocol>)other {
    return [Expression expressionForValue:[[self numberValue] multiplyBy:[other numberValue]]];
}

- (BOOL)niceNumber {
    return [self doubleValue]==[self intValue];
}

- (BOOL)isSquare {
    double value = [self doubleValue];
    return floor(sqrt(value))==sqrt(value)&&!self.imaginary;
}

- (DecimalNumber *)derivative {
    return [DecimalNumber zero];
}

- (BOOL)isConstant {
    return YES;
}

- (DecimalNumber *)factorOut:(DecimalNumber *)factor {//factor constant out of number
    DecimalNumber *factoredOut = [self decimalNumberByDividingBy:factor];//divide
    if (self.imaginary&&factor.imaginary) {
        factoredOut=[factoredOut decimalNumberByMultiplyingBy:(DecimalNumber *)[DecimalNumber negativeOne]];
    }
    return factoredOut;
}

- (NSSet *)factors {
    return [self factors:nil];
}

- (NSSet *)factors:(MCCancel *)cancel {
    
    //store factors of all factored numbers
    static NSMutableDictionary *stored;
    if (!stored) {
        stored=[[NSMutableDictionary alloc] init];
    }
    for (DecimalNumber *key in stored) {
        if ([self isEqualTo:key]) {
            id value = [stored objectForKey:key];
            if (value) return value;
        }
    }
    
    NSMutableSet *factors = [NSMutableSet set];
    
    @autoreleasepool {
        DecimalNumber *positiveSelf = (DecimalNumber *)[self copy];
        if ([self doubleValue]<0) {
            [factors addObject:[DecimalNumber number:-1]];
            positiveSelf=[[DecimalNumber zero] decimalNumberBySubtracting:positiveSelf];
        }
        positiveSelf.imaginary=NO;
        unsigned long long possibleFactor = 2;
        DecimalNumber *mySqrt = [positiveSelf squareRoot];
        double maxFactor = [mySqrt doubleValue];
        while (possibleFactor<maxFactor) {
            if (cancel.cancelled) return factors;
            @autoreleasepool {
                DecimalNumber *factorNumber = [[DecimalNumber alloc] initWithInt:possibleFactor];
                DecimalNumber *dividedBy = [positiveSelf decimalNumberByDividingBy:factorNumber];
                if ([dividedBy intValue]==[dividedBy doubleValue]) {
                    [factors addObject:factorNumber];
                    [factors addObject:dividedBy];
                }
            }
            
            possibleFactor++;
        }
        if ([mySqrt isInteger]) {
            [factors addObject:mySqrt];
        }
        
        if (self.imaginary) [factors addObject:[self.class i]];// to factor out i
        
        if (![factors containsExpression:self]) {
            [factors addObject:[self copy]];
        }
    }
    
    [stored setObject:factors forKey:self];
    
    return [factors copy];
}

- (ExpressionType)reciprocal {
    return [Expression expressionType:OperationReciprocal operand:self additionalOperands:nil];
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

- (Root)inflectionPointWithVariable:(NSString *)variable {
    return ^double(double x, Precision precision) {
        return nan("constant never inflects");//never inflecting
    };
}

- (Equation *)equationColored:(id)color {
    Equation *line = [[FunctionEquation alloc] initWithExpression:self];
    line.color=color;
    return line;
}

- (ExpressionType)polynomialEstimateAtX:(double)x maxDegree:(unsigned int)degree withVariable:(NSString *)variable {
    return [self copy];
}

- (Root)solveWhenEqualTo:(id<MathExpressionProtocol>)other {
    if ([self isEqualTo:other]) {
        double myNumber = [self doubleValue];
        return ^double(double x, Precision precision) {
            return myNumber;
        };
    } else {
        return ^double(double x, Precision precision) {
            return nan("constant cannot be made equal to anything");
        };
    }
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

- (ExpressionType)monomialSimplify:(MCCancel *)cancel {
    return self;
}

- (ExpressionType)antiderivativeWithRespectTo:(NSString *)variable {//∫(c)dx = cx
    Expression *x = [Expression variable:variable];
    Expression *multiplyByX = [Expression expressionType:OperationMultiply operand:self additionalOperands:@[x]];
    return multiplyByX;
}

- (BOOL)isMonomial {
    return YES;
}

#define DEFINITE_INTEGRAL 10000

- (Function2Inputs)numericalDefiniteIntegralWithRespectTo:(NSString *)variable {
    Function myFunction = [self functionWithVariable:variable];
    return ^double (double start, double end) {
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

- (Function2Inputs)definiteIntegralWithRespectTo:(NSString *)variable {
    Function2Inputs definiteIntegral;
    ExpressionType antiderivative = [self antiderivativeWithRespectTo:variable];
    if (antiderivative) {
        Function antidiff = [antiderivative functionWithVariable:variable];
        definiteIntegral = ^double (double start, double end) {
            return antidiff(end)-antidiff(start);
        };
    } else {
        definiteIntegral = [self numericalDefiniteIntegralWithRespectTo:variable];
    }
    return definiteIntegral;
}

- (Function2Inputs)slopeWithIndependentVariable:(NSString *)var1 andOtherVariable:(NSString *)var2 {
    ExpressionType derivative = [self partialDerivativeWithRespectTo:var1];
    return [derivative functionWithVariables:var1 :var2];
}

- (ExpressionType)substituteSubexpression:(ExpressionType)expressionToSubstitute forSubexpression:(ExpressionType)expressionToReplace {
    if ([self isEqualTo:expressionToReplace]) {
        return [expressionToSubstitute copy];
    }
    return [self copy];
}

@end
