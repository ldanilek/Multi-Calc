//
//  NSDecimalNumber+AdvancedMath.m
//  Multi-Calc
//
//  Created by Lee Danilek on 5/22/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "NSDecimalNumber+AdvancedMath.h"
#import "NSNumber+ExpressionNumber.h"
#import "NSNumberFormatter+DecimalNumber.h"

@implementation NSDecimalNumber (AdvancedMath)

- (NSDecimalNumber *)percent {
    return [self decimalNumberByMultiplyingBy:[NSDecimalNumber decimalNumberWithMantissa:1 exponent:-2 isNegative:NO]];
}

- (id)forwardingTargetForSelector:(SEL)aSelector {
    return [NumberValue number:self];
}

- (NSDecimalNumber *)factorial {
    if ([self intValue]<1) {
        return [NSDecimalNumber one];
    } else {
        return [self decimalNumberByMultiplyingBy:[[self decimalNumberBySubtracting:[NSDecimalNumber one]] factorial]];
    }
}

- (NSDecimalNumber *)toIntegerPower:(long long int)integerPower {
    BOOL negative = NO;
    if (integerPower<0) {
        negative=YES;
        integerPower*=-1;
    }
    NSDecimalNumber *final = [NSDecimalNumber one];
    for (int n=0; n<integerPower; n++) {
        final=[final decimalNumberByMultiplyingBy:self];
    }
    if (negative) {
        final=[[NSDecimalNumber one] decimalNumberByDividingBy:final];
    }
    return final;
}

- (NSDecimalNumber *)toPower:(NSDecimalNumber *)power {
    BOOL(^veryCloseToInt)(NSDecimalNumber *) = ^(NSDecimalNumber *number) {
        double difference = [number doubleValue]-[number intValue];
        BOOL close = difference<.05 && difference>-.05;
        return close;
    };
    if (veryCloseToInt(power)) {
        return [self toIntegerPower:[power longLongValue]];
    }
    NSDecimalNumber *denominator = [NSDecimalNumber one];
    NSDecimalNumber *numerator;
    while (!numerator) {
        denominator=[denominator decimalNumberByAdding:[NSDecimalNumber one]];
        numerator = [denominator decimalNumberByMultiplyingBy:power];
        if (!veryCloseToInt(numerator)) {
            numerator=nil;
        }
    }
    NSDecimalNumber *answer;
    @try {
        NSDecimalNumber *toPower = [self toIntegerPower:[numerator longLongValue]];
        answer = [toPower integerRoot:denominator];
    }
    @catch (NSException *exception) {
        NSLog(@"Exponent %@^%@ too erratic %@", [self display], [power display], exception);
    }
    @finally {
        answer=[NSDecimalNumber number:pow([self doubleValue], [power doubleValue])];
    }
    
    return answer;
}

- (NSString *)display {
    return [NSNumberFormatter stringFromDecimal:self];
}

- (NumberValue *)numberValue {
    NumberValue *numberValue;
    if (self.imaginary) {
        NSDecimalNumber *imaginaryNumber = [self copyDecimal];
        imaginaryNumber.imaginary=YES;
        numberValue=[NumberValue value:0];
        numberValue.imaginary=imaginaryNumber;
        numberValue.value=0;
    } else {
        numberValue = [NumberValue number:[self copyDecimal]];
    }
    return numberValue;
}

+ (NSDecimalNumber *)e {
    return [NSDecimalNumber decimalNumberWithString:@"2.71828182845904523536028747135266249"];
}

- (NSDecimalNumber *)naturalLog {
    //g-1+n/e^g=x
    NSDecimalNumber *guess = [self copyDecimal];
    for (int n=0; n<=10; n++) {
        NSDecimalNumber *previousGuess = [guess copyDecimal];
        guess=[previousGuess decimalNumberBySubtracting:[NSDecimalNumber one]];
        guess=[guess decimalNumberByAdding:[self decimalNumberByDividingBy:[[NSDecimalNumber e] toPower:previousGuess]]];
    }
    return guess;
}

- (NSDecimalNumber *)logBase10 {
    //x=g-1/ln(10)+n/(ln10*10^g)
    NSDecimalNumber *ten = [NSDecimalNumber decimalNumberWithMantissa:10 exponent:0 isNegative:NO];
    NSDecimalNumber *naturalLog10 = [ten naturalLog];
    NSDecimalNumber *guess = [NSDecimalNumber one];
    for (int n=0; n<=10; n++) {
        NSDecimalNumber *previousGuess = [guess copyDecimal];
        guess=[previousGuess decimalNumberBySubtracting:[[NSDecimalNumber one] decimalNumberByDividingBy:naturalLog10]];
        guess=[guess decimalNumberByAdding:[self decimalNumberByDividingBy:[naturalLog10 decimalNumberByMultiplyingBy:[ten toPower:previousGuess]]]];
    }
    return guess;
}

- (NSSet *)factors {
    NSMutableSet *factors = [NSMutableSet set];
    NSDecimalNumber *positiveSelf = [self copyDecimal];
    if ([self doubleValue]<0) {
        [factors addObject:[NSDecimalNumber number:-1]];
        positiveSelf=[[NSDecimalNumber number:0] decimalNumberBySubtracting:positiveSelf];
    }
    NSDecimalNumber *possibleFactor = [NSDecimalNumber number:2];
    NSDecimalNumber *increment = [NSDecimalNumber number:2];
    while ([possibleFactor doubleValue]<([positiveSelf doubleValue]/2+4)) {
        NSDecimalNumber *dividedBy = [positiveSelf decimalNumberByDividingBy:possibleFactor];
        if ([dividedBy intValue]==[dividedBy doubleValue]) {
            [factors addObject:[possibleFactor copyDecimal]];
        }
        possibleFactor=[possibleFactor decimalNumberByAdding:increment];
    }
    [factors addObject:[self copyDecimal]];
    if (self.imaginary) [factors addObject:[self.class i]];// to factor out i
    return [factors copy];
}

- (id <MathExpressionProtocol>)reciprocal {
    NSDecimalNumber *reciprocal = [[NSDecimalNumber one] decimalNumberByDividingBy:[self copyDecimal]];
    reciprocal.imaginary=self.imaginary;
    return reciprocal;
}

- (id)copyDecimal {
    NSDecimalNumber *copy = [NSDecimalNumber decimalNumberWithDecimal:[self decimalValue]];
    copy.imaginary=self.imaginary;
    return copy;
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
#warning DOESN't work with NEGATIVES WELL
- (NSDecimalNumber *)integerRoot:(NSDecimalNumber *)integerRoot {
    //x=g-g/m+n/(mg^(m-1))
    NSDecimalNumber *guess = [[self decimalNumberByAdding:[NSDecimalNumber one]] decimalNumberByMultiplyingBy:[NSDecimalNumber decimalNumberWithMantissa:5 exponent:-1 isNegative:NO]];
    for (int n=0; n<=10; n++) {
        NSDecimalNumber *previousGuess = [guess copyDecimal];
        guess = [previousGuess decimalNumberBySubtracting:[previousGuess decimalNumberByDividingBy:integerRoot]];
        guess = [guess decimalNumberByAdding:[self decimalNumberByDividingBy:[integerRoot decimalNumberByMultiplyingBy:[previousGuess toIntegerPower:[integerRoot longLongValue]-1]]]];
    }
    return guess;
}

+ (NSDecimalNumber *)imaginaryNumber:(double)value {
    NSDecimalNumber *imag = [self decimalNumberWithString:[NSString stringWithFormat:@"%g", value]];
    imag.imaginary=YES;
    return imag;
}

+ (NSDecimalNumber *)number:(double)value {
    return [self decimalNumberWithString:[NSString stringWithFormat:@"%g", value]];
}

//swizzle!
- (NSDecimalNumber *)addDecimal:(NSDecimalNumber *)decimalNumber {
    NSDecimalNumber *oldImplementation = [self addDecimal:decimalNumber];
    oldImplementation.imaginary=self.imaginary;
    return oldImplementation;
}

- (NSDecimalNumber *)subtractDecimal:(NSDecimalNumber *)decimalNumber {
    NSDecimalNumber *subtract = [self subtractDecimal:decimalNumber];
    subtract.imaginary=self.imaginary;
    return subtract;
}

- (NSDecimalNumber *)multiplyDecimal:(NSDecimalNumber *)decimalNumber {
    NSDecimalNumber *multiply = [self multiplyDecimal:decimalNumber];
    multiply.imaginary=(self.imaginary||decimalNumber.imaginary)&&!(self.imaginary&&decimalNumber.imaginary);//one imaginary not both
    return multiply;
}

- (NSDecimalNumber *)divideDecimal:(NSDecimalNumber *)decimalNumber { 
    NSDecimalNumber *divide = [self divideDecimal:decimalNumber];
    divide.imaginary=(self.imaginary||decimalNumber.imaginary)&&!(self.imaginary&&decimalNumber.imaginary);
    return divide;
}

- (NSDecimalNumber *)powerDecimal:(NSUInteger)decimalNumber {
    NSDecimalNumber *power = [self powerDecimal:decimalNumber];
    power.imaginary=self.imaginary;
    return power;
}

@end
