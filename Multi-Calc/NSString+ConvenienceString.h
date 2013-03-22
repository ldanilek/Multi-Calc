//
//  NSString+ConvenienceString.h
//  Multi-Calc
//
//  Created by Lee Danilek on 2/25/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>


#define INFINITY_SYMBOL @"∞"
#define DECIMAL_POINT @"."

@interface NSString (ConvenienceString)

- (NSArray *)characters;//O(n)
- (NSString *)rightJustifyWithDigits:(unsigned int)digits pad:(NSString *)pad;

//returns string with significant figures. For example, @"00123.01"->@"123.01" and @"3200"->@"32"
- (NSString *)significantFigures;

- (NSString *)roundDecimalPlaces:(NSInteger)decimalPlaces;//rounds to decimal place count. not precise, so 123.95 rounded to 1 -> 124
- (NSString *)roundDecimalPlaces:(NSInteger)decimalPlaces precise:(BOOL)precise;//rounds. If precise, 123.95 rounded to 1 -> 124.0

+ (NSString *)stringRepresentationOfDouble:(double)value;//every single digit exact, no scientific notation or loss in precision caused by %g or %f
- (NSString *)letterAtIndex:(unsigned int)index;
- (NSString *)deleteLastCharacter;
+ (NSArray *)numbersAndAlphabetValues;//upper case!
- (NSString *)lastCharacter;
- (NSString *)firstCharacter;
- (int)valueOfLetter;
- (int)valueOfCharacter;
- (BOOL)containsString:(NSString *)mayBeSubstring;
- (unsigned int)occurancesOfString:(NSString *)substring;
- (BOOL)isBad;
- (BOOL)isGood;
- (BOOL)containsDrug;
- (BOOL)containsSwear;
- (NSString *)letterBefore:(NSString *)substring;
+ (NSString *)stringForDouble:(double)value;
- (BOOL)equals:(NSString *)string;
- (BOOL)endsInOneOfSuffixes:(NSArray *)suffixes;
+ (NSString *)letter:(int)letterindex;
+ (NSString *)randomString;
//- (NSString *)insertString:(NSString *)string atIndex:(int)index; Doesn't work for some reason.
- (NSString *)deleteSubstring:(NSString *)substring;
- (NSString *)deleteRange:(NSRange)range;
- (NSString *)deleteFirst:(NSString *)substring;

@end
