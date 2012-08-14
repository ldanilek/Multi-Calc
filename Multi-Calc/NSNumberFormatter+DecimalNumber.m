//
//  NSNumberFormatter+DecimalNumber.m
//  Multi-Calc
//
//  Created by Lee Danilek on 5/22/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "NSNumberFormatter+DecimalNumber.h"
#import "NSString+ConvenienceString.h"
#import "Setting.h"
#import "NSDecimalNumber+AdvancedMath.h"

@implementation NSNumberFormatter (DecimalNumber)

+ (NSString *)stringFromDecimal:(NSDecimalNumber *)number {
    if ([number isInfinity]) {
        return @"∞";
    }
    if ([number isEqualTo:[NSDecimalNumber e]]) {
        return @"e";
    }
    NSString *descriptionUnrounded = [number descriptionWithLocale:[NSLocale systemLocale]];
    NSString *descriptionRounded = [descriptionUnrounded roundDecimalPlaces:(int)[self decimalNumberFormatter].maximumFractionDigits];
    if (number.imaginary) {
        if (![descriptionRounded isEqualToString:@"0"]) {
            descriptionRounded=[descriptionRounded stringByAppendingString:@"i"];
            if ([descriptionRounded isEqualToString:@"1i"]) {
                descriptionRounded=@"i";
            } else if ([descriptionRounded isEqualToString:@"-1i"]) {
                descriptionRounded = @"-i";
            }
        }
        
    }
    return descriptionRounded;
}

+ (NSString *)fullStringFromDecimal:(NSDecimalNumber *)number {
    NSString *descriptionUnrounded = [number descriptionWithLocale:[NSLocale systemLocale]];
    if (number.imaginary) {
        descriptionUnrounded=[descriptionUnrounded stringByAppendingString:@"i"];
    }
    return descriptionUnrounded;
}

+ (NSNumberFormatter *)decimalNumberFormatter {
    NSNumberFormatter *formatter = [[NSNumberFormatter alloc] init];
    formatter.maximumFractionDigits=[Setting valueForSettingTitle:@"Decimal Place Value"];
    formatter.generatesDecimalNumbers=YES;
    return formatter;
}

- (NSString *)filteredStringFromNumber:(NSNumber *)number {
    NSString *oldString = [self filteredStringFromNumber:number];
    if ([number doubleValue]==[[NSDecimalNumber infinity] doubleValue]) {
        return @"∞";
    }
    return oldString;
}

@end
