//
//  NSSet+Expression.m
//  Multi-Calc
//
//  Created by Lee Danilek on 5/11/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "NSSet+Expression.h"
#import "Expression.h"
#import "NSNumber+ExpressionNumber.h"

@implementation NSSet (Expression)

- (BOOL)containsExpression:(id<MathExpressionProtocol>)expression {
    for (id object in self) {
        if ([object conformsToProtocol:@protocol(MathExpressionProtocol)]) {
            BOOL same = [expression isEqualTo:object];
            if (same) {
                return YES;
            }
        }
    }
    return NO;
}

@end
