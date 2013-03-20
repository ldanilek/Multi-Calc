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
@property (strong, nonatomic) id <MathExpressionProtocol> operand;
@property (strong, nonatomic) NSArray *additionalOperands;
@property (strong, nonatomic) NSString *variable;

+ (id <MathExpressionProtocol>)expressionForString:(NSString *)expressionString;//can be input text, uses variables x and y
+ (id <MathExpressionProtocol>)expressionForString:(NSString *)expressionString withVariables:(NSArray *)variables;//only works with "good" expressions, so must [string pad] input

+ (Expression *)expressionType:(Operation)operation operand:(id <MathExpressionProtocol>)operand additionalOperands:(NSArray *)additionalOperands;

+ (id <MathExpressionProtocol>)expressionForValue:(NumberValue *)number;

- (void)reverseAllOperands;

+ (Expression *)variable:(NSString *)variable;
+ (Expression *)derivativeOf:(id <MathExpressionProtocol>)expression withVariable:(NSString *)variable;

+ (id <MathExpressionProtocol>)monomialWithCoefficient:(id <MathExpressionProtocol>)coefficient andVariableDegrees:(NSDictionary *)variableDegrees;

- (void)arrangeOperandsByDegree;

- (BOOL)niceNumber;

@end
