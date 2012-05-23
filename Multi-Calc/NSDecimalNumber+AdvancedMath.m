//
//  NSDecimalNumber+AdvancedMath.m
//  Multi-Calc
//
//  Created by Lee Danilek on 5/22/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "NSDecimalNumber+AdvancedMath.h"
#import "NSNumber+ExpressionNumber.h"

@implementation NSDecimalNumber (AdvancedMath)

- (id)copyDecimal {
    return [NSDecimalNumber decimalNumberWithDecimal:[self decimalValue]];
}

- (NSDecimalNumber *)squareRoot {
    NSDecimalNumber *half = [NSDecimalNumber decimalNumberWithMantissa:5 exponent:-1 isNegative:NO];
    NSDecimalNumber *guess = [[self decimalNumberByAdding:[NSDecimalNumber one]] decimalNumberByMultiplyingBy:half];
    NSDecimalNumber *squareRoot = [guess copyDecimal];
    NSDecimalNumber *positiveRegularSelf = [self copyDecimal];
    if (self.imaginary) {
        [NSException raise:@"Imaginary root" format:@"Hi"];
    } else if ([self doubleValue]<0) {
        guess.imaginary=YES;
        positiveRegularSelf=[self decimalNumberByMultiplyingBy:[NSDecimalNumber number:-1]];
    }
    for (int n=0; n<10; n++) {
        NSDecimalNumber *previousGuess = [guess copyDecimal];
        guess = [positiveRegularSelf decimalNumberByDividingBy:previousGuess];
        guess = [guess decimalNumberByAdding:previousGuess];
        guess = [guess decimalNumberByMultiplyingBy:half];
    }
    squareRoot = guess;
    return squareRoot;
}

+ (NSDecimalNumber *)imaginaryNumber:(double)value {
    NSDecimalNumber *imag = [self decimalNumberWithString:[NSString stringWithFormat:@"%g", value]];
    imag.imaginary=YES;
    return imag;
}

+ (NSDecimalNumber *)number:(double)value {
    return [self decimalNumberWithString:[NSString stringWithFormat:@"%g", value]];
}

@end
