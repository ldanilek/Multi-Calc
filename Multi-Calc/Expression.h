//
//  Expression.h
//  Multi-Calc
//
//  Created by Lee Danilek on 5/10/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "NSNumber+ExpressionNumber.h"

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
    
} Operation;

@interface Expression : NSObject <MathExpressionProtocol>

@property Operation operation;
@property (strong, nonatomic) id <MathExpressionProtocol> operand;
@property (strong, nonatomic) NSArray *additionalOperands;
@property (strong) NSString *variable;

+ (id <MathExpressionProtocol>)expressionForString:(NSString *)expressionString;
+ (id <MathExpressionProtocol>)expressionForString:(NSString *)expressionString withVariables:(NSArray *)variables;

+ (Expression *)expressionType:(Operation)operation operand:(id <MathExpressionProtocol>)operand additionalOperands:(NSArray *)additionalOperands;

+ (id <MathExpressionProtocol>)expressionForValue:(NumberValue *)number;

- (void)reverseAllOperands;

+ (Expression *)variable:(NSString *)variable;

@end
