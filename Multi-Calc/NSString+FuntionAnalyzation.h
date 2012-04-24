//
//  NSString+FuntionAnalyzation.h
//  Multi-Calc
//
//  Created by Lee Danilek on 3/15/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "NSString+ConvenienceString.h"

typedef enum {
    equalTo,
    greaterThan,
    lessThan
} NumberRelationship;

typedef double(^Function)(double);
typedef NumberRelationship(^ImplicitFunction)(double, double);

@interface NSString (FuntionAnalyzation)

- (NSString *)phantomMultiplication;
- (Function)analyzeFunctionForVariable:(NSString *)independentVariable;//all inputs and outputs in radians

- (ImplicitFunction)analyzeImplicitFunctionForVariable:(NSString *)one andVariable:(NSString *)other;

@end
