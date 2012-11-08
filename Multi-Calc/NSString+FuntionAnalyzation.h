//
//  NSString+FuntionAnalyzation.h
//  Multi-Calc
//
//  Created by Lee Danilek on 3/15/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "NSString+ConvenienceString.h"

#define NEGATIVE_FUNCTION @"–"

#import "DecimalNumber+Expression.h"

@interface NSString (FuntionAnalyzation)

- (NSString *)replaceNegative;
- (NSString *)replaceOperationsInParenthesis;
- (NSString *)replaceOperationsInParenthesisBack;
- (NSString *)insideParenthesis;
+ (NSArray *)parenthesisPrefixes;
- (NSString *)phantomMultiplication;
- (Function)analyzeFunctionForVariable:(NSString *)independentVariable;//all inputs and outputs in radians

- (ImplicitFunction)analyzeImplicitFunctionForVariable:(NSString *)one andVariable:(NSString *)other;
- (Relationship)relationship;
- (NSString *)relationshipString;

@end
