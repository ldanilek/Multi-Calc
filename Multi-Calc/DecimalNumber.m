//
//  DecimalNumber.m
//  Multi-Calc
//
//  Created by Lee Danilek on 9/22/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "NSString+ConvenienceString.h"

#define CUSTOM_DECIMALNUMBER YES

#import "DecimalNumber.h"

#import "NumberValue.h"
#import "Equation.h"
#import "Expression.h"
#import "NSNumberFormatter+DecimalNumber.h"

#if CUSTOM_DECIMALNUMBER
typedef NSUInteger DecimalDigitIndex;
typedef unsigned char Digit;

@interface DecimalNumber ()

{
    Digit *_digits;//two digits per char, do not use directly except in digitAtIndex: and setDigit:atIndex:
}

@property (nonatomic, strong) NSMutableData *digitData;//access directly only to change size
@property (nonatomic) DecimalDigitIndex lengthInDigits;

@property (nonatomic) DecimalDigitIndex decimalPointIndex;


@property (nonatomic) DecimalDigitIndex decimalPlaces;
@property (nonatomic) DecimalDigitIndex integerPlaces;
@property (nonatomic) BOOL notANumber;

@end
#else

@interface DecimalNumber () <NSCopying>

@property (nonatomic, strong) NSDecimalNumber *data;

@end
#endif

@implementation DecimalNumber

- (id)copyWithZone:(NSZone *)zone {
    return [self decimalCopy];
}

#pragma mark - Internal Storage
#if CUSTOM_DECIMALNUMBER
- (Digit *)calculateDigits {
    return (Digit *)[self.digitData mutableBytes];
}

- (NSMutableData *)digitData {
    if (!_digitData) {
        _digitData=[NSMutableData dataWithLength:1];
        _digits=[self calculateDigits];
    }
    return _digitData;
}

#define TWO_DIGITS_PER_BYTE 1

- (Digit)digitAtIndex:(DecimalDigitIndex)digitIndex {
    if (!_digits) {
        _digits = [self calculateDigits];
    }
    if (digitIndex>=self.lengthInDigits) {
        return 0;
    }
    Digit digit;
#if TWO_DIGITS_PER_BYTE
    Digit *pointerToDigit = _digits+(digitIndex/2);
    Digit twoDigits = *pointerToDigit;
    
    if (digitIndex%2) {//odd digit index, like 1
        //ones place
        digit = twoDigits%10;
    } else {
        //tens place
        digit = twoDigits/10;
    }
#else
    Digit *pointerToDigit = _digits+digitIndex;
    digit = *pointerToDigit;
#endif
    return digit;
}

- (void)setDigit:(Digit)digit atIndex:(DecimalDigitIndex)digitIndex {
    if (!_digits) {
        _digits = [self calculateDigits];
    }
    if (digitIndex>=self.lengthInDigits) {
        self.lengthInDigits=digitIndex+1;
        
        [self updateFromLengthInDigits];
    }
#if TWO_DIGITS_PER_BYTE
    Digit *pointerToDigit = _digits+(digitIndex/2);
    Digit twoDigits = *pointerToDigit;
    Digit newTwoDigits;
    if (digitIndex%2) {//odd
        //store in ones place
        Digit tensPlace = twoDigits/10;
        newTwoDigits = tensPlace*10 + digit;
    } else {
        //store in tens place
        Digit onesPlace = twoDigits%10;
        newTwoDigits = digit*10 + onesPlace;
    }
    *pointerToDigit=newTwoDigits;
#else
    Digit *pointerToDigit = _digits+digitIndex;
    *pointerToDigit = digit;
#endif
}

- (void)updateFromLengthInDigits {
    DecimalDigitIndex newLengthInMemory;
#if TWO_DIGITS_PER_BYTE
    newLengthInMemory = (self.lengthInDigits/2)+(self.lengthInDigits%2);
#else
    newLengthInMemory = self.lengthInDigits;
#endif
    [self.digitData setLength:newLengthInMemory];//may be reallocing with same size, once for tens place and once for ones
    _digits=[self calculateDigits];
}

- (void)insertZeros:(DecimalDigitIndex)numberOfZeros {//adds zeros to beginning
    DecimalDigitIndex startingLength = self.lengthInDigits;
    self.lengthInDigits+=numberOfZeros;
    [self updateFromLengthInDigits];
    self.decimalPointIndex+=numberOfZeros;
    DecimalDigitIndex index = startingLength - 1;
    for (DecimalDigitIndex n = 0; n<startingLength; n++) {
        Digit movingDigit = [self digitAtIndex:index];
        [self setDigit:movingDigit atIndex:index+numberOfZeros];
        index--;
    }
    for (DecimalDigitIndex zeroIndex = 0; zeroIndex<numberOfZeros; zeroIndex++) {
        [self setDigit:0 atIndex:zeroIndex];
    }
}

- (void)appendZeros:(DecimalDigitIndex)numberOfZeros {
    DecimalDigitIndex startingLength = self.lengthInDigits;
    self.lengthInDigits+=numberOfZeros;
    [self updateFromLengthInDigits];
    for (DecimalDigitIndex zeroIndex = startingLength; zeroIndex<self.lengthInDigits; zeroIndex++) {
        [self setDigit:0 atIndex:zeroIndex];
    }
}

- (void)insertDigit:(Digit)digit atIndex:(DecimalDigitIndex)digitIndex {
    if (digitIndex) {
        for (DecimalDigitIndex index = self.lengthInDigits-1; index>=digitIndex; index--) {
            Digit movingDigit = [self digitAtIndex:index];
            [self setDigit:movingDigit atIndex:index+1];
        }
    } else {
        DecimalDigitIndex startingLength = self.lengthInDigits;
        DecimalDigitIndex index = self.lengthInDigits-1;
        for (DecimalDigitIndex n = 0; n<startingLength; n++) {
            Digit movingDigit = [self digitAtIndex:index];
            [self setDigit:movingDigit atIndex:index+1];
            index--;
        }
    }
    [self setDigit:digit atIndex:digitIndex];
    if (self.decimalPointIndex>=digitIndex) {//greater than or equal to?
        self.decimalPointIndex++;
    }
}

- (void)insertFirstDigit:(Digit)firstDigit {
    DecimalDigitIndex startingLength = self.lengthInDigits;
    DecimalDigitIndex index = self.lengthInDigits-1;
    for (DecimalDigitIndex n = 0; n<startingLength; n++) {
        Digit movingDigit = [self digitAtIndex:index];
        [self setDigit:movingDigit atIndex:index+1];
        index--;
    }
    [self setDigit:firstDigit atIndex:0];
    self.decimalPointIndex++;
}

- (void)deleteFirstDigit {
    for (DecimalDigitIndex digitIndex = 1; digitIndex<self.lengthInDigits; digitIndex++) {
        Digit digit = [self digitAtIndex:digitIndex];
        [self setDigit:digit atIndex:digitIndex-1];
    }
    self.decimalPointIndex--;
    [self deleteLastDigit];
}

- (void)deleteLastDigit {
    self.lengthInDigits--;
    [self updateFromLengthInDigits];
    if (self.lengthInDigits<self.decimalPointIndex) {
        self.decimalPointIndex=self.lengthInDigits;
    }
}

- (void)deletePrecedingZeros {
    while (![self digitAtIndex:0]&&self.decimalPointIndex&&self.lengthInDigits>1) {
        [self deleteFirstDigit];
    }
    while (self.decimalPlaces && ![self digitAtIndex:self.lengthInDigits-1]&&self.lengthInDigits>1) {
        [self deleteLastDigit];
    }
}
#endif

#pragma mark - Permanent Storage



- (id)copy {
    return [self decimalCopy];
}

#define DECIMAL_NUMBER_DATA_KEY @"Key for storing data of decimal number"
#define DECIMAL_INDEX_KEY @"Key for storing decimal point index"
#define DECIMAL_LENGTH_KEY @"Key for length of decimal number"

#define DECIMAL_INFINITE @"Key for showing if decimal is infinite"
#define DECIMAL_NEGATIVE @"Key for negative decimalnumbers"
#define DECIMAL_NAN @"Key for not a number decimalnumbers"
#define DECIMAL_IMAGINARY @"Key for if number is imaginary"

#if CUSTOM_DECIMALNUMBER

- (id)initWithCoder:(NSCoder *)aDecoder {
    if (self=[self init]) {
        self.digitData=[[aDecoder decodeObjectForKey:DECIMAL_NUMBER_DATA_KEY] mutableCopy];
        self.decimalPointIndex=[aDecoder decodeIntegerForKey:DECIMAL_INDEX_KEY];
        self.lengthInDigits=[aDecoder decodeIntegerForKey:DECIMAL_LENGTH_KEY];
        self.infinite = [aDecoder decodeBoolForKey:DECIMAL_INFINITE];
        self.negative = [aDecoder decodeBoolForKey:DECIMAL_NEGATIVE];
        self.notANumber = [aDecoder decodeBoolForKey:DECIMAL_NAN];
        self.imaginary = [aDecoder decodeBoolForKey:DECIMAL_IMAGINARY];
       _digits=[self calculateDigits];
    }
    return self;
}

- (void)encodeWithCoder:(NSCoder *)aCoder {
    [aCoder encodeObject:self.digitData forKey:DECIMAL_NUMBER_DATA_KEY];
    [aCoder encodeInteger:self.decimalPointIndex forKey:DECIMAL_INDEX_KEY];
    [aCoder encodeInteger:self.lengthInDigits forKey:DECIMAL_LENGTH_KEY];
    
    [aCoder encodeBool:self.infinite forKey:DECIMAL_INFINITE];
    [aCoder encodeBool:self.negative forKey:DECIMAL_NEGATIVE];
    [aCoder encodeBool:self.notANumber forKey:DECIMAL_NAN];
    [aCoder encodeBool:self.isImaginary forKey:DECIMAL_IMAGINARY];
}

- (id)archiveCopy {
    return @{DECIMAL_NUMBER_DATA_KEY : self.digitData, DECIMAL_INDEX_KEY:[NSNumber numberWithInteger:self.decimalPointIndex], DECIMAL_LENGTH_KEY:[NSNumber numberWithInteger:self.lengthInDigits], DECIMAL_INFINITE:[NSNumber numberWithBool:self.infinite], DECIMAL_NEGATIVE:[NSNumber numberWithBool:self.negative], DECIMAL_NAN:[NSNumber numberWithBool:self.notANumber], DECIMAL_IMAGINARY:[NSNumber numberWithBool:self.isImaginary]};
}

+ (ExpressionType)objectForArchive:(id)archive {
    DecimalNumber *object = [[DecimalNumber alloc] init];
    object.digitData=[[archive objectForKey:DECIMAL_NUMBER_DATA_KEY] mutableCopy];
    object.decimalPointIndex=[[archive objectForKey:DECIMAL_INDEX_KEY] integerValue];
    object.lengthInDigits=[[archive objectForKey:DECIMAL_LENGTH_KEY] integerValue];
    
    object.infinite = [[archive objectForKey:DECIMAL_INFINITE] boolValue];
    object.negative = [[archive objectForKey:DECIMAL_NEGATIVE] boolValue];
    object.notANumber = [[archive objectForKey:DECIMAL_NAN] boolValue];
    object.imaginary = [[archive objectForKey:DECIMAL_IMAGINARY] boolValue];
    
    return object;
}
#else

- (id)initWithCoder:(NSCoder *)aDecoder {
    if (self=[self init]) {
        self.data=[aDecoder decodeObjectForKey:DECIMAL_NUMBER_DATA_KEY];
        if (self.data.doubleValue==BACKWARDS_COMPATIBLE_NIL_VALUE) {
            self.data = [NSDecimalNumber notANumber];
        }
        self.infinite = [aDecoder decodeBoolForKey:DECIMAL_INFINITE];
        self.negative = [aDecoder decodeBoolForKey:DECIMAL_NEGATIVE];
        self.imaginary = [aDecoder decodeBoolForKey:DECIMAL_IMAGINARY];
    }
    return self;
}

- (void)encodeWithCoder:(NSCoder *)aCoder {
    [aCoder encodeObject:self.data forKey:DECIMAL_NUMBER_DATA_KEY];
    
    [aCoder encodeBool:self.infinite forKey:DECIMAL_INFINITE];
    [aCoder encodeBool:self.negative forKey:DECIMAL_NEGATIVE];
    [aCoder encodeBool:self.isImaginary forKey:DECIMAL_IMAGINARY];
}

- (id)archiveCopy {
    return @{DECIMAL_NUMBER_DATA_KEY : self.data, DECIMAL_INFINITE:[NSNumber numberWithBool:self.infinite], DECIMAL_NEGATIVE:[NSNumber numberWithBool:self.negative], DECIMAL_IMAGINARY:[NSNumber numberWithBool:self.isImaginary]};
}

+ (ExpressionType)objectForArchive:(id)archive {
    DecimalNumber *object = [[DecimalNumber alloc] init];
    object.data=[archive objectForKey:DECIMAL_NUMBER_DATA_KEY];
    object.infinite = [[archive objectForKey:DECIMAL_INFINITE] boolValue];
    object.negative = [[archive objectForKey:DECIMAL_NEGATIVE] boolValue];
    object.imaginary = [[archive objectForKey:DECIMAL_IMAGINARY] boolValue];
    
    return object;
}

#endif

#if CUSTOM_DECIMALNUMBER

#pragma mark - Creation and Retrieval

- (DecimalNumber *)decimalCopy {
    DecimalNumber *copy = [[DecimalNumber alloc] init];
    copy.lengthInDigits=self.lengthInDigits;
    [copy updateFromLengthInDigits];
    for (DecimalDigitIndex index = 0; index<self.lengthInDigits; index++) {
        [copy setDigit:[self digitAtIndex:index] atIndex:index];
    }
    copy.negative=self.negative;
    copy.decimalPointIndex=self.decimalPointIndex;
    copy.infinite=self.infinite;
    copy.notANumber=self.notANumber;
    copy.imaginary=self.isImaginary;
    return copy;
}

+ (unsigned long long)firstPlaceValueOfValueGreaterThan1:(unsigned long long)value {//input 235, output 100
    unsigned long long placeValue = 0;
    unsigned long long possiblePlaceValue = 1;
    while (!placeValue) {
        unsigned long long nextPossiblePlaceValue = possiblePlaceValue * 10;
        BOOL divides = value/nextPossiblePlaceValue;
        if (!divides) {
            placeValue=possiblePlaceValue;
        }
        possiblePlaceValue=nextPossiblePlaceValue;
    }
    return placeValue;
}

- (id)initWithDouble:(double)doubleValue {
    if (self=[self init]) {
        double decreasedValue = doubleValue;
        if (decreasedValue<0) {
            decreasedValue*=-1;
            self.negative=YES;
        }
        DecimalDigitIndex digitIndex = 0;
        double placeValue = [self.class firstPlaceValueOfValueGreaterThan1:decreasedValue];
        if (decreasedValue<1) {//example .2, .02
            double inverse = 1/decreasedValue;//example 5, 50
            placeValue = [self.class firstPlaceValueOfValueGreaterThan1:inverse];
            
        }
        double minDouble = pow(10, -100);
        while ((decreasedValue>minDouble)||(placeValue>=1)) {
            //build digits
            Digit digit = decreasedValue/placeValue;
            decreasedValue-=(digit*placeValue);
            [self setDigit:digit atIndex:digitIndex];
            digitIndex++;
            if (placeValue>=1) {
                self.decimalPointIndex=digitIndex;
            }
            placeValue/=10;
        }
    }
    return self;
}

- (id)initWithInt:(long long)intValue {
    if (self=[self init]) {
        long long decreasedValue = intValue;
        if (decreasedValue<0) {
            decreasedValue*=-1;
            self.negative=YES;
        }
        DecimalDigitIndex digitIndex = 0;
        unsigned long long placeValue = [self.class firstPlaceValueOfValueGreaterThan1:decreasedValue];
        while (decreasedValue||(placeValue>=1)) {
            //build digits
            Digit digit = decreasedValue/placeValue;
            decreasedValue-=(digit*placeValue);
            [self setDigit:digit atIndex:digitIndex];
            digitIndex++;
            placeValue/=10;
        }
        self.decimalPointIndex=self.lengthInDigits;
    }
    return self;
}

- (id)init {
    if (self=[super init]) {
        self.lengthInDigits=1;
        self.negative=NO;
        self.decimalPointIndex=self.lengthInDigits;
    }
    return self;
}

- (id)initWithString:(NSString *)string {
    if (self=[self init]) {
        NSMutableString *mutableString = [NSMutableString stringWithString:string];
        DecimalDigitIndex digitIndex = 0;
        BOOL didInputDecimalPoint = NO;
        while (mutableString.length) {
            NSString *character = [mutableString substringWithRange:NSMakeRange(0, 1)];
            signed char digit = -1;
            if ([character isEqualToString:@"0"]) {
                digit=0;
            } else if ([character isEqualToString:@"1"]) {
                digit=1;
            } else if ([character isEqualToString:@"2"]) {
                digit = 2;
            } else if ([character isEqualToString:@"3"]) {
                digit=3;
            } else if ([character isEqualToString:@"4"]) {
                digit=4;
            } else if ([character isEqualToString:@"5"]) {
                digit = 5;
            } else if ([character isEqualToString:@"6"]) {
                digit=6;
            } else if ([character isEqualToString:@"7"]) {
                digit=7;
            } else if ([character isEqualToString:@"8"]) {
                digit = 8;
            } else if ([character isEqualToString:@"9"]) {
                digit=9;
            } else if ([character isEqualToString:@"-"]) {
                self.negative=!self.negative;
            } else if ([character isEqualToString:DECIMAL_POINT]) {
                self.decimalPointIndex=digitIndex;
                didInputDecimalPoint=YES;
            } else if ([character isEqualToString:@"i"]) {
                self.imaginary=!self.isImaginary;
            } else if ([character isEqualToString:INFINITY_SYMBOL]) {
                self.infinite=YES;
            } else {
                self.notANumber=YES;
            }
            if (digit>=0) {
                [self setDigit:(Digit)digit atIndex:digitIndex];
                digitIndex++;
            }
            [mutableString deleteCharactersInRange:NSMakeRange(0, 1)];
        }
        if (!didInputDecimalPoint) {
            self.decimalPointIndex=self.lengthInDigits;
        }
    }
    return self;
}

- (long long)intValue {
    DecimalDigitIndex digitsInInt = self.decimalPointIndex;
    unsigned long long firstPlaceValue = 1;
    for (DecimalDigitIndex power = 1; power<digitsInInt; power++) {
        firstPlaceValue*=10;
    }
    long long returnValue = 0;
    DecimalDigitIndex digitIndex = 0;
    unsigned long long placeValue = firstPlaceValue;
    while (placeValue>=1) {
        signed char digit = [self digitAtIndex:digitIndex];
        digitIndex++;
        unsigned long long valueForDigit = placeValue*digit;
        returnValue+=valueForDigit;
        placeValue/=10;
    }
    if (self.negative) {
        returnValue*=-1;
    }
    return returnValue;
}

- (double)doubleValue {
    DecimalDigitIndex digitsInInt = self.decimalPointIndex;
    BOOL decimalPointIsZero = !digitsInInt;
    unsigned long long firstPlaceValue = 1;
    for (DecimalDigitIndex power = 1; power<digitsInInt; power++) {
        firstPlaceValue*=10;
    }
    double returnValue = 0;
    double placeValue = firstPlaceValue;
    for (DecimalDigitIndex digitIndex = 0; digitIndex<self.lengthInDigits; digitIndex++) {
        signed char digit = [self digitAtIndex:digitIndex];
        double valueForDigit = placeValue*digit;
        returnValue+=valueForDigit;
        placeValue/=10;
    }
    if (self.negative) {
        returnValue*=-1;
    }
    if (decimalPointIsZero) {
        returnValue/=10;
    }
    return returnValue;
}

+ (DecimalNumber *)decimalNumberWithString:(NSString *)string {
    return [[self alloc] initWithString:string];
}

+ (DecimalNumber *)nsDecimalNumber:(NSDecimalNumber *)decimalNumber {
    return [[self alloc] initWithString:[decimalNumber description]];
}

#endif

+ (DecimalNumber *)number:(double)value {
    return [[self alloc] initWithDouble:value];
}

+ (DecimalNumber *)imaginaryNumber:(double)value {
    DecimalNumber *real = [self number:value];
    real.imaginary=YES;
    return real;
}

+ (DecimalNumber *)integer:(long long)value {
    return [(DecimalNumber *)[self alloc] initWithInt:value];
}

#pragma mark - Display

#if CUSTOM_DECIMALNUMBER
- (NSString *)stringValue {
    if (self.infinite) {
        NSLog(@"it's infinite");
        return INFINITY_SYMBOL;
    } else if (self.notANumber) {
        return @"NaN";
    }
    
    NSMutableString *string = [NSMutableString string];
    
    if (self.negative) {
        [string appendString:@"-"];
    }
    
    for (DecimalDigitIndex digitIndex=0; digitIndex<self.lengthInDigits; digitIndex++) {
        if (digitIndex==self.decimalPointIndex) {
            [string appendString:DECIMAL_POINT];
        }
        Digit digit = [self digitAtIndex:digitIndex];
        int digitInt = digit;
        NSString *digitDisplay = [NSString stringWithFormat:@"%d", digitInt];
        [string appendString:digitDisplay];
    }
    if ([string hasSuffix:DECIMAL_POINT]) {
        [string deleteCharactersInRange:NSMakeRange(string.length-1, 1)];
    }
    if (self.isImaginary) {
        [string appendString:@"i"];
    }
    
    return [string copy];
}

- (NSString *)allDigits {
    NSMutableString *string = [NSMutableString string];
    for (DecimalDigitIndex digitIndex=0; digitIndex<self.lengthInDigits; digitIndex++) {
        if (digitIndex==self.decimalPointIndex) {
            [string appendString:DECIMAL_POINT];
        }
        Digit digit = [self digitAtIndex:digitIndex];
        int digitInt = digit;
        NSString *digitDisplay = [NSString stringWithFormat:@"%d", digitInt];
        [string appendString:digitDisplay];
    }
    if ([string hasSuffix:DECIMAL_POINT]) {
        [string deleteCharactersInRange:NSMakeRange(string.length-1, 1)];
    }
    return [string copy];
}

#endif

- (NSString *)description {
    return [self stringValue];
}

- (NSString *)display {
    return [NSNumberFormatter stringFromDecimal:self];
}

- (NSString *)displayWithSigFigs:(BOOL)sigFigs {
    return [NSNumberFormatter stringFromDecimal:self withSigFigs:sigFigs];
}

#pragma mark - Comparing

#if CUSTOM_DECIMALNUMBER

- (NSComparisonResult)compare:(DecimalNumber *)other {
    if ([self numericallyEqualTo:other]) {
        return NSOrderedSame;
    } else if ([self isLessThan:other]) {
        return NSOrderedAscending;
    } else {
        return NSOrderedDescending;
    }
}

- (BOOL)isInteger {
    for (DecimalDigitIndex index = self.decimalPointIndex; index<self.lengthInDigits; index++) {
        if ([self digitAtIndex:index]) {
            return NO;
        }
    }
    return YES;
}

- (BOOL)isEqualTo:(DecimalNumber *)other {
    if (![other isKindOfClass:self.class]) {
        return NO;
    }
    DecimalNumber *first = [self decimalCopy];
    DecimalNumber *second = [other decimalCopy];
    [self.class equalize:first and:second];
    BOOL sameInfinite = first.infinite==second.infinite;
    if (!sameInfinite) {
        return NO;
    }
    BOOL sameLength = first.lengthInDigits==second.lengthInDigits;
    if (!sameLength) return NO;
    BOOL sameSign = first.negative==second.negative;
    if (!sameSign) return NO;
    BOOL sameDecimalIndex = first.decimalPointIndex==second.decimalPointIndex;
    if (!sameDecimalIndex) return NO;
    for (DecimalDigitIndex digitIndex=0; digitIndex<first.lengthInDigits; digitIndex++) {
        Digit digit = [first digitAtIndex:digitIndex];
        Digit otherDigit = [second digitAtIndex:digitIndex];
        BOOL sameDigit = digit==otherDigit;
        if (!sameDigit) return NO;
    }
    return YES;
}

- (DecimalDigitIndex)firstNonZeroDigitIndex {
    for (DecimalDigitIndex digitIndex = 0; digitIndex<self.lengthInDigits; digitIndex++) {
        Digit digit = [self digitAtIndex:digitIndex];
        if (digit) {
            return digitIndex;
        }
    }
    return self.lengthInDigits;
}

- (BOOL)isGreaterThan:(DecimalNumber *)other {
    if (other.negative&&(!self.negative)) {
        return YES;
    }
    if (self.negative&&(!other.negative)) {
        return NO;
    }
    if (self.infinite&&(!other.infinite)) {
        return YES;
    }
    if (other.infinite&&(!self.infinite)) {
        return NO;
    }
    BOOL opposite = self.negative&&other.negative;
    DecimalNumber *first = [self decimalCopy];
    DecimalNumber *second = [other decimalCopy];
    [self.class equalize:first and:second];
    
    DecimalDigitIndex firstNonZeroDigitIndex = [first firstNonZeroDigitIndex];
    DecimalDigitIndex secondNonZeroDigitIndex = [second firstNonZeroDigitIndex];
    
    BOOL amLargerNumber = secondNonZeroDigitIndex>firstNonZeroDigitIndex;//Self has a number before other
    if (secondNonZeroDigitIndex==firstNonZeroDigitIndex) {
        Digit firstDigit=0;
        Digit secondDigit = 0;
        while (firstDigit==secondDigit) {
            firstDigit = [first digitAtIndex:firstNonZeroDigitIndex];
            secondDigit = [second digitAtIndex:secondNonZeroDigitIndex];
            firstNonZeroDigitIndex++;
            secondNonZeroDigitIndex++;
            if (firstNonZeroDigitIndex>=first.lengthInDigits) {
                break;
            }
        }
        amLargerNumber = firstDigit>secondDigit;//same place value, self larger value in place
    }
    if (opposite) {
        amLargerNumber=!amLargerNumber;
    }
    return amLargerNumber;
}

- (BOOL)isLessThan:(DecimalNumber *)other {
    if (other.negative&&(!self.negative)) {
        return NO;
    }
    if (self.negative&&(!other.negative)) {
        return YES;
    }
    if (self.infinite&&(!other.infinite)) {
        return NO;
    }
    if (other.infinite&&(!self.infinite)) {
        return YES;
    }
    BOOL opposite = self.negative&&other.negative;
    DecimalNumber *first = [self decimalCopy];
    DecimalNumber *second = [other decimalCopy];
    [first deletePrecedingZeros];
    [second deletePrecedingZeros];
    
    BOOL amSmallerNumber = second.decimalPointIndex>first.decimalPointIndex;//232>95
    if (second.decimalPointIndex!=first.decimalPointIndex) {
        if (opposite) {
            amSmallerNumber=(!amSmallerNumber);
        }
        return amSmallerNumber;
    }
    
    DecimalDigitIndex firstDigitIndex = 0;
    DecimalDigitIndex secondDigitIndex = 0;
    
    if (!second.decimalPointIndex && !first.decimalPointIndex) {//both at zero, may have many decimal places like .00004 and .002
        firstDigitIndex = [first firstNonZeroDigitIndex];
        secondDigitIndex = [second firstNonZeroDigitIndex];
        amSmallerNumber = firstDigitIndex>secondDigitIndex;
        if (firstDigitIndex!=secondDigitIndex) {
            if (opposite) {
                amSmallerNumber = (!amSmallerNumber);
            }
            return amSmallerNumber;
        }
    }
    //now firstDigitIndex and secondDigitIndex are the same, so just use digitIndex
    DecimalDigitIndex digitIndex = firstDigitIndex;//either zero if greater than one or nonzero if less than one

    Digit firstDigit = 0;
    Digit secondDigit = 0;
    while (firstDigit==secondDigit) {
        firstDigit = [first digitAtIndex:digitIndex];
        secondDigit = [second digitAtIndex:digitIndex];
        digitIndex++;
        
        if (firstDigit==secondDigit) {//still the same at what may be the end of either number
            if (digitIndex==first.lengthInDigits) {//reached end of first, second may be bigger
                if (digitIndex==second.lengthInDigits) {//reached end of both, must be equal
                    return NO;
                } else {
                    return YES;//first is less than second because second has more digits
                }
            } else if (digitIndex==second.lengthInDigits) {//reached end of second, but not of first. First cannot be smaller
                return NO;
            }
        }
        
    }
    amSmallerNumber = firstDigit<secondDigit;//same place value, self smaller value in place
    
    if (opposite) {
        amSmallerNumber=!amSmallerNumber;
    }
    return amSmallerNumber;
}

- (BOOL)isNotANumber {
    return self.notANumber;
}

+ (DecimalNumber *)numberNotANumber {
    static DecimalNumber *number;
    if (!number) {
        number = [[DecimalNumber alloc] initWithDouble:nan("")];
        number.notANumber=YES;
    }
    return number;
}

+ (void)equalize:(DecimalNumber *)first and:(DecimalNumber *)second {//pads with zeros
    if (first.infinite||second.infinite) {
        return;
    }
    if (first.decimalPointIndex<=second.decimalPointIndex) {//"or equal to" in order to have extra digit available for carry over
        [first insertZeros:second.decimalPointIndex - first.decimalPointIndex + 1];
    }
    if (second.decimalPointIndex<first.decimalPointIndex) {//not "or equal to" because already did that, just matching the zero
        [second insertZeros:first.decimalPointIndex - second.decimalPointIndex];
    }
    //now decimal points are lined up
    if (first.lengthInDigits<second.lengthInDigits) {
        [first appendZeros:second.lengthInDigits - first.lengthInDigits];
    }
    if (second.lengthInDigits<first.lengthInDigits) {
        [second appendZeros:first.lengthInDigits - second.lengthInDigits];
    }
}

+ (DecimalNumber *)empty {
    DecimalNumber *zero = [self zero];
    zero.lengthInDigits=0;
    zero.decimalPointIndex=0;
    return zero;
}

#pragma mark - Simple Operations

- (DecimalNumber *)decimalNumberByAddingDecimalNumber:(DecimalNumber *)decimalNumber {
    if (self.infinite||decimalNumber.infinite) {
        return [DecimalNumber infinity];
    }
    if (decimalNumber.isImaginary!=self.isImaginary) {
        abort();//shouldn't be adding them
    }
    
    BOOL makeSumNegative = NO;
    if (self.negative) {
        if (decimalNumber.negative) {
            makeSumNegative=YES;
        } else {
            DecimalNumber *first = [self decimalCopy];
            first.negative=NO;
            return [decimalNumber decimalNumberBySubtractingDecimalNumber:first];
        }
    } else {
        if (decimalNumber.negative) {
            DecimalNumber *second = [decimalNumber decimalCopy];
            second.negative=NO;
            return [self decimalNumberBySubtractingDecimalNumber:second];
        }
    }
    //now everything is lined up and ready for adding
    DecimalNumber *sum = [[DecimalNumber alloc] init];
    sum.lengthInDigits=0;
    sum.decimalPointIndex=0;
    DecimalNumber *sumReversed = [DecimalNumber empty];
    DecimalDigitIndex firstDigitIndex;
    DecimalDigitIndex secondDigitIndex;
    if (decimalNumber.decimalPlaces<self.decimalPlaces) {//example: self=5.337, decimaNumber=2735.2
        firstDigitIndex=self.lengthInDigits-1;
        secondDigitIndex=firstDigitIndex-self.integerPlaces+decimalNumber.integerPlaces;
    } else {
        secondDigitIndex=decimalNumber.lengthInDigits-1;
        firstDigitIndex=secondDigitIndex-decimalNumber.integerPlaces+self.integerPlaces;
    }
    Digit carryOver = 0;
    
    Digit firstDigit = [self digitAtIndex:firstDigitIndex];
    Digit secondDigit = [decimalNumber digitAtIndex:secondDigitIndex];
    while (YES) {//keep going until break
        
        Digit sumTotal = firstDigit+secondDigit+carryOver;
        Digit sumDigit = sumTotal%10;
        [sumReversed setDigit:sumDigit atIndex:sumReversed.lengthInDigits];
        carryOver = sumTotal/10;
        if (!firstDigitIndex) {
            if (!secondDigitIndex) {
                if (carryOver) {
                    [sumReversed setDigit:carryOver atIndex:sumReversed.lengthInDigits];
                }
                break;
            }
            secondDigitIndex--;
            firstDigit=0;
            secondDigit=[decimalNumber digitAtIndex:secondDigitIndex];
        } else if (!secondDigitIndex) {
            firstDigitIndex--;
            secondDigit=0;
            firstDigit = [self digitAtIndex:firstDigitIndex];
        } else {
            firstDigitIndex--;
            secondDigitIndex--;
            firstDigit = [self digitAtIndex:firstDigitIndex];
            secondDigit = [decimalNumber digitAtIndex:secondDigitIndex];
        }
    }
    
    //now get sum from reversed sum
    DecimalDigitIndex indexOfMovingDigit = sumReversed.lengthInDigits;
    sum.lengthInDigits=sumReversed.lengthInDigits;
    [sum updateFromLengthInDigits];
    for (DecimalDigitIndex index = 0; index<sumReversed.lengthInDigits; index++) {
        indexOfMovingDigit--;
        Digit digit = [sumReversed digitAtIndex:indexOfMovingDigit];
        [sum setDigit:digit atIndex:sum.lengthInDigits];
    }
    
    if (decimalNumber.decimalPlaces<self.decimalPlaces) {//example: self=5.337, decimaNumber=2735.2
        //want 3 decimal places
        sum.decimalPlaces = self.decimalPlaces;
    } else {
        sum.decimalPlaces = decimalNumber.decimalPlaces;
    }
    sum.negative=makeSumNegative;
    sum.imaginary=self.isImaginary;
    [sum deletePrecedingZeros];
    
    return sum;
}

- (DecimalNumber *)decimalNumberBySubtractingDecimalNumber:(DecimalNumber *)decimalNumber {
    if (self.infinite||decimalNumber.infinite) {
        return [DecimalNumber infinity];
    }
    if (self.isImaginary!=decimalNumber.isImaginary) {
        abort();
    }
    
    if (self.negative) {//negative minus something
        if (decimalNumber.negative) {//negative minus negative
            DecimalNumber *first = [self decimalCopy];
            DecimalNumber *second = [decimalNumber decimalCopy];
            second.negative=NO;
            first.negative=NO;
            return [second decimalNumberBySubtractingDecimalNumber:first];
        } else {//negative minus positive
            DecimalNumber *second = [decimalNumber decimalCopy];
            second.negative=YES;
            return [self decimalNumberByAddingDecimalNumber:second];//adding can deal with negative plus negative
        }
    } else {//positive minus something
        if (decimalNumber.negative) {//positive minus negative
            DecimalNumber *second = [decimalNumber decimalCopy];
            second.negative=NO;
            return [self decimalNumberByAddingDecimalNumber:second];//positive plus positive
        }
    }
    DecimalNumber *first = [self decimalCopy];
    DecimalNumber *second = [decimalNumber decimalCopy];
    [self.class equalize:first and:second];
    //now everything is lined up and ready for subtracting
    
    BOOL makeNegative = NO;
    if ([second isGreaterThan:first]) {//if bottom number is bigger, flip and make negative
        makeNegative=YES;
        DecimalNumber *placeholder = second;
        second=first;
        first=placeholder;
    }
    DecimalNumber *difference = [[DecimalNumber alloc] init];
    
    //do subtraction here
    DecimalDigitIndex digitIndex = first.lengthInDigits-1;
    BOOL needsOne = NO;
    for (DecimalDigitIndex index=0; index<first.lengthInDigits; index++) {//iterating purposes only
        Digit firstDigit = [first digitAtIndex:digitIndex];
        Digit secondDigit = [second digitAtIndex:digitIndex];
        if (needsOne&&(!firstDigit)) {//carry over from zero
            firstDigit=9;
        } else {
            if (needsOne) {//needed one in previous column, have to remove it here
                firstDigit--;
            }
            needsOne = secondDigit>firstDigit;//if bottom is greater than top, carry over one
            if (needsOne) {
                firstDigit+=10;
            }
        }
        Digit sumDigit = firstDigit-secondDigit;
        [difference setDigit:sumDigit atIndex:digitIndex];
        digitIndex--;
    }
    
    difference.decimalPointIndex=first.decimalPointIndex;
    difference.negative=makeNegative;
    difference.imaginary=first.imaginary;//actually shouldn't be adding at all
    
    [difference deletePrecedingZeros];
    return difference;
}

- (DecimalDigitIndex)decimalPlaces {
    return self.lengthInDigits-self.decimalPointIndex;//in 34.565 , do 5 - 2 to get 3
}

- (DecimalDigitIndex)integerPlaces {
    return self.decimalPointIndex;
}

- (void)setDecimalPlaces:(DecimalDigitIndex)decimalPlaces {
    while (self.decimalPlaces<decimalPlaces) {//less decimal places than I want
        if (!self.decimalPointIndex) {
            [self insertDigit:0 atIndex:0];
        }
        self.decimalPointIndex--;//make more
    }
    while (self.decimalPlaces>decimalPlaces) {
        self.decimalPointIndex++;//make less
    }
}

- (DecimalNumber *)decimalNumberByMultiplyingByDecimalNumber:(DecimalNumber *)decimalNumber {
    if (self.infinite||decimalNumber.infinite) {
        return [DecimalNumber infinity];
    }
    if ([self numericallyEqualTo:[DecimalNumber one]]) {
        return [decimalNumber copy];
    }
    if ([decimalNumber numericallyEqualTo:[DecimalNumber one]]) {
        return [self copy];
    }
    
    DecimalNumber *product = [[DecimalNumber alloc] init];
    
    NSMutableSet *partialSums = [[NSMutableSet alloc] initWithCapacity:decimalNumber.lengthInDigits];
    
    
    DecimalDigitIndex topDigitIndex = self.lengthInDigits-1;
    for (DecimalDigitIndex index = 0; index<self.lengthInDigits; index++) {
        Digit topDigit = [self digitAtIndex:topDigitIndex];
        
        DecimalNumber *partialSum = [[DecimalNumber alloc] init];
        partialSum.lengthInDigits=0;
        partialSum.decimalPointIndex=0;
        
        [partialSum insertZeros:index];
        
        Digit carryOver = 0;
        
        DecimalDigitIndex bottomDigitIndex = decimalNumber.lengthInDigits-1;
        for (DecimalDigitIndex bottomIndex = 0; bottomIndex<decimalNumber.lengthInDigits; bottomIndex++) {
            Digit bottomDigit = [decimalNumber digitAtIndex:bottomDigitIndex];
            
            Digit multiply = (topDigit * bottomDigit) + carryOver;
            Digit digitToPutInSum = multiply%10;
            carryOver = multiply/10;
            [partialSum insertFirstDigit:digitToPutInSum];
            
            bottomDigitIndex--;
        }
        
        if (carryOver) {
            [partialSum insertFirstDigit:carryOver];
        }
        
        [partialSums addObject:partialSum];
        
        topDigitIndex--;
    }
    
    for (DecimalNumber *partialSum in partialSums) {
        product = [product decimalNumberByAddingDecimalNumber:partialSum];
    }
    
    while (product.decimalPlaces) {
        [product deleteLastDigit];
    }
    
    if (!product.decimalPointIndex) {
        product = [DecimalNumber zero];
    }
    
    product.decimalPlaces=self.decimalPlaces+decimalNumber.decimalPlaces;
    [product deletePrecedingZeros];//also deletes trailing zeros
    product.imaginary = (self.isImaginary!=decimalNumber.isImaginary);
    product.negative = (self.negative != decimalNumber.negative);
    if (self.isImaginary&&decimalNumber.isImaginary) {
        product.negative=(!product.negative);
    }
    
    return product;
}

- (Digit)simpleDivide:(DecimalNumber *)decimalNumber {
    DecimalNumber *sum = decimalNumber;
    Digit timesAdded = 1;
    while ([sum isLessThan:self]) {
        timesAdded++;
        sum=[sum decimalNumberByAddingDecimalNumber:decimalNumber];
    }
    if ([sum numericallyEqualTo:self]) {
        timesAdded++;
    }
    
    if (timesAdded) timesAdded--;
    return timesAdded;
}

- (DecimalNumber *)simpleMultiply:(Digit)digit {
    DecimalNumber *multiply = [[DecimalNumber alloc] init];
    for (Digit n=0; n<digit; n++) {
        multiply = [multiply decimalNumberByAddingDecimalNumber:self];
    }
    return multiply;
}

- (BOOL)numericallyEqualTo:(DecimalNumber *)number {
    if (self.infinite!=number.infinite) {
        return NO;
    }
    BOOL imaginarySame = self.isImaginary == number.isImaginary;
    BOOL greater = [self isGreaterThan:number];
    BOOL less = [self isLessThan:number];
    return imaginarySame && !greater && !less;
}

- (BOOL)isZero {
    BOOL stillNoValues = YES;
    for (DecimalDigitIndex digitIndex=0; digitIndex<self.lengthInDigits; digitIndex++) {
        Digit digit = [self digitAtIndex:digitIndex];
        stillNoValues = stillNoValues && (!digit);
    }
    return stillNoValues;
}

#define MAX_DIGITS_IN_DIVIDE 100

- (DecimalNumber *)decimalNumberByDividingByDecimalNumber:(DecimalNumber *)decimalNumber {
    if (self.infinite) {
        if (!decimalNumber.infinite) {
            return [DecimalNumber infinity];
        }
    } else if (decimalNumber.infinite) {//divide by zero gives infinity
        return [[DecimalNumber alloc] init];
    }
    if ([decimalNumber isZero]) {//divide by zero!
        return [DecimalNumber infinity];
    }
    DecimalDigitIndex finalDecimalPointIndex=self.decimalPointIndex+decimalNumber.decimalPlaces;
    BOOL shouldBeNegative = self.negative;
    BOOL otherShouldBeNegative = decimalNumber.negative;
    self.negative=NO;
    decimalNumber.negative=NO;
    DecimalDigitIndex myDecimalPointIndex=self.decimalPointIndex;
    DecimalDigitIndex otherDecimalPointIndex = decimalNumber.decimalPointIndex;
    self.decimalPointIndex=self.lengthInDigits;
    decimalNumber.decimalPointIndex=decimalNumber.lengthInDigits;
    
    DecimalNumber *quotient = [[DecimalNumber alloc] init];
    quotient.decimalPointIndex=0;
    quotient.lengthInDigits=0;
    
    DecimalNumber *remainder = [[DecimalNumber alloc] init];
    
    DecimalDigitIndex digitIndex = 0;
    while ((digitIndex<self.lengthInDigits || ![remainder isZero]) && digitIndex<(MAX_DIGITS_IN_DIVIDE+finalDecimalPointIndex)) {
        Digit dividendDigit = [self digitAtIndex:digitIndex];
        
        [remainder setDigit:dividendDigit atIndex:remainder.lengthInDigits];//add digit to end
        remainder.decimalPlaces=0;
        
        Digit divideDigit = [remainder simpleDivide:decimalNumber];
        
        [quotient setDigit:divideDigit atIndex:quotient.lengthInDigits];
        DecimalNumber *multiply = [decimalNumber simpleMultiply:divideDigit];
        remainder = [remainder decimalNumberBySubtractingDecimalNumber:multiply];
        
        digitIndex++;
    }
    
    self.negative=shouldBeNegative;
    decimalNumber.negative=otherShouldBeNegative;
    
    quotient.negative=self.negative!=decimalNumber.negative;
    if (self.isImaginary) {
        if (!decimalNumber.isImaginary) {//if both imaginary, cancel out
            quotient.imaginary=YES;//if only imaginary on top, leave it there
        }
    } else if (decimalNumber.imaginary) {//multiply by complex conjugate
        quotient.imaginary=YES;
        quotient.negative=(!quotient.negative);
    }
    
    self.decimalPointIndex=myDecimalPointIndex;
    decimalNumber.decimalPointIndex=otherDecimalPointIndex;
    
    quotient.decimalPointIndex=finalDecimalPointIndex;
    [quotient deletePrecedingZeros];
    
    return quotient;
}

- (void)addOne {
    if (!self.decimalPointIndex) {
        [self insertFirstDigit:1];
    } else {
        DecimalDigitIndex indexToChange = self.decimalPointIndex-1;
        Digit digit = [self digitAtIndex:indexToChange];
        while (digit==9) {
            if (indexToChange==0) {
                [self insertFirstDigit:1];
                return;
            } else {
                [self setDigit:0 atIndex:indexToChange];
                indexToChange--;
                digit = [self digitAtIndex:indexToChange];
            }
            
        }
        [self setDigit:digit+1 atIndex:indexToChange];
    }
}

#endif

#pragma mark - Constants
//constants are static because they don't change and take a while to calculate

+ (DecimalNumber *)infinity {
    static DecimalNumber *infinity;
    if (!infinity) {
        infinity = [[DecimalNumber alloc] initWithDouble:nan("infinity")];
        infinity.infinite=YES;
    }
    return infinity;
}

+ (DecimalNumber *)one {
    static DecimalNumber *one;
    if (!one) one = [[DecimalNumber alloc] initWithInt:1];
    return one; //does not work with statics
}

+ (DecimalNumber *)i {
    static DecimalNumber *i;
    if (!i) {
        i = [[DecimalNumber one] decimalCopy];//must copy!
        i.imaginary=YES;
    }
    return i;
}

+ (DecimalNumber *)negativeI {
    static DecimalNumber *negativeI;
    if (!negativeI) {
        negativeI = [[DecimalNumber negativeOne] decimalCopy];
        negativeI.imaginary=YES;
    }
    return negativeI;
}

+ (DecimalNumber *)oneHundred {
    static DecimalNumber *oneHundred;
    if (!oneHundred) {
        oneHundred=[[DecimalNumber alloc] initWithInt:100];
    }
    return oneHundred;
}

+ (DecimalNumber *)oneHalf {
    static DecimalNumber *oneHalf;
    if (!oneHalf) {oneHalf = [[DecimalNumber alloc] initWithString:@".5"]; oneHalf.significantFigures=NSUIntegerMax;}
    return oneHalf;
}

+ (DecimalNumber *)zero {
    static DecimalNumber *zero;
    if (!zero) zero = [[DecimalNumber alloc] init];
    return zero;
}

+ (DecimalNumber *)imaginaryZero {
    static DecimalNumber *imaginaryZero;
    if (!imaginaryZero) {
        imaginaryZero = [[self zero] decimalCopy]; //copy
        imaginaryZero.imaginary=YES;
    }
    return imaginaryZero;
}

+ (DecimalNumber *)e {
    static DecimalNumber *e;
    if (!e) {
        e = [[DecimalNumber alloc] initWithString:@"2.71828182845904523536028747135266249"];
        e.significantFigures=NSUIntegerMax;
    }
    
    return e;
}

+ (DecimalNumber *)pi {
    static DecimalNumber *pi;
    if (!pi) {
        pi = [[DecimalNumber alloc] initWithString:@"3.14159265358979323846264338327950288"];
        pi.significantFigures=NSUIntegerMax;
    }
    
    return pi;
}

+ (DecimalNumber *)two {
    static DecimalNumber *two;
    if (!two) two = [[DecimalNumber alloc] initWithInt:2];
    return two;
}

+ (DecimalNumber *)twoPi {
    static DecimalNumber *twoPi;
    if (!twoPi) {
        twoPi = [[DecimalNumber pi] decimalNumberByMultiplyingByDecimalNumber:[DecimalNumber two]];
    }
    return twoPi;
}

+ (DecimalNumber *)negativeOne {
    static DecimalNumber *negativeOne;
    if (!negativeOne) {
        negativeOne = [[DecimalNumber alloc] initWithInt:-1];
    }
    return negativeOne;
}

#pragma mark - Advanced Functions

- (DecimalNumber *)convertFromDegreesToRadians {
    DecimalNumber *conversion = [NumberAngle conversionDegreesToRadians];
    DecimalNumber *converted = [self decimalNumberByMultiplyingBy:conversion];
    converted.significantFigures=self.significantFigures;
    return converted;
}

#if CUSTOM_DECIMALNUMBER

- (DecimalNumber *)toIntegerPower:(long long int)integerPower {
    BOOL negative = NO;
    if (integerPower<0) {
        negative=YES;
        integerPower*=-1;
    }
    DecimalNumber *final = [DecimalNumber one];
    if ([self doubleValue]) {
        for (int n=0; n<integerPower; n++) {
            final=[final decimalNumberByMultiplyingByDecimalNumber:self];
        }
        if (negative) {
            final=[[DecimalNumber one] decimalNumberByDividingByDecimalNumber:final];
        }
    } else{
        final=[DecimalNumber zero];
    }
    return final;
}

+ (DecimalNumber *)tenToPower:(DecimalDigitIndex)powerInt {
    DecimalNumber *power = [DecimalNumber one];
    [power appendZeros:powerInt];
    power.decimalPlaces=0;
    return power;
}

#endif

#define MAX_POWER_DENOMINATOR 10

- (DecimalNumber *)toPower:(DecimalNumber *)power {
    
    if ([self isEqualTo:[DecimalNumber e]]) {
        return [power eToPower];
    }
    if ([self isZero]) {
        return [DecimalNumber zero];
    }
    if ([power isInteger]) {
        return [self toIntegerPower:(NSInteger)[power intValue]];
    }
    DecimalNumber *root = [[DecimalNumber one] decimalNumberByDividingBy:power];
    if ([root isInteger]) {
        return [self integerRoot:root];
    }
    static DecimalNumber *one;
    if (!one)one=[DecimalNumber one];
    DecimalNumber *denominator = one;
    int denominatorInt = 0;
    DecimalNumber *numerator;
    
    while (!numerator) {
        denominator = [denominator decimalNumberByAdding:one];
        denominatorInt++;
        numerator = [denominator decimalNumberByMultiplyingByDecimalNumber:power];
        
        if (![numerator isInteger]) {
            numerator=nil;
        }
        if (denominatorInt>MAX_POWER_DENOMINATOR) {
            return [[DecimalNumber alloc] initWithDouble:pow([self doubleValue], [power doubleValue])];
        }
    }
    DecimalNumber *toPower = [self toIntegerPower:[numerator intValue]];
    DecimalNumber *answer = [toPower integerRoot:denominator];
    
    return answer;
}

- (DecimalNumber *)factorial {
    static NSMutableDictionary *storedFactorials = nil;
    if (!storedFactorials) {
        storedFactorials = [[NSMutableDictionary alloc] init];
    }
    for (DecimalNumber *key in storedFactorials) {
        if ([self isEqualTo:key]) {
            DecimalNumber *factorial = [storedFactorials objectForKey:key];
            if (factorial) {//it might be nil
                return factorial;
            }
        }
    }
    
    static DecimalNumber *one;
    if (!one) one=[DecimalNumber one];
    DecimalNumber *toMultiply = [DecimalNumber two];
    DecimalNumber *factorial = one;
    while (![self isLessThan:toMultiply]) {//self is greater than or equal to toMultiply
        factorial = [factorial decimalNumberByMultiplyingByDecimalNumber:toMultiply];
        
        toMultiply = [toMultiply decimalNumberByAdding:one];
    }
    [storedFactorials setObject:factorial forKey:self];
    factorial.significantFigures=self.significantFigures;
    return factorial;
}

- (DecimalNumber *)eToPower {//uses taylor series
    static NSMutableDictionary *storedPowers = nil;
    if (!storedPowers) {
        storedPowers = [[NSMutableDictionary alloc] init];
    }
    for (DecimalNumber *key in storedPowers) {
        if ([self isEqualTo:key]) {
            DecimalNumber *result = [storedPowers objectForKey:key];
            if (result) {
                return result;
            }
        }
    }
    
    DecimalNumber *sum = [DecimalNumber one];
    for (long long int power=1; power<=E_TAYLOR_POWER; power++) {
        DecimalNumber *powerNumber = [[DecimalNumber alloc] initWithInt:power];
        DecimalNumber *toPower = [self toIntegerPower:power];
        DecimalNumber *factorial = [powerNumber factorial];
        DecimalNumber *term = [toPower decimalNumberByDividingByDecimalNumber:factorial];
        sum = [sum decimalNumberByAddingDecimalNumber:term];
    }
    [storedPowers setObject:sum forKey:self];
    sum.significantFigures=self.significantFigures;
    return sum;
}

- (DecimalNumber *)naturalLog {//newton's method
    static NSMutableDictionary *storedLns = nil;
    if (!storedLns) {
        storedLns = [[NSMutableDictionary alloc] init];
    }
    for (DecimalNumber *key in storedLns) {
        if ([self isEqualTo:key]) {
            id result = [storedLns objectForKey:key];
            if (result) return result;
        }
    }
    
    //g-1+n/e^g=x
    if ([self numericallyEqualTo:[DecimalNumber e]]) {
        return [DecimalNumber one];
    }
    if (![self isZero]) {
        DecimalNumber *one = [DecimalNumber one];
        DecimalNumber *lowerGuess = [DecimalNumber zero];
        while ([[lowerGuess eToPower] isLessThan:self]) {
            lowerGuess=[lowerGuess decimalNumberByAddingDecimalNumber:one];
        }
        DecimalNumber *guess = lowerGuess;
        for (int n=0; n<=20; n++) {
            if (!guess.infinite) {
                DecimalNumber *previousGuess = [guess decimalCopy];
                guess=[previousGuess decimalNumberBySubtractingDecimalNumber:one];
                DecimalNumber *eToPower = [previousGuess eToPower];
                guess=[guess decimalNumberByAddingDecimalNumber:[self decimalNumberByDividingByDecimalNumber:eToPower]];
            }
            
        }
        NSLog(@"ln(%@)=%@", [self stringValue], [guess stringValue]);
        [storedLns setObject:guess forKey:self];
        guess.significantFigures=self.significantFigures;
        return guess;
    } else {
        return [DecimalNumber infinity];
    }
}

- (DecimalNumber *)integerRoot:(DecimalNumber *)integerRoot {
    //newton's method of y=x^m-n
    //f'(x)=m*x^(m-1)
    //mth root of n
    //x=g-(g^m-n)/((m-1)g^(m-1))
    //x=g-g/m+n/(mg^(m-1))
    
    long long root = [integerRoot intValue];
    double testValue = [self doubleValue];
    
    BOOL(^works)(DecimalNumber *) = ^BOOL(DecimalNumber *possibleAnswer) {
        DecimalNumber *toPower = [possibleAnswer toIntegerPower:ABS(root)];
        double difference = ABS(testValue-[toPower doubleValue]);
        return difference<0.00001;
    };
    
    BOOL negativeRoot = integerRoot.negative;
    if (negativeRoot) {
        integerRoot.negative=NO;
    }
    long long mMinus1 = ABS(root)-1;
    DecimalNumber *guess = (DecimalNumber *)[self copy];
    while (!works(guess)) {
        DecimalNumber *previousGuess = guess;
        guess = [previousGuess decimalNumberBySubtractingDecimalNumber:[previousGuess decimalNumberByDividingByDecimalNumber:integerRoot]];
        DecimalNumber *toPower = [previousGuess toIntegerPower:(NSInteger)mMinus1];
        DecimalNumber *intermediateStep = [integerRoot decimalNumberByMultiplyingByDecimalNumber:toPower];
        guess = [guess decimalNumberByAddingDecimalNumber:[self decimalNumberByDividingByDecimalNumber:intermediateStep]];
        //guess = [self decimalNumberByDividingBy:toPower];
        
    }
    if (negativeRoot) {
        guess=[[DecimalNumber one] decimalNumberByDividingByDecimalNumber:guess];
    }
    integerRoot.negative=negativeRoot;
    guess.significantFigures=self.significantFigures;
    return guess;
}

//returns the distance from (0, 0i) on the complex plane. Essentially, strips a number of negativity and imaginary-ness.
- (DecimalNumber *)absoluteValue {
    DecimalNumber *negative = [self decimalCopy];
    negative.negative=NO;
    negative.imaginary=NO;
    return negative;
}

- (DecimalNumber *)madePositive {
    DecimalNumber *negative = [self decimalCopy];
    negative.negative=NO;
    return negative;
}

- (DecimalNumber *)madeNegative {
    DecimalNumber *negative = [self decimalCopy];
    negative.negative=YES;
    return negative;
}

- (DecimalNumber *)arctan {
    //odd function, so make positive and negate if negative
    if ([self negative]) {
        return [[[self madePositive] arctan] madeNegative];
    }
    //now it will be positive
    //special case if equal to 1.
    if ([self isEqualTo:[DecimalNumber one]]) {
        return [[DecimalNumber pi] decimalNumberByDividingBy:[DecimalNumber integer:4]];
    }
    if ([self isGreaterThan:[DecimalNumber one]]) {
        //different here. http://www.wolframalpha.com/input/?i=atan+taylor+series
        BOOL add = NO;
        DecimalNumber *value = [[DecimalNumber pi] decimalNumberByDividingBy:[DecimalNumber two]];
        for (int power=1; power<=ARC_TAN_POWER; power+=2) {
            DecimalNumber *term = [[self toIntegerPower:-power] decimalNumberByDividingBy:[DecimalNumber integer:power]];
            if (add) value = [value decimalNumberByAdding:term];
            else value = [value decimalNumberBySubtracting:term];
            add=!add;
        }
        return value;
    } else {
        //http://mathworld.wolfram.com/InverseTangent.html
        BOOL add = NO;
        DecimalNumber *value = self;
        for (int power=3; power<=ARC_TAN_POWER; power+=2) {
            DecimalNumber *term = [[self toIntegerPower:power] decimalNumberByDividingBy:[DecimalNumber integer:power]];
            if (add) value = [value decimalNumberByAdding:term];
            else value = [value decimalNumberBySubtracting:term];
            add=!add;
        }
        return value;
    }
}

- (DecimalNumber *)cosine {
    //http://www.wolframalpha.com/input/?i=cos+taylor+series
    //if imaginary, run cosh
    if (self.imaginary) {
        return [(NumberAngle *)[self madeReal] hyperbolicCosine].real;
    }
    DecimalNumber *angle = self;
    //restrict to angle 0 - 2pi
    DecimalNumber *twoPi = [DecimalNumber twoPi];
    DecimalNumber *zero = [DecimalNumber zero];
    while ([angle isLessThan:zero]) {
        angle = [angle decimalNumberByAdding:twoPi];
    }
    while ([angle isGreaterThan:twoPi]) {
        angle = [angle decimalNumberBySubtracting:twoPi];
    }
    BOOL add = NO;
    DecimalNumber *value = [DecimalNumber one];
    for (int power=2; power<=COSINE_POWER; power+=2) {
        DecimalNumber *term = [[angle toIntegerPower:power] decimalNumberByDividingBy:[[DecimalNumber integer:power] factorial]];
        if (add) value = [value decimalNumberByAdding:term];
        else value = [value decimalNumberBySubtracting:term];
        add=!add;
    }
    return value;
}

- (DecimalNumber *)sine {
    if (self.imaginary) {
        DecimalNumber *sinh = [(NumberAngle *)[self madeReal] hyperbolicSine].real;
        sinh.imaginary=YES;
        return sinh;
    }
    //http://www.wolframalpha.com/input/?i=sin+taylor+series
    BOOL add = NO;
    DecimalNumber *value = self;
    for (int power=3; power<=SINE_POWER; power+=2) {
        DecimalNumber *term = [[self toIntegerPower:power] decimalNumberByDividingBy:[[DecimalNumber integer:power] factorial]];
        if (add) value = [value decimalNumberByAdding:term];
        else value = [value decimalNumberBySubtracting:term];
        add=!add;
    }
    return value;
}

- (DecimalNumber *)decimalReciprocal {
    return [[DecimalNumber one] decimalNumberByDividingByDecimalNumber:self];
}

- (DecimalNumber *)squareRoot { //uses newton's method
    //x = sqrt(n)
    //f(x) = x^2 - n
    //x = g-f(g)/f'(g)
    //x = g - (g^2-n)/(2g)
    //x = g - g/2 + n/2g
    //x = n/(2g) + g/2
    //x = (n/g + g)/2
    
    static NSMutableDictionary *storedRoots = nil;
    if (!storedRoots) {
        storedRoots = [[NSMutableDictionary alloc] init];
    }
    for (DecimalNumber *key in storedRoots) {
        if ([self isEqualTo:key]) {
            DecimalNumber *value = [storedRoots objectForKey:key];
            if (value) {
                return value;
            }
        }
    }
    
    DecimalNumber *half = [DecimalNumber oneHalf];
    DecimalNumber *guess = [[[self absoluteValue] decimalNumberByAddingDecimalNumber:[DecimalNumber one]] decimalNumberByMultiplyingByDecimalNumber:half];
    DecimalNumber *squareRoot;
    DecimalNumber *positiveRealSelf = [self absoluteValue]; //not imaginary nor negative
    
    guess.imaginary=self.negative;
    if (self.isImaginary) {
        //multiply by sqrt(i), which is a complex number. It cannot be expressed by a single DecimalNumber
        return nil;
    }
    for (int n=0; n<15; n++) {
        DecimalNumber *previousGuess = [guess decimalCopy];
        guess = [positiveRealSelf decimalNumberByDividingByDecimalNumber:previousGuess];
        guess = [guess decimalNumberByAddingDecimalNumber:previousGuess];
        guess = [guess decimalNumberByMultiplyingByDecimalNumber:half];
    }
    squareRoot = guess;
    squareRoot.imaginary=self.negative;
    squareRoot.significantFigures=self.significantFigures;
    
    [storedRoots setObject:squareRoot forKey:self];
    
    return squareRoot;
}

- (DecimalNumber *)logBase10 {
    //x=g-1/ln(10)+n/(ln10*10^g)
    
    static NSMutableDictionary *storedLogs = nil;
    if (!storedLogs) {
        storedLogs = [[NSMutableDictionary alloc] init];
    }
    for (DecimalNumber *key in storedLogs) {
        if ([self isEqualTo:key]) {
            id result = [storedLogs objectForKey:key];
            if (result) return result;
        }
    }
    
    static DecimalNumber *ten = nil;
    static DecimalNumber *naturalLog10 = nil;
    if (!ten) {
        ten = [[DecimalNumber alloc] initWithInt:10];
    }
    if (!naturalLog10) {
        naturalLog10 = [ten naturalLog];
    }
    DecimalNumber *lowerGuess = [DecimalNumber zero];
    while ([[[[DecimalNumber alloc] initWithInt:10] toIntegerPower:[lowerGuess intValue]] isLessThan:self]) {
        lowerGuess=[lowerGuess decimalNumberByAddingDecimalNumber:[DecimalNumber one]];
    }
    DecimalNumber *guess = lowerGuess;
    for (int n=0; n<=50; n++) {
        DecimalNumber *previousGuess = [guess decimalCopy];
        guess=[previousGuess decimalNumberBySubtractingDecimalNumber:[[DecimalNumber one] decimalNumberByDividingByDecimalNumber:naturalLog10]];
        DecimalNumber *ln10TimesTenToPowerPreviousGuess = [naturalLog10 decimalNumberByMultiplyingByDecimalNumber:[ten toPower:previousGuess]];
        guess=[guess decimalNumberByAddingDecimalNumber:[self decimalNumberByDividingByDecimalNumber:ln10TimesTenToPowerPreviousGuess]];
    }
    NSLog(@"log(%@)=%@", self, guess);
    [storedLogs setObject:guess forKey:self];
    guess.significantFigures=self.significantFigures;
    return guess;
}



- (DecimalNumber *)percent {
    return [self decimalNumberByDividingBy:[DecimalNumber oneHundred]];
}

- (BOOL)respondsToSelector:(SEL)aSelector {
    return [super respondsToSelector:aSelector]||[[NumberValue zero] respondsToSelector:aSelector];
}

- (id)forwardingTargetForSelector:(SEL)aSelector {
    NumberValue *number = [NumberValue number:self];
    if ([number respondsToSelector:aSelector]) {
        return number;
    }
    Expression *expression = [Expression expressionType:OperationAdd operand:self additionalOperands:@[[DecimalNumber zero]]];
    if ([expression respondsToSelector:aSelector]) {
        return expression;
    }
    return [super forwardingTargetForSelector:aSelector];
}


#if CUSTOM_DECIMALNUMBER

#else

- (BOOL)isLessThan:(DecimalNumber *)other {
    NSComparisonResult result = [self compare:other];
    return result==NSOrderedAscending;
}

- (BOOL)isGreaterThan:(DecimalNumber *)other {
    NSComparisonResult result = [self compare:other];
    return result==NSOrderedDescending;
}

- (NSComparisonResult)compare:(DecimalNumber *)other {
    if (![other isKindOfClass:self.class]) {
        return NO;
    }
    return [self.data compare:other.data];
}

- (DecimalNumber *)decimalCopy {
    DecimalNumber *copy = [[self.class alloc] init];
    copy.data=[self.data copy];
    copy.imaginary=self.isImaginary;
    copy.infinite=self.infinite;
    copy.significantFigures=self.significantFigures;
    return copy;
}

- (BOOL)negative {
    BOOL negative = [self isLessThan:[DecimalNumber zero]];
    return negative;
}

- (void)setNegative:(BOOL)negative {
    if (![self isNotANumber] && self.negative!=negative) {//should be changed
        self.data = [self.data decimalNumberByMultiplyingBy:[NSDecimalNumber decimalNumberWithMantissa:1 exponent:0 isNegative:YES]];
    }
}

- (DecimalNumber *)madeReal {
    DecimalNumber *real = [self decimalCopy];
    real.imaginary=NO;
    return real;
}

- (BOOL)isInteger {
    NSString *string = [self.data stringValue];
    BOOL decimal = [string containsString:DECIMAL_POINT];
    BOOL exponent = [string containsString:@"E"];
    if (exponent) {
        BOOL negativeExponent = [string containsString:@"E-"];//definately not int
        if (negativeExponent) {
            return NO;
        } else {
            return YES;//positive exponent is an integer
        }
    }
    return !decimal;
}

- (BOOL)isZero {
    return [self.data doubleValue]==0;
}

//assume exact
- (id)init {
    if (self=[super init]) {
        self.data = [NSDecimalNumber zero];
        self.significantFigures=NSIntegerMax;
    }
    return self;
}

//assume exact
- (id)initWithDouble:(double)doubleValue {
    if (self=[self init]) {
        self.data=[[NSDecimalNumber alloc] initWithDouble:doubleValue];
    }
    return self;
}

- (double)doubleValue {
    return [self.data doubleValue];
}

//exact number
- (id)initWithInt:(long long)intValue {
    if (self=[self init]) {
        self.data = [[NSDecimalNumber alloc] initWithLongLong:intValue];
    }
    return self;
}

- (long long)intValue {
    return [self.data longLongValue];
}

- (id)initWithString:(NSString *)string {
    if (self=[self init]) {
        if ([string hasSuffix:@"i"]) {
            self.imaginary=YES;
        }
        if ([string containsString:INFINITY_SYMBOL]) {
            self.infinite=YES;
        }
        self.significantFigures = [[string significantFigures] length];
        self.data = [NSDecimalNumber decimalNumberWithString:string];
    }
    return self;
}

- (NSString *)stringValue {
    NSString *display = [self.data description];
    if (self.isImaginary) {
        if ([display isEqualToString:@"1"]) display = [NSString string]; //display should not be 1i
        display = [display stringByAppendingString:@"i"];
    }
    if (self.infinite) {
        return INFINITY_SYMBOL;
    }
    if ([self isNotANumber]) {
        return @"NaN";
    }
    
    return display;
}

+ (DecimalNumber *)nsDecimalNumber:(NSDecimalNumber *)decimalNumber {
    DecimalNumber *result = [[self alloc] init];
    
    result.data=decimalNumber;
    return result;
}

//placeValue does integer logarithm (base 10). 2919->3. 0.000323->-4. 0->precise. 1.12->0
- (NSInteger)placeValue {
    if ([self isZero]) {
        return NSIntegerMax;
    }
    NSDecimalNumber *number = self.data;
    NSInteger placeValue;
    double doubleValue = ABS([number doubleValue]);//doubles can get really big
    //Precision doesn't matter, just place value, so conversion to double doesn't matter
    if ((int)doubleValue) {//number is >=1. placevalue is >=0
        placeValue=-1;//start at negative one
        do {//condition must be true the first time. don't check
            doubleValue/=10;//integer division (sort of), moves down one place value
            placeValue++;
        } while ((int)doubleValue);
    } else {//number is <1. Placevalue is <0
        //can be really small, with negative exponents. 
        placeValue=0;
        do {//condition must be true the first time, don't check
            doubleValue*=10;
            placeValue--;
        } while ((int)doubleValue==0);//continue while doubleValue is <1
    }
    return placeValue;
}

- (NSInteger)significantDecimalPlaces {//can be positive or negative, 43000 vs. 430.00
    //Use sigfigs to determine how many decimal places are significant
    //if exact number, return sigfigs
    if (self.significantFigures>=NSIntegerMax) {
        return self.significantFigures;
    }
    NSInteger placeValue = [self placeValue];
    if (placeValue==NSIntegerMax) {
        return placeValue;
    }
    //example: 1234.4321
    //place value: 3. sigfigs: 8. decimalplaces:4
    //another: .000032
    //placevalue: -5. sigfigs: 2. decimalplaces:6
    return self.significantFigures-placeValue-1;
}

- (void)setSignificantFigures:(NSInteger)significantFigures {
    if (significantFigures<0) {//significant figures may be 0 or negative, if numbers are added to NSIntegerMax
        significantFigures=NSIntegerMax;
    }
    _significantFigures=significantFigures;
}

- (void)setSignificantDecimalPlaces:(NSInteger)decimalPlaces {
    NSInteger placeValue = [self placeValue];
    if (placeValue==NSIntegerMax) {
        return;
    }
    //see -()significantDecimalPlaces for equation, here inverted
    self.significantFigures = placeValue+decimalPlaces+1;
}

- (DecimalNumber *)decimalNumberByAddingDecimalNumber:(DecimalNumber *)decimalNumber {
    
    if ([self isNotANumber]) {
        return self;
    }
    if ([decimalNumber isNotANumber]) {
        return decimalNumber;
    }
    
    DecimalNumber *answer;
    @try {
        answer = [self.class nsDecimalNumber:[self.data decimalNumberByAdding:decimalNumber.data]];
    }
    @catch (NSException *exception) {
        answer = [DecimalNumber numberNotANumber];
    }
    answer.imaginary=self.isImaginary;
    
    NSInteger decimalPlacesOfFirst = [self significantDecimalPlaces];
    NSInteger decimalPlacesOfSecond = [decimalNumber significantDecimalPlaces];
    NSInteger lessDecimalPlaces = MIN(decimalPlacesOfFirst, decimalPlacesOfSecond);
    
    [answer setSignificantDecimalPlaces:lessDecimalPlaces];
    
    return answer;
}

- (DecimalNumber *)decimalNumberBySubtractingDecimalNumber:(DecimalNumber *)decimalNumber {
    if ([self isNotANumber]) {
        return self;
    }
    if ([decimalNumber isNotANumber]) {
        return decimalNumber;
    }
    DecimalNumber *answer;
    @try {
        answer = [self.class nsDecimalNumber:[self.data decimalNumberBySubtracting:decimalNumber.data]];
    }
    @catch (NSException *exception) {
        answer = [DecimalNumber numberNotANumber];
    }
    answer.imaginary=self.isImaginary;
    
    NSInteger decimalPlacesOfFirst = [self significantDecimalPlaces];
    NSInteger decimalPlacesOfSecond = [decimalNumber significantDecimalPlaces];
    NSInteger lessDecimalPlaces = MIN(decimalPlacesOfFirst, decimalPlacesOfSecond);
    
    [answer setSignificantDecimalPlaces:lessDecimalPlaces];
    
    return answer;
}

- (DecimalNumber *)decimalNumberByMultiplyingByDecimalNumber:(DecimalNumber *)decimalNumber {
    
    if ([self isNotANumber]) {
        return self;
    }
    if ([decimalNumber isNotANumber]) {
        return decimalNumber;
    }
    DecimalNumber *answer;
    @try {
        answer = [self.class nsDecimalNumber:[self.data decimalNumberByMultiplyingBy:decimalNumber.data]];
    }
    @catch (NSException *exception) {
        answer = [DecimalNumber numberNotANumber];
    }
    answer.imaginary=self.isImaginary+decimalNumber.isImaginary==YES;
    if (self.isImaginary&&decimalNumber.isImaginary) {
        answer.negative=!answer.negative;
    }
    
    NSInteger sigFigs = MIN(self.significantFigures, decimalNumber.significantFigures);
    answer.significantFigures = sigFigs;
    
    return answer;
}

- (DecimalNumber *)decimalNumberByDividingByDecimalNumber:(DecimalNumber *)decimalNumber {
    
    if ([decimalNumber isZero]) {
        return [DecimalNumber infinity];
    }
    if ([decimalNumber isInfinite]) {
        return [DecimalNumber zero];
    }
    if ([self isNotANumber]) {
        return self;
    }
    if ([decimalNumber isNotANumber]) {
        return decimalNumber;
    }
    DecimalNumber *answer;
    @try {
        NSDecimalNumber *answerNumber = [self.data decimalNumberByDividingBy:decimalNumber.data];
        answer = [self.class nsDecimalNumber:answerNumber];
    }
    @catch (NSException *exception) {
        answer = [DecimalNumber numberNotANumber];
    }
    answer.imaginary=((self.isImaginary+decimalNumber.isImaginary)==YES);
    if (self.isImaginary&&decimalNumber.isImaginary) {
        answer.negative=!answer.negative;
    }
    
    NSInteger sigFigs = MIN(self.significantFigures, decimalNumber.significantFigures);
    answer.significantFigures = sigFigs;
    
    return answer;
}

- (BOOL)isEqualTo:(DecimalNumber *)other {
    if (![other isMemberOfClass:self.class]) {
        return NO;
    }
    if (self.isImaginary!=other.isImaginary) {//one is imaginary and one's not. Therefore not the same
        return NO; //unless both are zero, I guess
    }
    return [self compare:other]==NSOrderedSame;
}

- (DecimalNumber *)toIntegerPower:(NSInteger)integerPower {
    BOOL negative = integerPower<0;
    NSInteger positivePower;
    if (negative) {
        positivePower=-1*integerPower;
    } else {
        positivePower=integerPower;
    }
    DecimalNumber *positiveExponent = [self.class nsDecimalNumber:[self.data decimalNumberByRaisingToPower:positivePower]];
    if (negative) {
        return [positiveExponent decimalReciprocal];
    } else {
        return positiveExponent;
    }
}

+ (DecimalNumber *)decimalNumberWithString:(NSString *)string {
    return [[self alloc] initWithString:string];
}

- (BOOL)numericallyEqualTo:(DecimalNumber *)decimalNumber {
    double difference = [[self.data decimalNumberBySubtracting:decimalNumber.data] doubleValue];
    return ABS(difference)<.000000001;
}

- (BOOL)isNotANumber {
    return self.infinite||isnan([self.data doubleValue]);
}

+ (DecimalNumber *)numberNotANumber {
    static DecimalNumber *number;
    if (!number) {
        number = [self nsDecimalNumber:[NSDecimalNumber notANumber]];
    }
    return number;
}

- (NSDecimalNumber *)data {
    if (!_data) {
        _data = [[NSDecimalNumber alloc] init];
    }
    return _data;
}

- (void)setData:(NSDecimalNumber *)data {
    if (![data isKindOfClass:[NSDecimalNumber class]]) {
        if ([data respondsToSelector:@selector(decimalValue)]) {
            data = [NSDecimalNumber decimalNumberWithDecimal:[data decimalValue]];
        } else if ([data isKindOfClass:[NSData class]]) {
            data = [NSDecimalNumber zero];
        } else {
            abort();
        }
    }
    _data=data;
}

@synthesize data=_data;
/*
- (void)setImaginary:(BOOL)imaginary {
    _imaginary=imaginary;
}
*/
#endif

- (DecimalNumber *)decimalNumberByAdding:(DecimalNumber *)decimalNumber {
    return [self decimalNumberByAddingDecimalNumber:decimalNumber];
}
- (DecimalNumber *)decimalNumberBySubtracting:(DecimalNumber *)decimalNumber {
    return [self decimalNumberBySubtractingDecimalNumber:decimalNumber];
}
- (DecimalNumber *)decimalNumberByMultiplyingBy:(DecimalNumber *)decimalNumber {
    return [self decimalNumberByMultiplyingByDecimalNumber:decimalNumber];
}
- (DecimalNumber *)decimalNumberByDividingBy:(DecimalNumber *)decimalNumber {
    return [self decimalNumberByDividingByDecimalNumber:decimalNumber];
}

@end