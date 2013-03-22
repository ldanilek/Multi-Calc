//
//  Multi_CalcTests.m
//  Multi-CalcTests
//
//  Created by Lee Danilek on 1/25/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//
#import "Multi_CalcTests.h"
#import "NSString+ConvenienceString.h"

@implementation Multi_CalcTests
/*
- (void)testPrecision {
    NSNumber *piNumber = [NSNumber numberWithDouble:M_PI];
    double piDouble = [piNumber doubleValue];
    NSString *stringFromNumber = [piNumber description];
    NSString *stringFromDouble = [NSString stringWithFormat:@"%g", piDouble];
    STAssertEquals(piDouble, M_PI,@"Check conversion with NSNumber and double");
    NSString *stringRepresentationOfPi = [NSString stringRepresentationOfDouble:M_PI];
    //STAssertEqualObjects(stringFromNumber, stringRepresentationOfPi,@"Check homemade function");
    //STAssertEqualObjects(stringFromDouble, stringFromNumber,@"Check Conversion with double and NSString");
}
*/
- (void)testStringConvenience {
    STAssertFalse([@"NotHere" equals:@"HiThere"],@"Test equivalence string convenience method");
    NSString *letter = [[NSString randomString] substringToIndex:1];
    STAssertTrue([[NSString numbersAndAlphabetValues] containsObject:letter], @"All letters should work");
    STAssertFalse([@"NotSwear" containsSwear],@"Swears work");
    STAssertTrue([@"cigarette" containsDrug],@"Drugs work");
    STAssertTrue([@"android" isBad], @"Bad works");
    STAssertFalse([@"microsoft" isGood],@"Good works");
    STAssertEqualObjects([@"ABCD" letterBefore:@"C"], @"B",@"letter before check");
    NSString *longString=@"ABCDBCEBCF";
    STAssertEqualObjects([longString deleteSubstring:@"BC"], @"ADEF",@"Deleting substring");
    STAssertEqualObjects([longString deleteFirst:@"BC"], @"ADBCEBCF",@"Delete first works");
    STAssertEqualObjects([@"ABCDBCEBCF" deleteRange:NSMakeRange(3,6)], @"ABCF",@"Delete range works");
}

@end
