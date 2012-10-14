//
//  NSNumber+ExpressionNumber.h
//  Multi-Calc
//
//  Created by Lee Danilek on 5/10/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>
@class Equation;



@class NumberValue;
#import "NSString+FuntionAnalyzation.h"
@protocol NumberWrapper;



@interface NSNumber (ExpressionNumber) 

@property (nonatomic) BOOL imaginary;
+ (NSNumber *)imaginaryNumberWithDouble:(double)value;
+ (NSNumber *)one;
+ (NSNumber *)zero;
+ (NSNumber *)i;
+ (NSNumber *)negativeOne;

@end