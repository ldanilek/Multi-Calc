//
//  NSDecimalNumber+AdvancedMath.h
//  Multi-Calc
//
//  Created by Lee Danilek on 5/22/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface NSDecimalNumber (AdvancedMath)

- (NSDecimalNumber *)squareRoot;
+ (NSDecimalNumber *)imaginaryNumber:(double)value;
+ (NSDecimalNumber *)number:(double)value;

@end
