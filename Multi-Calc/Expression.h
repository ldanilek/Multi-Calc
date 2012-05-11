//
//  Expression.h
//  Multi-Calc
//
//  Created by Lee Danilek on 5/10/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ExpressionNumber.h"

typedef enum {
    OperationAdd,
    OperationSubtract,
    OperationDivide,
    OperationMultiply,
    OperationSquareRoot,
} Operation;

@interface Expression : NSObject <MathExpressionProtocol>

@property Operation operation;
@property (strong) NSArray *operands;
@property (strong) NSString *variable;
@property (nonatomic, readonly) BOOL isConstant;//varible not included

- (id)factorOut:(id)factor;
+ (Expression *)expressionForString:(NSString *)expressionString;

@end
