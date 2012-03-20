//
//  NSString+FuntionAnalyzation.h
//  Multi-Calc
//
//  Created by Lee Danilek on 3/15/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "NSString+ConvenienceString.h"

typedef double(^Function)(double);

@interface NSString (FuntionAnalyzation)

- (NSString *)phantomMultiplication;
- (Function)analyzeFunctionForVariable:(NSString *)independentVariable;//all inputs and outputs in radians

@end
