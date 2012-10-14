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
#import "NSString+MathematicAnalyzation.h"
#import "PermutComboBrain.h"
#import "Expression.h"

@implementation NSDecimalNumber (AdvancedMath)

- (BOOL)isPowerOf10 {
    NSDecimalNumber *log = [self logBase10];
    return [log intValue]==[log doubleValue];
}



- (id)forwardingTargetForSelector:(SEL)aSelector {
    return [NumberValue number:self];
}



- (id <MathExpressionProtocol>)negative {
    return [Expression expressionType:OperationNegative operand:self additionalOperands:nil];
}



- (int)nearestInt {
    int myInt = [self intValue];
    if (([self doubleValue]-myInt)>.5) {
        myInt++;
    }
    return myInt;
}



- (NSString *)display {
    return [NSNumberFormatter stringFromDecimal:self];
}



- (NSDecimalNumber *)factorOut:(NSDecimalNumber *)factor {//factor constant out of number
    NSDecimalNumber *factoredOut = [self decimalNumberByDividingBy:factor];//divide
    if (self.imaginary&&factor.imaginary) {
        factoredOut=[factoredOut decimalNumberByMultiplyingBy:(NSDecimalNumber *)[NSDecimalNumber negativeOne]];
    }
    return factoredOut;
}

- (NSSet *)factors {
    
    NSMutableSet *factors = [NSMutableSet set];
    
    @autoreleasepool {
        NSDecimalNumber *positiveSelf = (NSDecimalNumber *)[self copy];
        if ([self doubleValue]<0) {
            [factors addObject:[NSDecimalNumber number:-1]];
            positiveSelf=[[NSDecimalNumber zero] decimalNumberBySubtracting:positiveSelf];
        }
        positiveSelf.imaginary=NO;
        unsigned long long possibleFactor = 2;
        NSDecimalNumber *mySqrt = [positiveSelf squareRoot];
        double maxFactor = [mySqrt doubleValue];
        while (possibleFactor<maxFactor) {
            void(^checkFactor)(void) = ^(void) {
                NSDecimalNumber *factorNumber = [NSDecimalNumber decimalNumberWithMantissa:possibleFactor exponent:0 isNegative:NO];
                NSDecimalNumber *dividedBy = [positiveSelf decimalNumberByDividingBy:factorNumber];
                if ([dividedBy intValue]==[dividedBy doubleValue]) {
                    [factors addObject:factorNumber];
                    [factors addObject:dividedBy];
                }
            };
            
            @autoreleasepool {
                checkFactor();
            }
            
            possibleFactor++;
        }
        if ([mySqrt doubleValue]==[mySqrt intValue]) {
            [factors addObject:mySqrt];
        }
        [factors addObject:[self copy]];
        if (self.imaginary) [factors addObject:[self.class i]];// to factor out i
    }
    
    return [factors copy];
}

- (id <MathExpressionProtocol>)reciprocal {
    return [Expression expressionType:OperationReciprocal operand:self additionalOperands:nil];
}

- (NSDecimalNumber *)copy {
    NSDecimalNumber *copy = [NSDecimalNumber decimalNumberWithDecimal:[self decimalValue]];
    copy.imaginary=self.imaginary;
    return copy;
}

+ (NSDecimalNumber *)imaginaryNumber:(double)value {
    NSDecimalNumber *imag = [[NSDecimalNumber alloc] initWithDouble:value];
    imag.imaginary=YES;
    return imag;
}

+ (NSDecimalNumber *)number:(double)value {
    return [[self alloc] initWithDouble:value];
}



- (NSDecimalNumber *)convertFromDegreesToRadians {
    NSDecimalNumber *conversion = [[NSDecimalNumber pi] decimalNumberByDividingBy:[NSDecimalNumber decimalNumberWithString:@"180"]];
    return [self decimalNumberByMultiplyingBy:conversion];
}

@end
