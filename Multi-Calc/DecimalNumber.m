//
//  DecimalNumber.m
//  Multi-Calc
//
//  Created by Lee Danilek on 9/22/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "DecimalNumber.h"

#import "NumberValue.h"
#import "Equation.h"
#import "Expression.h"
#import "NSNumberFormatter+DecimalNumber.h"

typedef NSUInteger DecimalDigitIndex;

@interface DecimalNumber ()

@property (nonatomic, strong) NSMutableData *digitData;//access directly only to change size
@property (nonatomic) unsigned char *digits;//two digits per char, do not use directly except in digitAtIndex: and setDigit:atIndex:
@property (nonatomic) DecimalDigitIndex lengthInDigits;
@property (nonatomic) BOOL negative;
@property (nonatomic) DecimalDigitIndex decimalPointIndex;

@property (nonatomic, getter = isInfinite) BOOL infinite;

@property (nonatomic) DecimalDigitIndex decimalPlaces;
@property (nonatomic) BOOL notANumber;

@end

@implementation DecimalNumber

#pragma mark - Internal Storage
- (unsigned char *)digits {
    if (!_digits) {
        _digits=(unsigned char *)[self.digitData mutableBytes];
    }
    return _digits;
}

- (NSMutableData *)digitData {
    if (!_digitData) {
        _digitData=[NSMutableData dataWithLength:1];
        self.digits=nil;
    }
    return _digitData;
}

#define TWO_DIGITS_PER_BYTE 0

- (unsigned char)digitAtIndex:(DecimalDigitIndex)digitIndex {
    if (digitIndex>=self.lengthInDigits) {
        [self setDigit:0 atIndex:digitIndex];
    }
    unsigned char digit;
#if TWO_DIGITS_PER_BYTE
    unsigned char *pointerToDigit = self.digits+(digitIndex/2);
    unsigned char twoDigits = *pointerToDigit;
    
    if (digitIndex%2) {//odd digit index, like 1
        //ones place
        digit = twoDigits%10;
    } else {
        //tens place
        digit = twoDigits/10;
    }
#else
    unsigned char *pointerToDigit = self.digits+digitIndex;
    digit = *pointerToDigit;
#endif
    return digit;
}

- (void)setDigit:(unsigned char)digit atIndex:(DecimalDigitIndex)digitIndex {
    if (digitIndex>=self.lengthInDigits) {
        self.lengthInDigits=digitIndex+1;
        DecimalDigitIndex newLengthInMemory;
#if TWO_DIGITS_PER_BYTE
        newLengthInMemory = (self.lengthInDigits/2)+(self.lengthInDigits%2);
#else
        newLengthInMemory = self.lengthInDigits;
#endif
        [self.digitData setLength:newLengthInMemory];//may be reallocing with same size, once for tens place and once for ones
        self.digits=nil;
    }
#if TWO_DIGITS_PER_BYTE
    unsigned char *pointerToDigit = self.digits+(digitIndex/2);
    unsigned char twoDigits = *pointerToDigit;
    unsigned char newTwoDigits;
    if (digitIndex%2) {//odd
        //store in ones place
        unsigned char tensPlace = twoDigits/10;
        newTwoDigits = tensPlace*10 + digit;
    } else {
        //store in tens place
        unsigned char onesPlace = twoDigits%10;
        newTwoDigits = digit*10 + onesPlace;
    }
    *pointerToDigit=newTwoDigits;
#else
    unsigned char *pointerToDigit = self.digits+digitIndex;
    *pointerToDigit = digit;
#endif
}

- (void)insertDigit:(unsigned char)digit atIndex:(DecimalDigitIndex)digitIndex {
    if (digitIndex) {
        for (DecimalDigitIndex index = self.lengthInDigits-1; index>=digitIndex; index--) {
            unsigned char movingDigit = [self digitAtIndex:index];
            [self setDigit:movingDigit atIndex:index+1];
        }
    } else {
        DecimalDigitIndex startingLength = self.lengthInDigits;
        DecimalDigitIndex index = self.lengthInDigits-1;
        for (DecimalDigitIndex n = 0; n<startingLength; n++) {
            unsigned char movingDigit = [self digitAtIndex:index];
            [self setDigit:movingDigit atIndex:index+1];
            index--;
        }
    }
    
    [self setDigit:digit atIndex:digitIndex];
    if (self.decimalPointIndex>=digitIndex) {//greater than or equal to?
        self.decimalPointIndex++;
    }
}

- (void)deleteFirstDigit {
    for (DecimalDigitIndex digitIndex = 1; digitIndex<self.lengthInDigits; digitIndex++) {
        unsigned char digit = [self digitAtIndex:digitIndex];
        [self setDigit:digit atIndex:digitIndex-1];
    }
    self.decimalPointIndex--;
    [self deleteLastDigit];
}

- (void)deleteLastDigit {
    self.lengthInDigits--;
    DecimalDigitIndex newLengthInMemory;
#if TWO_DIGITS_PER_BYTE
    newLengthInMemory = (self.lengthInDigits/2)+(self.lengthInDigits%2);
#else
    newLengthInMemory = self.lengthInDigits;
#endif
    [self.digitData setLength:newLengthInMemory];
    self.digits=nil;
    if (self.lengthInDigits<self.decimalPointIndex) {
        self.decimalPointIndex=self.lengthInDigits;
    }
}

- (void)deletePrecedingZeros {
    while (![self digitAtIndex:0]&&self.decimalPointIndex) {
        [self deleteFirstDigit];
    }
    while (self.decimalPlaces && ![self digitAtIndex:self.lengthInDigits-1]) {
        [self deleteLastDigit];
    }
}

#pragma mark - Permanent Storage

#define DECIMAL_NUMBER_DATA_KEY @"Key for storing data of decimal number"
#define DECIMAL_INDEX_KEY @"Key for storing decimal point index"
#define DECIMAL_LENGTH_KEY @"Key for length of decimal number"

#define DECIMAL_INFINITE @"Key for showing if decimal is infinite"
#define DECIMAL_NEGATIVE @"Key for negative decimalnumbers"
#define DECIMAL_NAN @"Key for not a number decimalnumbers"
#define DECIMAL_IMAGINARY @"Key for if number is imaginary"

- (id)initWithCoder:(NSCoder *)aDecoder {
    if (self=[self init]) {
        self.digitData=[[aDecoder decodeObjectForKey:DECIMAL_NUMBER_DATA_KEY] mutableCopy];
        self.decimalPointIndex=[aDecoder decodeIntegerForKey:DECIMAL_INDEX_KEY];
        self.lengthInDigits=[aDecoder decodeIntegerForKey:DECIMAL_LENGTH_KEY];
        self.infinite = [aDecoder decodeBoolForKey:DECIMAL_INFINITE];
        self.negative = [aDecoder decodeBoolForKey:DECIMAL_NEGATIVE];
        self.notANumber = [aDecoder decodeBoolForKey:DECIMAL_NAN];
        self.imaginary = [aDecoder decodeBoolForKey:DECIMAL_IMAGINARY];
        self.digits=nil;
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
    [aCoder encodeBool:self.imaginary forKey:DECIMAL_IMAGINARY];
}

- (id)copy {
    return [self decimalCopy];
}

- (id)archiveCopy {
    return @{DECIMAL_NUMBER_DATA_KEY : self.digitData, DECIMAL_INDEX_KEY:[NSNumber numberWithInteger:self.decimalPointIndex], DECIMAL_LENGTH_KEY:[NSNumber numberWithInteger:self.lengthInDigits], DECIMAL_INFINITE:[NSNumber numberWithBool:self.infinite], DECIMAL_NEGATIVE:[NSNumber numberWithBool:self.negative], DECIMAL_NAN:[NSNumber numberWithBool:self.notANumber], DECIMAL_IMAGINARY:[NSNumber numberWithBool:self.imaginary]};
}

+ (id <MathExpressionProtocol>)objectForArchive:(id)archive {
    DecimalNumber *object = [[DecimalNumber alloc] init];
    object.digitData=[[archive objectForKey:DECIMAL_NUMBER_DATA_KEY] mutableCopy];
    object.decimalPointIndex=[[archive objectForKey:DECIMAL_INDEX_KEY] integerValue];
    object.lengthInDigits=[[archive objectForKey:DECIMAL_LENGTH_KEY] integerValue];
    
    object.infinite = [[archive objectForKey:DECIMAL_INFINITE] boolValue];
    object.negative = [[archive objectForKey:DECIMAL_NEGATIVE] boolValue];
    object.notANumber = [[archive objectForKey:DECIMAL_NAN] boolValue];
    object.imaginary = [[archive objectForKey:DECIMAL_IMAGINARY] boolValue];
    
    object.digits=nil;
    
    return object;
}

#pragma mark - Creation and Retrieval

- (DecimalNumber *)decimalCopy {
    DecimalNumber *copy = [[DecimalNumber alloc] init];
    copy.lengthInDigits=self.lengthInDigits;
    copy.digitData=[NSMutableData dataWithLength:copy.lengthInDigits];
    copy.digits=nil;
    for (DecimalDigitIndex index = 0; index<self.lengthInDigits; index++) {
        [copy setDigit:[self digitAtIndex:index] atIndex:index];
    }
    copy.negative=self.negative;
    copy.decimalPointIndex=self.decimalPointIndex;
    copy.infinite=self.infinite;
    copy.notANumber=self.notANumber;
    copy.imaginary=self.imaginary;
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
            unsigned char digit = decreasedValue/placeValue;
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
            unsigned char digit = decreasedValue/placeValue;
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
            } else if ([character isEqualToString:@"."]) {
                self.decimalPointIndex=digitIndex;
                didInputDecimalPoint=YES;
            } else if ([character isEqualToString:@"i"]) {
                self.imaginary=!self.imaginary;
            } else if ([character isEqualToString:@"∞"]) {
                self.infinite=YES;
            } else {
                self.notANumber=YES;
            }
            if (digit>=0) {
                [self setDigit:(unsigned char)digit atIndex:digitIndex];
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
    return returnValue;
}

+ (DecimalNumber *)decimalNumberWithString:(NSString *)string {
    return [[self alloc] initWithString:string];
}

+ (DecimalNumber *)number:(double)value {
    return [[self alloc] initWithDouble:value];
}

+ (DecimalNumber *)nsDecimalNumber:(NSDecimalNumber *)decimalNumber {
    return [[self alloc] initWithString:[decimalNumber description]];
}

+ (DecimalNumber *)imaginaryNumber:(double)value {
    DecimalNumber *real = [self number:value];
    real.imaginary=YES;
    return real;
}

#pragma mark - Display

- (NSString *)stringValue {
    if (self.infinite) {
        return @"∞";
    } else if (self.notANumber) {
        return @"NaN";
    }
    
    NSMutableString *string = [NSMutableString string];
    
    if (self.negative) {
        [string appendString:@"-"];
    }
    
    for (DecimalDigitIndex digitIndex=0; digitIndex<self.lengthInDigits; digitIndex++) {
        if (digitIndex==self.decimalPointIndex) {
            [string appendString:@"."];
        }
        unsigned char digit = [self digitAtIndex:digitIndex];
        int digitInt = digit;
        NSString *digitDisplay = [NSString stringWithFormat:@"%d", digitInt];
        [string appendString:digitDisplay];
    }
    if ([string hasSuffix:@"."]) {
        [string deleteCharactersInRange:NSMakeRange(string.length-1, 1)];
    }
    if (self.imaginary) {
        [string appendString:@"i"];
    }
    
    return [string copy];
}

- (NSString *)description {
    return [self stringValue];
}

- (NSString *)display {
    return [NSNumberFormatter stringFromDecimal:self];
}

#pragma mark - Comparing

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
    return NO;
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
        unsigned char digit = [first digitAtIndex:digitIndex];
        unsigned char otherDigit = [second digitAtIndex:digitIndex];
        BOOL sameDigit = digit==otherDigit;
        if (!sameDigit) return NO;
    }
    return YES;
}

- (DecimalDigitIndex)firstNonZeroDigitIndex {
    for (DecimalDigitIndex digitIndex = 0; digitIndex<self.lengthInDigits; digitIndex++) {
        unsigned char digit = [self digitAtIndex:digitIndex];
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
        unsigned char firstDigit=0;
        unsigned char secondDigit = 0;
        while (firstDigit==secondDigit) {
            firstDigit = [first digitAtIndex:firstNonZeroDigitIndex];
            secondDigit = [second digitAtIndex:secondNonZeroDigitIndex];
            firstNonZeroDigitIndex++;
            secondNonZeroDigitIndex++;
            if (firstNonZeroDigitIndex==first.lengthInDigits) {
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
    //[first deletePrecedingZeros];
    //[second deletePrecedingZeros];
    [self.class equalize:first and:second];
    
    DecimalDigitIndex firstNonZeroDigitIndex = [first firstNonZeroDigitIndex];
    DecimalDigitIndex secondNonZeroDigitIndex = [second firstNonZeroDigitIndex];
    
    BOOL amLargerNumber = secondNonZeroDigitIndex<firstNonZeroDigitIndex;//Self has a number after other
    if (secondNonZeroDigitIndex==firstNonZeroDigitIndex) {
        unsigned char firstDigit = 0;
        unsigned char secondDigit = 0;
        while (firstDigit==secondDigit) {
            firstDigit = [first digitAtIndex:firstNonZeroDigitIndex];
            secondDigit = [second digitAtIndex:secondNonZeroDigitIndex];
            firstNonZeroDigitIndex++;
            secondNonZeroDigitIndex++;
            if (firstNonZeroDigitIndex==first.lengthInDigits) {
                break;
            }
        }
        amLargerNumber = firstDigit<secondDigit;//same place value, self smaller value in place
    }
    if (opposite) {
        amLargerNumber=!amLargerNumber;
    }
    return amLargerNumber;
}

- (BOOL)isNotANumber {
    return self.notANumber;
}

+ (void)equalize:(DecimalNumber *)first and:(DecimalNumber *)second {//pads with zeros
    if (first.infinite||second.infinite) {
        return;
    }
    while (first.decimalPointIndex<=second.decimalPointIndex) {//"or equal to" in order to have extra digit available for carry over
        [first insertDigit:0 atIndex:0];
    }
    while (second.decimalPointIndex<first.decimalPointIndex) {//not "or equal to" because already did that, just matching the zero
        [second insertDigit:0 atIndex:0];
    }
    //now decimal points are lined up
    while (first.lengthInDigits<second.lengthInDigits) {
        [first setDigit:0 atIndex:first.lengthInDigits];
    }
    while (second.lengthInDigits<first.lengthInDigits) {
        [second setDigit:0 atIndex:second.lengthInDigits];
    }
}

#pragma mark - Simple Operations

- (DecimalNumber *)decimalNumberByAddingDecimalNumber:(DecimalNumber *)decimalNumber {
    if (self.infinite||decimalNumber.infinite) {
        return [DecimalNumber infinity];
    }
    DecimalNumber *first = [self decimalCopy];
    DecimalNumber *second = [decimalNumber decimalCopy];
    BOOL makeSumNegative = NO;
    if (first.negative) {
        if (second.negative) {
            makeSumNegative=YES;
        } else {
            first.negative=NO;
            return [second decimalNumberBySubtractingDecimalNumber:first];
        }
    } else {
        if (second.negative) {
            second.negative=NO;
            return [first decimalNumberBySubtractingDecimalNumber:second];
        }
    }
    [self.class equalize:first and:second];
    //now everything is lined up and ready for adding
    DecimalNumber *sum = [[DecimalNumber alloc] init];
    DecimalDigitIndex digitIndex = first.lengthInDigits-1;
    BOOL carryOverOne = NO;
    for (DecimalDigitIndex index=0; index<first.lengthInDigits; index++) {//iterating purposes only
        unsigned char firstDigit = [first digitAtIndex:digitIndex];
        unsigned char secondDigit = [second digitAtIndex:digitIndex];
        unsigned char sumTotal = firstDigit+secondDigit+carryOverOne;
        unsigned char sumDigit = sumTotal%10;
        [sum setDigit:sumDigit atIndex:digitIndex];
        carryOverOne = (sumTotal>=10);
        digitIndex--;
    }
    
    sum.decimalPointIndex=first.decimalPointIndex;
    sum.negative=makeSumNegative;
    sum.imaginary=first.imaginary;
    [sum deletePrecedingZeros];
    if (second.imaginary!=first.imaginary) {
        abort();//shouldn't be adding them
    }
    
    return sum;
}

- (DecimalNumber *)decimalNumberBySubtractingDecimalNumber:(DecimalNumber *)decimalNumber {
    if (self.infinite||decimalNumber.infinite) {
        return [DecimalNumber infinity];
    }
    DecimalNumber *first = [self decimalCopy];
    DecimalNumber *second = [decimalNumber decimalCopy];
    if (first.negative) {//negative minus something
        if (second.negative) {//negative minus negative
            second.negative=NO;
            first.negative=NO;
            return [second decimalNumberBySubtractingDecimalNumber:first];
        } else {//negative minus positive
            second.negative=YES;
            return [first decimalNumberByAddingDecimalNumber:second];//adding can deal with negative plus negative
        }
    } else {//positive minus something
        if (second.negative) {//positive minus negative
            second.negative=NO;
            return [first decimalNumberByAddingDecimalNumber:second];//positive plus positive
        }
    }
    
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
        unsigned char firstDigit = [first digitAtIndex:digitIndex];
        unsigned char secondDigit = [second digitAtIndex:digitIndex];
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
        unsigned char sumDigit = firstDigit-secondDigit;
        [difference setDigit:sumDigit atIndex:digitIndex];
        digitIndex--;
    }
    
    difference.decimalPointIndex=first.decimalPointIndex;
    difference.negative=makeNegative;
    difference.imaginary=first.imaginary;//actually shouldn't be adding at all
    if (second.imaginary!=first.imaginary) {
        abort();
    }
    [difference deletePrecedingZeros];
    return difference;
}

- (DecimalDigitIndex)decimalPlaces {
    return self.lengthInDigits-self.decimalPointIndex;//in 34.565 , do 5 - 2 to get 3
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
        unsigned char topDigit = [self digitAtIndex:topDigitIndex];
        
        DecimalNumber *partialSum = [[DecimalNumber alloc] init];
        partialSum.lengthInDigits=0;
        partialSum.decimalPointIndex=0;
        
        for (DecimalDigitIndex addedZero=0; addedZero<index; addedZero++) {
            [partialSum insertDigit:0 atIndex:0];
        }
        
        unsigned char carryOver = 0;
        
        DecimalDigitIndex bottomDigitIndex = decimalNumber.lengthInDigits-1;
        for (DecimalDigitIndex bottomIndex = 0; bottomIndex<decimalNumber.lengthInDigits; bottomIndex++) {
            unsigned char bottomDigit = [decimalNumber digitAtIndex:bottomDigitIndex];
            
            unsigned char multiply = (topDigit * bottomDigit) + carryOver;
            unsigned char digitToPutInSum = multiply%10;
            carryOver = multiply/10;
            [partialSum insertDigit:digitToPutInSum atIndex:0];
            
            bottomDigitIndex--;
        }
        
        if (carryOver) {
            [partialSum insertDigit:carryOver atIndex:0];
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
    
    product.decimalPlaces=self.decimalPlaces+decimalNumber.decimalPlaces;
    [product deletePrecedingZeros];//also deletes trailing zeros
    product.imaginary = (self.imaginary!=decimalNumber.imaginary);
    product.negative = (self.negative != decimalNumber.negative);
    if (self.imaginary&&decimalNumber.imaginary) {
        product.negative=(!product.negative);
    }
    
    return product;
}

- (unsigned char)simpleDivide:(DecimalNumber *)decimalNumber {
    DecimalNumber *sum = decimalNumber;
    unsigned char timesAdded = 1;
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

- (DecimalNumber *)simpleMultiply:(unsigned char)digit {
    DecimalNumber *multiply = [[DecimalNumber alloc] init];
    for (unsigned char n=0; n<digit; n++) {
        multiply = [multiply decimalNumberByAddingDecimalNumber:self];
    }
    return multiply;
}

- (BOOL)numericallyEqualTo:(DecimalNumber *)number {
    if (self.infinite!=number.infinite) {
        return NO;
    }
    BOOL imaginarySame = self.imaginary == number.imaginary;
    BOOL greater = [self isGreaterThan:number];
    BOOL less = [self isLessThan:number];
    return imaginarySame && !greater && !less;
}

- (BOOL)isZero {
    BOOL stillNoValues = YES;
    for (DecimalDigitIndex digitIndex=0; digitIndex<self.lengthInDigits; digitIndex++) {
        unsigned char digit = [self digitAtIndex:digitIndex];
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
    if ([decimalNumber isZero]) {//devide by zero!
        return [DecimalNumber infinity];
    }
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
    while ((digitIndex<self.lengthInDigits || ![remainder isZero]) && digitIndex<MAX_DIGITS_IN_DIVIDE) {
        unsigned char dividendDigit = [self digitAtIndex:digitIndex];
        
        [remainder setDigit:dividendDigit atIndex:remainder.lengthInDigits];//add digit to end
        remainder.decimalPlaces=0;
        
        unsigned char divideDigit = [remainder simpleDivide:decimalNumber];
        
        [quotient setDigit:divideDigit atIndex:quotient.lengthInDigits];
        DecimalNumber *multiply = [decimalNumber simpleMultiply:divideDigit];
        remainder = [remainder decimalNumberBySubtractingDecimalNumber:multiply];
        
        digitIndex++;
    }
    
    self.negative=shouldBeNegative;
    decimalNumber.negative=otherShouldBeNegative;
    
    quotient.negative=self.negative!=decimalNumber.negative;
    if (self.imaginary) {
        if (!decimalNumber.imaginary) {//if both imaginary, cancel out
            quotient.imaginary=YES;//if only imaginary on top, leave it there
        }
    } else if (decimalNumber.imaginary) {//multiply by complex conjugate
        quotient.imaginary=YES;
        quotient.negative=(!quotient.negative);
    }
    
    self.decimalPointIndex=myDecimalPointIndex;
    decimalNumber.decimalPointIndex=otherDecimalPointIndex;
    
    quotient.decimalPointIndex=self.decimalPointIndex+decimalNumber.decimalPlaces;
    [quotient deletePrecedingZeros];
    
    return quotient;
}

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

#pragma mark - Constants

+ (DecimalNumber *)infinity {
    DecimalNumber *infinity = [[DecimalNumber alloc] initWithInt:1];
    infinity.infinite=YES;
    return infinity;
}

+ (DecimalNumber *)one {
    return [[DecimalNumber alloc] initWithInt:1];
}

+ (DecimalNumber *)i {
    DecimalNumber *i = [DecimalNumber one];
    i.imaginary=YES;
    return i;
}

+ (DecimalNumber *)oneHalf {
    return [[DecimalNumber alloc] initWithString:@".5"];
}

+ (DecimalNumber *)zero {
    return [[DecimalNumber alloc] init];
}

+ (DecimalNumber *)e {
    return [[DecimalNumber alloc] initWithString:@"2.71828182845904523536028747135266249"];
#warning IMPRECISE_CONSTANTS
}

+ (DecimalNumber *)pi {
    return [[DecimalNumber alloc] initWithString:@"3.14159265358979323846264338327950288"];
}

+ (DecimalNumber *)two {
    return [[DecimalNumber alloc] initWithInt:2];
}

+ (DecimalNumber *)twoPi {
    return [[DecimalNumber pi] decimalNumberByMultiplyingByDecimalNumber:[DecimalNumber two]];
}

+ (DecimalNumber *)negativeOne {
    return [[DecimalNumber alloc] initWithInt:-1];
}

#pragma mark - Advanced Functions

- (DecimalNumber *)convertFromDegreesToRadians {
    DecimalNumber *conversion = [[DecimalNumber pi] decimalNumberByDividingBy:[[DecimalNumber alloc] initWithInt:180]];
    return [self decimalNumberByMultiplyingBy:conversion];
}

- (BOOL)isPowerOf10 {
    DecimalNumber *log = [self logBase10];
    return [log isInteger];
}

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

- (DecimalNumber *)toPower:(DecimalNumber *)power {
    if ([self isEqualTo:[DecimalNumber e]]) {
        return [power eToPower];
    }
    if (!power.decimalPlaces) {
        return [self toIntegerPower:[power intValue]];
    }
    DecimalNumber *denominator = [DecimalNumber one];
    DecimalNumber *numerator;
    while (!numerator) {
        denominator=[denominator decimalNumberByAddingDecimalNumber:[DecimalNumber one]];
        numerator = [denominator decimalNumberByMultiplyingByDecimalNumber:power];
        if (numerator.decimalPlaces) {
            numerator=nil;
        }
    }
    DecimalNumber *answer=[DecimalNumber zero];
    if ([self doubleValue]) {
        DecimalNumber *toPower = [self toIntegerPower:[numerator intValue]];
        answer = [toPower integerRoot:denominator];
        /*
        @try {
            
            NSLog(@"Exponent worked %@^%@=%@",[self display], [power display], [answer display]);
        }
        @catch (NSException *exception) {
            NSLog(@"Exponent %@^%@ too erratic %@", [self display], [power display], exception);
            DecimalNumber *nonPreciseAnswer = [DecimalNumber number:pow([self doubleValue], [power doubleValue])];
            NSLog(@"Evaluate %@", [nonPreciseAnswer display]);
            answer=nonPreciseAnswer;
        }
         */
    }
    
    return answer;
}

- (DecimalNumber *)factorial {
    if (self.negative||[self intValue]<1) {
        return [DecimalNumber one];
    } else {
        DecimalNumber *factorialOfOneMinus = [[self decimalNumberBySubtractingDecimalNumber:[DecimalNumber one]] factorial];//recursion
        return [self decimalNumberByMultiplyingByDecimalNumber:factorialOfOneMinus];
    }
}

- (DecimalNumber *)eToPower {//uses taylor series
    DecimalNumber *positiveExponent = [self decimalCopy];
    BOOL negative = positiveExponent.negative;
    positiveExponent.negative=NO;
    DecimalNumber *sum = [DecimalNumber one];
    for (long long int power=1; power<=30; power++) {
        DecimalNumber *powerNumber = [[DecimalNumber alloc] initWithInt:power];
        DecimalNumber *toPower = [self toIntegerPower:power];
        DecimalNumber *factorial = [powerNumber factorial];
        DecimalNumber *term = [toPower decimalNumberByDividingByDecimalNumber:factorial];
        sum = [sum decimalNumberByAddingDecimalNumber:term];
    }
    if (negative) {
        sum = [[DecimalNumber one] decimalNumberByDividingByDecimalNumber:sum];
    }
    return sum;
}

- (DecimalNumber *)naturalLog {
    //g-1+n/e^g=x
    if (![self isZero]) {
        DecimalNumber *lowerGuess = [DecimalNumber zero];
        while ([[lowerGuess eToPower] isLessThan:self]) {
            lowerGuess=[lowerGuess decimalNumberByAddingDecimalNumber:[DecimalNumber one]];
        }
        DecimalNumber *guess = lowerGuess;
        for (int n=0; n<=50; n++) {
            if (!guess.infinite) {
                DecimalNumber *previousGuess = [guess decimalCopy];
                guess=[previousGuess decimalNumberBySubtractingDecimalNumber:[DecimalNumber one]];
                DecimalNumber *eToPower = [previousGuess eToPower];
                guess=[guess decimalNumberByAddingDecimalNumber:[self decimalNumberByDividingByDecimalNumber:eToPower]];
            }
            
        }
        NSLog(@"ln(%@)=%@", [self stringValue], [guess stringValue]);
        return guess;
    } else {
        return [DecimalNumber infinity];
    }
}

- (DecimalNumber *)integerRoot:(DecimalNumber *)integerRoot {
    //x=g-g/m+n/(mg^(m-1))
    BOOL negativeRoot = integerRoot.negative;
    if (negativeRoot) {
        integerRoot.negative=NO;
    }
    long long mMinus1 = [integerRoot intValue]-1;
    DecimalNumber *guess = [DecimalNumber one];
    for (int n=0; n<=20; n++) {
        DecimalNumber *previousGuess = guess;
        guess = [previousGuess decimalNumberBySubtractingDecimalNumber:[previousGuess decimalNumberByDividingByDecimalNumber:integerRoot]];
        DecimalNumber *toPower = [previousGuess toIntegerPower:mMinus1];
        DecimalNumber *intermediateStep = [integerRoot decimalNumberByMultiplyingByDecimalNumber:toPower];
        guess = [guess decimalNumberByAddingDecimalNumber:[self decimalNumberByDividingByDecimalNumber:intermediateStep]];
        //guess = [self decimalNumberByDividingBy:toPower];
    }
    if (negativeRoot) {
        guess=[[DecimalNumber one] decimalNumberByDividingByDecimalNumber:guess];
    }
    integerRoot.negative=negativeRoot;
    return guess;
}

- (DecimalNumber *)absoluteValue {
    DecimalNumber *negative = [self decimalCopy];
    negative.negative=NO;
    return negative;
}

#warning squareRootOfi
- (DecimalNumber *)squareRoot {
    DecimalNumber *half = [[DecimalNumber one] decimalNumberByDividingByDecimalNumber:[DecimalNumber two]];
    DecimalNumber *guess = [[[self absoluteValue] decimalNumberByAddingDecimalNumber:[DecimalNumber one]] decimalNumberByMultiplyingByDecimalNumber:half];
    DecimalNumber *squareRoot;
    DecimalNumber *positiveRegularSelf = [self absoluteValue];
    if (self.negative) {
        guess.imaginary=YES;
    }
    for (int n=0; n<20; n++) {
        DecimalNumber *previousGuess = [guess decimalCopy];
        guess = [positiveRegularSelf decimalNumberByDividingByDecimalNumber:previousGuess];
        guess = [guess decimalNumberByAddingDecimalNumber:previousGuess];
        guess = [guess decimalNumberByMultiplyingByDecimalNumber:half];
    }
    squareRoot = guess;
    return [squareRoot absoluteValue];
}

- (DecimalNumber *)logBase10 {
    //x=g-1/ln(10)+n/(ln10*10^g)
    DecimalNumber *ten = [[DecimalNumber alloc] initWithInt:10];
    DecimalNumber *naturalLog10 = [ten naturalLog];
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
    return guess;
}

- (DecimalNumber *)square {
    return [self decimalNumberByMultiplyingByDecimalNumber:self];
}

- (DecimalNumber *)percent {
    return [self decimalNumberByMultiplyingByDecimalNumber:[[DecimalNumber alloc] initWithString:@".01"]];
}

- (NumberValue *)numberValue {
    NumberValue *numberValue;
    if (self.imaginary) {
        numberValue=[NumberValue value:0];
        numberValue.imaginary=[self decimalCopy];
    } else {
        numberValue = [NumberValue number:[self decimalCopy]];
    }
    return numberValue;
}

#pragma mark - Expression

- (BOOL)isLikeTermsWith:(id<MathExpressionProtocol>)other {
    return [[Expression expressionType:OperationAdd operand:self additionalOperands:@[other]] niceNumber];
}

- (id <MathExpressionProtocol>)add:(id<MathExpressionProtocol>)other {
    if ([self isLikeTermsWith:other]) {
        return [Expression expressionForValue:[[Expression expressionType:OperationAdd operand:self additionalOperands:@[other]] numberValue]];
    } else {
        return nil;
    }
}

- (id <MathExpressionProtocol>)secondDerivativeWithRespectTo:(NSString *)variable {
    return [DecimalNumber zero];
}

- (DecimalNumber *)monomialDegreeOfVariable:(NSString *)variable {
    return [DecimalNumber zero];
}

- (id <MathExpressionProtocol>)monomialCoefficient {
    return [self copy];
}

- (RootOneVariable)maximaAndMinimaWithIndependentVariable:(NSString *)variable {//none
    RootOneVariable maxMin = ^double(double guess, int precision) {
        return NIL_VALUE;//nil
    };
    return maxMin;
}

- (MaxMinType)typeOfPoint:(double)x forVariable:(NSString *)variable {
    return TypeNone;
}

- (NSSet *)variables {//strings
    return nil;
}

- (NSString *)independentVariable {
    return @"x";//just to avoid crashes
}

- (NSString *)dependentVariable {
    return @"y";
}

- (id <MathExpressionProtocol>)partialDerivativeWithRespectTo:(NSString *)independentVariable {
    return [self derivative];
}

- (id <MathExpressionProtocol>)derivativeWithRespectTo:(NSString *)variable partial:(BOOL)partial {
    return [self derivative];
}

- (id <MathExpressionProtocol>)derivativeWithRespectTo:(NSString *)variable {
    return [self derivative];
}

- (Function)slopeWithRespectTo:(NSString *)variable {
    return [self slope];
}

- (Function2Inputs)function {
    double myValue=[self doubleValue];
    return ^(double x, double y) {
        return myValue;
    };
}

- (Function)slope {
    double mySlope=0;
    return ^(double x) {
        return mySlope;
    };
}

- (RootImplicit)rootWithInput:(NSString *)inputVariable andGuess:(NSString *)guessVariable {
    double myDoubleValue = [self doubleValue];
    BOOL isARoot = !myDoubleValue;
    RootImplicit root;
    if (isARoot) {
        root = ^(double x, double guess, int precision) {
            return guess;
        };
    } else {
        root = ^(double x, double guess, int precision) {
            return NIL_VALUE;
        };
    }
    return root;
}

- (RootOneVariable)rootWithVariable:(NSString *)variable {
    double myDoubleValue = [self doubleValue];
    BOOL isARoot = !myDoubleValue;
    RootOneVariable root;
    if (isARoot) {
        root = ^(double guess, int precision) {
            return guess;
        };
    } else {
        root = ^(double guess, int precision) {
            return NIL_VALUE;
        };
    }
    return root;
}

- (Function)functionWithVariable:(NSString *)variable {
    double myValue = [self doubleValue];
    return ^(double x) {
        return myValue;
    };
}

- (Function2Inputs)functionWithVariables:(NSString *)var1 :(NSString *)var2 {
    double myValue = [self doubleValue];
    return ^(double x, double y) {
        return myValue;
    };
}

- (id <MathExpressionProtocol>)simplified {
    return [self copy];
}

- (id <MathExpressionProtocol>)makeNegative {
    DecimalNumber *negative = [self decimalCopy];
    negative.negative=!negative.negative;
    return negative;
}

- (id <MathExpressionProtocol>)multiplyBy:(id<MathExpressionProtocol>)other {
    return [Expression expressionForValue:[[self numberValue] multiplyBy:[other numberValue]]];
}

- (BOOL)niceNumber {
    return [self doubleValue]==[self intValue];
}

- (BOOL)isSquare {
    double value = [self doubleValue];
    return floor(sqrt(value))==sqrt(value)&&!self.imaginary;
}

- (DecimalNumber *)derivative {
    return [DecimalNumber zero];
}

- (BOOL)isConstant {
    return YES;
}

- (DecimalNumber *)factorOut:(DecimalNumber *)factor {//factor constant out of number
    DecimalNumber *factoredOut = [self decimalNumberByDividingBy:factor];//divide
    if (self.imaginary&&factor.imaginary) {
        factoredOut=[factoredOut decimalNumberByMultiplyingBy:(DecimalNumber *)[DecimalNumber negativeOne]];
    }
    return factoredOut;
}

- (NSSet *)factors {
    
    NSMutableSet *factors = [NSMutableSet set];
    
    @autoreleasepool {
        DecimalNumber *positiveSelf = (DecimalNumber *)[self copy];
        if ([self doubleValue]<0) {
            [factors addObject:[DecimalNumber number:-1]];
            positiveSelf=[[DecimalNumber zero] decimalNumberBySubtracting:positiveSelf];
        }
        positiveSelf.imaginary=NO;
        unsigned long long possibleFactor = 2;
        DecimalNumber *mySqrt = [positiveSelf squareRoot];
        double maxFactor = [mySqrt doubleValue];
        while (possibleFactor<maxFactor) {
            void(^checkFactor)(void) = ^(void) {
                DecimalNumber *factorNumber = [[DecimalNumber alloc] initWithInt:possibleFactor];
                DecimalNumber *dividedBy = [positiveSelf decimalNumberByDividingBy:factorNumber];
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
        if ([mySqrt isInteger]) {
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

- (double)value {
    return [self doubleValue];
}

- (BOOL)isConstantWithRespectTo:(NSString *)variables, ... NS_REQUIRES_NIL_TERMINATION {
    return YES;
}

- (BOOL)isConstantWithRespectToVariables:(NSString *)firstVar :(va_list)variables {
    return YES;
}

- (Equation *)equationColored:(id)color {
    Equation *line = [[FunctionEquation alloc] initWithExpression:self];
    line.color=color;
    return line;
}

- (id <MathExpressionProtocol>)polynomialEstimateAtX:(double)x maxDegree:(unsigned int)degree withVariable:(NSString *)variable {
    return [self copy];
}

- (RootOneVariable)solveWhenEqualTo:(id<MathExpressionProtocol>)other {
    if ([self isEqualTo:other]) {
        double myNumber = [self doubleValue];
        return ^double(double x, int precision) {
            return myNumber;
        };
    } else {
        return ^double(double x, int precision) {
            return NIL_VALUE;
        };
    }
}

+ (NSSet *)factorsOfDouble:(double)number {//not including 1
    NSMutableSet *factorSet = [NSMutableSet set];
    if (number==1) {
        return [NSSet set];
    }
    if (floor(number)==number) {
        int positiveNumber = number;
        if (positiveNumber<0) {
            positiveNumber*=-1;
        }
        for (int possibleFactor=2; possibleFactor<=positiveNumber; possibleFactor++) {
            int remainder = (int)positiveNumber%possibleFactor;
            if (!remainder) {//is factor because no remainder
                int factor = possibleFactor;
                NSNumber *expressionNumber = [NSNumber numberWithDouble:factor];
                [factorSet addObject:expressionNumber];
            }
        }
    }
    if (number<0) {
        number*=-1;
        [factorSet addObject:[NSNumber numberWithDouble:-1]];//factor out negative
    }
    [factorSet addObject:[NSNumber numberWithDouble:number]];//in case not int
    
    return [factorSet copy];
}

- (id <MathExpressionProtocol>)monomialSimplify {
    return self;
}

- (id <MathExpressionProtocol>)antiderivativeWithRespectTo:(NSString *)variable {//∫(c)dx = cx
    Expression *x = [Expression variable:variable];
    Expression *multiplyByX = [Expression expressionType:OperationMultiply operand:self additionalOperands:@[x]];
    return multiplyByX;
}

- (BOOL)isMonomial {
    return YES;
}

#define DEFINITE_INTEGRAL 10000

- (Function2Inputs)definiteIntegralWithRespectTo:(NSString *)variable {
    Function2Inputs definiteIntegral;
    id <MathExpressionProtocol> antiderivative = [self antiderivativeWithRespectTo:variable];
    if (antiderivative) {
        Function antidiff = [antiderivative functionWithVariable:variable];
        definiteIntegral = ^double (double start, double end) {
            return antidiff(end)-antidiff(start);
        };
    } else {
        Function myFunction = [self functionWithVariable:variable];
        definiteIntegral = ^double (double start, double end) {
            double increment = (end-start)/DEFINITE_INTEGRAL;
            double sum = 0;
            if (increment>0) {
                for (double n = start; n<end; n+=increment) {
                    double valueAtN = myFunction(n);
                    double area = valueAtN*increment;
                    sum+=area;
                }
            } else {
                for (double n = start; n>end; n+=increment) {
                    double valueAtN = myFunction(n);
                    double area = valueAtN*increment;
                    sum+=area;
                }
            }
            return sum;
        };
    }
    return definiteIntegral;
}

- (Function2Inputs)slopeWithIndependentVariable:(NSString *)var1 andOtherVariable:(NSString *)var2 {
    id <MathExpressionProtocol> derivative = [self partialDerivativeWithRespectTo:var1];
    return [derivative functionWithVariables:var1 :var2];
}

- (id)forwardingTargetForSelector:(SEL)aSelector {
    return [NumberValue number:self];
}

@end
