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
#import "DecimalNumber.h"

@implementation NSNumberFormatter (DecimalNumber)

+ (BOOL)preferenceSigFigs {
    return [Setting valueForSettingTitle:SIG_FIGS_SETTING];
}

+ (NSString *)stringFromDecimal:(DecimalNumber *)number withSigFigs:(BOOL)sigFigs {
    if ([number isNotANumber]) {
        return @"Invalid";
    }
    if ([number numericallyEqualTo:[DecimalNumber e]]) {
        if (number.imaginary) {
            return @"ei";
        }
        return @"e";
    }
    if ([number numericallyEqualTo:[DecimalNumber pi]]) {
        if (number.imaginary) {
            return @"πi";
        }
        return @"π";
    }
    NSString *descriptionUnrounded = [number stringValue]; //already has negative and imaginary included
    int settingDecimals = [self decimalNumberFormatter].maximumFractionDigits;
    NSString *descriptionRounded;
    
    if (sigFigs) {//use sig figs, not rounding
        NSInteger decimals = number.significantDecimalPlaces;
        if (decimals<NSIntegerMax) {//not exact. if exact, ignore sig figs
            NSString *descriptionSigFigged = [descriptionUnrounded roundDecimalPlaces:decimals precise:YES];//round precisely
            descriptionRounded = descriptionSigFigged;
        }
    }
    
    if (!descriptionRounded) {
        //no sig figs, just round
        descriptionRounded = [descriptionUnrounded roundDecimalPlaces:settingDecimals];
    }
    
    
    
    return descriptionRounded;
}

+ (NSString *)stringFromDecimal:(DecimalNumber *)number {
    return [self stringFromDecimal:number withSigFigs:[self preferenceSigFigs]];
}

+ (NSString *)fullStringFromDecimal:(DecimalNumber *)number {
    NSString *descriptionUnrounded = [number stringValue];
    if (number.imaginary) {
        descriptionUnrounded=[descriptionUnrounded stringByAppendingString:@"i"];
    }
    return descriptionUnrounded;
}

+ (NSNumberFormatter *)decimalNumberFormatter {
    static NSNumberFormatter *formatter;
    if (!formatter) {
        formatter = [[NSNumberFormatter alloc] init];
        formatter.maximumFractionDigits=[Setting valueForSettingTitle:@"Decimal Place Value"];
        formatter.generatesDecimalNumbers=YES;
    }
    return formatter;
}

- (NSString *)filteredStringFromNumber:(NSNumber *)number {
    NSString *oldString = [self filteredStringFromNumber:number];
    if ([number doubleValue]==[[DecimalNumber infinity] doubleValue]) {
        return @"∞";
    }
    return oldString;
}

@end
