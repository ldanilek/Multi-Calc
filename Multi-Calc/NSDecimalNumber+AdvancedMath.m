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

#define DECIMAL_INFINITY 102938485

- (BOOL)isInfinity {
    unsigned long long myValue = [self unsignedLongLongValue];
    
    return myValue==DECIMAL_INFINITY;
}

+ (NSDecimalNumber *)infinity {
    return [NSDecimalNumber decimalNumberWithMantissa:DECIMAL_INFINITY exponent:0 isNegative:NO];
}

- (NSDecimalNumber *)sine {
    //taylor series?
    return [NSDecimalNumber number:sin([self doubleValue])];
    NSDecimalNumber * sum=[NSDecimalNumber zero];
    BOOL negative = NO;
    for (int n=1; n<=55; n+=2) {
        NSDecimalNumber * power= [self toIntegerPower:n];
        NSDecimalNumber *factorialNumber =[[NSDecimalNumber decimalNumberWithMantissa:n exponent:0 isNegative:NO] factorial];
        NSDecimalNumber *divide = [power decimalNumberByDividingBy:factorialNumber];
        if (negative) {
            sum = [sum decimalNumberBySubtracting:divide];
        } else {
        sum = [sum decimalNumberByAdding:divide];
        }
        negative=!negative;
    }
    return sum;
}

- (BOOL)isPowerOf10 {
    NSDecimalNumber *log = [self logBase10];
    return [log intValue]==[log doubleValue];
}

- (BOOL)isEqualTo:(NSDecimalNumber *)expression {
    return [expression isKindOfClass:self.class]&&([self doubleValue]==[expression doubleValue]);
    NSComparisonResult result = NSOrderedAscending;
    if ([expression isKindOfClass:self.class]) {
        result=[self compare:expression];
    }
    return result==NSOrderedSame;
}

- (NSDecimalNumber *)square {
    return [self decimalNumberByMultiplyingBy:self];
}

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
        NSDecimalNumber *factorialOfOneMinus = [[self decimalNumberBySubtracting:[NSDecimalNumber one]] factorial];//recursion
        return [self decimalNumberByMultiplyingBy:factorialOfOneMinus];
    }
}

- (id <MathExpressionProtocol>)negative {
    return [Expression expressionType:OperationNegative operand:self additionalOperands:nil];
}

- (NSDecimalNumber *)toIntegerPower:(long long int)integerPower {
    BOOL negative = NO;
    if (integerPower<0) {
        negative=YES;
        integerPower*=-1;
    }
    NSDecimalNumber *final = [NSDecimalNumber one];
    if ([self doubleValue]) {
        for (int n=0; n<integerPower; n++) {
            final=[final decimalNumberByMultiplyingBy:self];
        }
        if (negative) {
            final=[[NSDecimalNumber one] decimalNumberByDividingBy:final];
        }
    } else{
        final=[NSDecimalNumber zero];
    }
    return final;
}

- (int)nearestInt {
    int myInt = [self intValue];
    if (([self doubleValue]-myInt)>.5) {
        myInt++;
    }
    return myInt;
}

- (NSDecimalNumber *)toPower:(NSDecimalNumber *)power {
    if ([self isEqualTo:[NSDecimalNumber e]]) {
        return [power eToPower];
    }
    BOOL(^veryCloseToInt)(NSDecimalNumber *) = ^(NSDecimalNumber *number) {
        double difference = [number doubleValue]-[number nearestInt];
        BOOL close = difference<.005 && difference>-.005;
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
    NSDecimalNumber *answer=[NSDecimalNumber zero];
    if ([self doubleValue]) {
        @try {
            NSDecimalNumber *toPower = [self toIntegerPower:[numerator longLongValue]];
            answer = [toPower integerRoot:denominator];
            NSLog(@"Exponent worked %@^%@=%@",[self display], [power display], [answer display]);
        }
        @catch (NSException *exception) {
            NSLog(@"Exponent %@^%@ too erratic %@", [self display], [power display], exception);
            NSDecimalNumber *nonPreciseAnswer = [NSDecimalNumber number:pow([self doubleValue], [power doubleValue])];
            NSLog(@"Evaluate %@", [nonPreciseAnswer display]);
            answer=nonPreciseAnswer;
        }
    }
    
    return answer;
}

- (NSString *)display {
    return [NSNumberFormatter stringFromDecimal:self];
}

+ (NSDecimalNumber *)zeroSwizzle {
    NSDecimalNumber *regular = [self zeroSwizzle];
    regular.imaginary=NO;
    return regular;
}

- (NumberValue *)numberValue {
    NumberValue *numberValue;
    if (self.imaginary) {
        numberValue=[NumberValue value:0];
        numberValue.imaginary=(NSDecimalNumber *)[self copy];
    } else {
        numberValue = [NumberValue number:(NSDecimalNumber *)[self copy]];
    }
    return numberValue;
}

+ (NSDecimalNumber *)e {
    return [NSDecimalNumber decimalNumberWithString:@"2.71828182845904523536028747135266249"];
}

#define HIGH_PRECISION_LOGARITHM YES

- (NSDecimalNumber *)eToPower {//uses taylor series
    NSDecimalNumber *positiveExponent = self;
    BOOL negative = NO;
    if ([positiveExponent doubleValue]<0) {
        positiveExponent=[[NSDecimalNumber zero] decimalNumberBySubtracting:positiveExponent];
        negative=YES;
    }
    NSDecimalNumber *sum = [NSDecimalNumber one];
    for (long long int power=1; power<=30; power++) {
        NSDecimalNumber *powerNumber = [[NSDecimalNumber alloc] initWithLongLong:power];
        NSDecimalNumber *toPower = [self toIntegerPower:power];
        NSDecimalNumber *factorial = [powerNumber factorial];
        NSDecimalNumber *term = [toPower decimalNumberByDividingBy:factorial];
        sum = [sum decimalNumberByAdding:term];
    }
    if (negative) {
        sum = [[NSDecimalNumber one] decimalNumberByDividingBy:sum];
    }
    return sum;
}

- (NSDecimalNumber *)naturalLog {
    //g-1+n/e^g=x
    if ([self doubleValue]||[self longLongValue]) {
        NSDecimalNumber *lowerGuess = [NSDecimalNumber zero];
        while (pow(M_E, [lowerGuess doubleValue])<[self doubleValue]) {
            lowerGuess=[lowerGuess decimalNumberByAdding:[NSDecimalNumber one]];
        }
        NSDecimalNumber *guess = lowerGuess;
        for (int n=0; n<=50; n++) {
            if (![guess isInfinity]) {
                NSDecimalNumber *previousGuess = (NSDecimalNumber *)[guess copy];
                guess=[previousGuess decimalNumberBySubtracting:[NSDecimalNumber one]];
                NSDecimalNumber *eToPower = [previousGuess eToPower];
                guess=[guess decimalNumberByAdding:[self decimalNumberByDividingBy:eToPower]];
            }
            
        }
        NSLog(@"ln(%@)=%@", [self display], [guess display]);
        return guess;
    } else {
        return [NSDecimalNumber infinity];
    }
}

- (NSDecimalNumber *)logBase10 {
    return [[NSDecimalNumber alloc] initWithDouble:log10([self doubleValue])];
    //x=g-1/ln(10)+n/(ln10*10^g)
    NSDecimalNumber *ten = [NSDecimalNumber decimalNumberWithMantissa:10 exponent:0 isNegative:NO];
    NSDecimalNumber *naturalLog10 = [ten naturalLog];
    NSDecimalNumber *lowerGuess = [NSDecimalNumber zero];
    while (pow(10,[lowerGuess doubleValue])<[self doubleValue]) {
        lowerGuess=[lowerGuess decimalNumberByAdding:[NSDecimalNumber one]];
    }
    NSDecimalNumber *guess = lowerGuess;
    for (int n=0; n<=50; n++) {
        NSDecimalNumber *previousGuess = (NSDecimalNumber *)[guess copy];
        guess=[previousGuess decimalNumberBySubtracting:[[NSDecimalNumber one] decimalNumberByDividingBy:naturalLog10]];
        NSDecimalNumber *ln10TimesTenToPowerPreviousGuess = [naturalLog10 decimalNumberByMultiplyingBy:[ten toPower:previousGuess]];
        guess=[guess decimalNumberByAdding:[self decimalNumberByDividingBy:ln10TimesTenToPowerPreviousGuess]];
    }
    NSLog(@"log(%@)=%@", [self display], [guess display]);
    return guess;
}

+ (NSDecimalNumber *)negativeOne {
    return [self decimalNumberWithString:@"-1"];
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

- (NSDecimalNumber *)positive {
    NSDecimalNumber *positiveRegularSelf = self;
    if ([self doubleValue]<0) {
        positiveRegularSelf=[self decimalNumberByMultiplyingBy:[NSDecimalNumber number:-1]];
        positiveRegularSelf.imaginary=self.imaginary;
    }
    return positiveRegularSelf;
}

#warning squareRootOfi
- (NSDecimalNumber *)squareRoot {
    NSDecimalNumber *half = [NSDecimalNumber decimalNumberWithMantissa:5 exponent:-1 isNegative:NO];
    NSDecimalNumber *guess = [[[self positive] decimalNumberByAdding:[NSDecimalNumber one]] decimalNumberByMultiplyingBy:half];
    NSDecimalNumber *squareRoot;
    NSDecimalNumber *positiveRegularSelf = [self positive];
    if (self.imaginary) {
        [NSException raise:@"Imaginary root" format:@"Hi"];
    } else if ([self doubleValue]<0) {
        guess.imaginary=YES;
    }
    for (int n=0; n<20; n++) {
        NSDecimalNumber *previousGuess = (NSDecimalNumber *)[guess copy];
        guess = [positiveRegularSelf decimalNumberByDividingBy:previousGuess];
        guess = [guess decimalNumberByAdding:previousGuess];
        guess = [guess decimalNumberByMultiplyingBy:half];
    }
    squareRoot = guess;
    return [squareRoot positive];
}

+ (NSDecimalNumber *)two {
    return [NSDecimalNumber decimalNumberWithMantissa:2 exponent:0 isNegative:NO];
}

+ (NSDecimalNumber *)twoPi {
    return [[NSDecimalNumber pi] decimalNumberByMultiplyingBy:[NSDecimalNumber two]];
}

- (NSDecimalNumber *)absoluteValue {
    if ([self doubleValue]<0) {
        return [self decimalNumberByMultiplyingBy:[NSDecimalNumber decimalNumberWithString:@"-1"]];
    }
    return (NSDecimalNumber *)[self copy];
}

- (NSDecimalNumber *)integerRoot:(NSDecimalNumber *)integerRoot {
    //x=g-g/m+n/(mg^(m-1))
    BOOL negativeRoot = [integerRoot longLongValue]<0;
    if (negativeRoot) {
        integerRoot = [integerRoot decimalNumberByMultiplyingBy:[NSDecimalNumber decimalNumberWithMantissa:1 exponent:0 isNegative:YES]];
    }
    long long mMinus1 = [integerRoot longLongValue]-1;
    NSDecimalNumber *guess = [NSDecimalNumber one];
    for (int n=0; n<=10; n++) {
        NSDecimalNumber *previousGuess = guess;
        guess = [previousGuess decimalNumberBySubtracting:[previousGuess decimalNumberByDividingBy:integerRoot]];
        NSDecimalNumber *toPower = [previousGuess toIntegerPower:mMinus1];
        NSDecimalNumber *intermediateStep = [integerRoot decimalNumberByMultiplyingBy:toPower];
        guess = [guess decimalNumberByAdding:[self decimalNumberByDividingBy:intermediateStep]];
    }
    if (negativeRoot) {
        guess=[[NSDecimalNumber one] decimalNumberByDividingBy:guess];
    }
    return guess;
}

+ (NSDecimalNumber *)imaginaryNumber:(double)value {
    NSDecimalNumber *imag = [[NSDecimalNumber alloc] initWithDouble:value];
    imag.imaginary=YES;
    return imag;
}

+ (NSDecimalNumber *)number:(double)value {
    return [[self alloc] initWithDouble:value];
}

//swizzle!
- (NSDecimalNumber *)addDecimal:(NSDecimalNumber *)decimalNumber {
    if ([self isInfinity]||[decimalNumber isInfinity]) {
        return [NSDecimalNumber infinity];
    }
    NSDecimalNumber *oldImplementation = [self addDecimal:decimalNumber];
    if (self.imaginary&&decimalNumber.imaginary) {
        oldImplementation.imaginary=YES;
    }
    return oldImplementation;
}

- (NSDecimalNumber *)subtractDecimal:(NSDecimalNumber *)decimalNumber {
    if ([self isInfinity]||[decimalNumber isInfinity]) {
        return [NSDecimalNumber infinity];
    }
    NSDecimalNumber *subtract = [self subtractDecimal:decimalNumber];
    if (self.imaginary&&decimalNumber.imaginary) {
        subtract.imaginary=YES;
    }
    
    return subtract;
}

- (NSDecimalNumber *)multiplyDecimal:(NSDecimalNumber *)decimalNumber {
    if ([self isInfinity]||[decimalNumber isInfinity]) {
        return [NSDecimalNumber infinity];
    }
    NSDecimalNumber *multiply = [self multiplyDecimal:decimalNumber];
    BOOL imaginary = self.imaginary;
    BOOL otherImaginary = decimalNumber.imaginary;
    if ((imaginary||otherImaginary)&&!(imaginary&&otherImaginary)) {
        multiply.imaginary=YES;
    }
    return multiply;
}

- (NSDecimalNumber *)divideDecimal:(NSDecimalNumber *)decimalNumber {
    if ([self isInfinity]) {
        return [NSDecimalNumber infinity];
    }
    if ([decimalNumber isInfinity]) {
        return [NSDecimalNumber zero];
    }
    NSDecimalNumber *divide;
    @try {
        divide = [self divideDecimal:decimalNumber];
    }
    @catch (NSException *exception) {
        NSLog(@"Divide Not Work %@", exception);
        if ([exception.name isEqualToString:NSDecimalNumberDivideByZeroException]) {
            divide = [NSDecimalNumber infinity];
        }
        
    }
    BOOL imaginary = self.imaginary;
    BOOL otherImaginary = decimalNumber.imaginary;
    if ((imaginary||otherImaginary)&&!(imaginary&&otherImaginary)) {
        divide.imaginary=YES;
    }
    return divide;
}

- (NSDecimalNumber *)powerDecimal:(NSUInteger)decimalNumber {
    NSDecimalNumber *power = [self powerDecimal:decimalNumber];
    power.imaginary=self.imaginary;
    return power;
}

+ (NSDecimalNumber *)pi {
    return [NSDecimalNumber decimalNumberWithString:@"3.14159265358979323846264338327950288"];
}

- (NSDecimalNumber *)convertFromDegreesToRadians {
    NSDecimalNumber *conversion = [[NSDecimalNumber pi] decimalNumberByDividingBy:[NSDecimalNumber decimalNumberWithString:@"180"]];
    return [self decimalNumberByMultiplyingBy:conversion];
}

@end
