//
//  NSString+ConvenienceString.h
//  Multi-Calc
//
//  Created by Lee Danilek on 2/25/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>
//#import "MultiCalcProtocol.h"

@interface NSString (ConvenienceString)

- (NSString *)roundDecimalPlaces:(unsigned int)decimalPlaces;
+ (NSString *)stringRepresentationOfDouble:(double)value;//every single digit exact, no scientific notation or loss in precision caused by %g or %f
- (NSString *)letterAtIndex:(unsigned int)index;
- (NSString *)deleteLastCharacter;
- (NSString *)cutOffToWidth:(float)width withFont:(UIFont *)font;
+ (NSArray *)numbersAndAlphabetValues;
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
