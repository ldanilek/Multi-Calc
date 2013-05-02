//
//  Expression.h
//  Multi-Calc
//
//  Created by Lee Danilek on 5/10/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>
@class NumberValue;
#import "MathExpressionProtocol.h"

typedef enum {
    OperationAdd,
    OperationSubtract,
    OperationDivide,
    OperationMultiply,
    OperationPower,
    OperationSquareRoot,
    OperationVariable,
    
    OperationArcCosine,
    OperationArcSine,
    OperationArcTangent,
    OperationArcCosecant,
    OperationArcCotangent,
    OperationArcSecant,
    
    OperationCosine,
    OperationSine,
    OperationTangent,
    OperationCosecant,
    OperationCotangent,
    OperationSecant,
    
    OperationLog,
    OperationLn,
    OperationAbs,
    OperationInt,
    
    OperationFactorial,
    OperationPermutation,
    OperationCombination,
    
    OperationDerivative,
    OperationIntegral,
    
    OperationReciprocal,
    OperationNegative,
    
    
    OperationCis,//for backwards compatibility, add new operations to bottom for archived expressions
    
    OperationHyperbolicArcCosine,
    OperationHyperbolicArcSine,
    OperationHyperbolicArcTangent,
    OperationHyperbolicArcCosecant,
    OperationHyperbolicArcCotangent,
    OperationHyperbolicArcSecant,
    
    OperationHyperbolicCosine,
    OperationHyperbolicSine,
    OperationHyperbolicTangent,
    OperationHyperbolicCosecant,
    OperationHyperbolicCotangent,
    OperationHyperbolicSecant,
    
} Operation;

#import "DecimalNumber+Expression.h"

@interface Expression : NSObject <MathExpressionProtocol>

@property (nonatomic) Operation operation;
@property (strong, nonatomic) ExpressionType operand;
@property (strong, nonatomic) NSArray *additionalOperands;
@property (strong, nonatomic) NSString *variable;

+ (ExpressionType)expressionForString:(NSString *)expressionString;//can be input text, uses variables x and y
+ (ExpressionType)expressionForString:(NSString *)expressionString withVariables:(NSArray *)variables;//only works with "good" expressions, so must [string pad] input

+ (Expression *)expressionType:(Operation)operation operand:(ExpressionType)operand additionalOperands:(NSArray *)additionalOperands;

+ (ExpressionType)expressionForValue:(NumberValue *)number;

- (void)reverseAllOperands;

+ (Expression *)variable:(NSString *)variable;
+ (Expression *)derivativeOf:(ExpressionType)expression withVariable:(NSString *)variable;

+ (ExpressionType)monomialWithCoefficient:(ExpressionType)coefficient andVariableDegrees:(NSDictionary *)variableDegrees;

- (void)arrangeOperandsByDegree;

- (BOOL)niceNumber;

//+ (ImplicitValue)implicitRootWithSlope:(ImplicitValue)slope value:(ImplicitValue)implicitValue;//newton's method
+ (Root)rootWithSlope:(Function)slope value:(Function)value;//newton's method
+ (Function)derivativeOfFunction:(Function)function;//uses numerical derivative
+ (Root)rootsOfFunction:(Function)function;

@end
