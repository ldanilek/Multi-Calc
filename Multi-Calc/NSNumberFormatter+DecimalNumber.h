//
//  NSNumberFormatter+DecimalNumber.h
//  Multi-Calc
//
//  Created by Lee Danilek on 5/22/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface NSNumberFormatter (DecimalNumber)

+ (NSString *)stringFromDecimal:(NSDecimalNumber *)number;
+ (NSNumberFormatter *)decimalNumberFormatter;
+ (NSString *)fullStringFromDecimal:(NSDecimalNumber *)number;

@end
