//
//  NSNumberFormatter+DecimalNumber.h
//  Multi-Calc
//
//  Created by Lee Danilek on 5/22/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>
@class DecimalNumber;

@interface NSNumberFormatter (DecimalNumber)

+ (NSString *)stringFromDecimal:(DecimalNumber *)number;//uses preference for sig figs
+ (NSString *)stringFromDecimal:(DecimalNumber *)number withSigFigs:(BOOL)sigFigs;
+ (NSNumberFormatter *)decimalNumberFormatter;
+ (NSString *)fullStringFromDecimal:(DecimalNumber *)number;

@end
