//
//  NSNumber+ExpressionNumber.m
//  Multi-Calc
//
//  Created by Lee Danilek on 5/10/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "NSNumber+ExpressionNumber.h"
#import <objc/runtime.h>


@implementation NSNumber (ExpressionNumber)

- (NumberValue)numberValue {
    NumberValue numberValue = value([self doubleValue]);
    if (self.imaginary) {
        numberValue.imaginaryPart=[self doubleValue];
        numberValue.value=0;
    }
    return numberValue;
}

+ (NSNumber *)imaginaryNumberWithDouble:(double)value {
    NSNumber *real = [self numberWithDouble:value];
    real.imaginary=YES;
    return real;
}

+ (NSSet *)factorsOfDouble:(double)number {
    NSMutableSet *factorSet = [NSMutableSet set];
    for (int possibleFactor=1; possibleFactor<=number; possibleFactor++) {
        if (!number%possibleFactor) {//is factor because no remainder
            int factor = possibleFactor;
            NSNumber *expressionNumber = [NSNumber numberWithDouble:factor];
            int negativeFactor = -1*factor;
            NSNumber *negativeNumber = [NSNumber numberWithDouble:negativeFactor];
            [factorSet addObject:expressionNumber];
            [factorSet addObject:negativeNumber];
        }
    }
    [factorSet addObject:[NSNumber numberWithDouble:number]];
    [factorSet addObject:[NSNumber numberWithDouble:1]];
    [factorSet addObject:[NSNumber imaginaryNumberWithDouble:1]];
    
    return [factorSet copy];
}

- (NSSet *)factors {
    return [self.class factorsOfDouble:[self doubleValue]];
}

- (NSString *)display {
    NumberValue value = [self numberValue];
    return [NSString displayOfValue:value];
}

static char const *imaginaryNumberKey = "NSNumber is imaginary key";

- (BOOL)imaginary {
    NSNumber *boolValue = objc_getAssociatedObject(self, imaginaryNumberKey);
    return [boolValue boolValue];
}

- (void)setImaginary:(BOOL)imaginary {
    NSNumber *boolValue = [NSNumber numberWithBool:imaginary];
    objc_setAssociatedObject(self, imaginaryNumberKey, boolValue, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

@end
