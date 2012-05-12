//
//  NSSet+Expression.h
//  Multi-Calc
//
//  Created by Lee Danilek on 5/11/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "NSNumber+ExpressionNumber.h"

@interface NSSet (Expression)

- (BOOL)containsExpression:(id <MathExpressionProtocol>)expression;

@end
