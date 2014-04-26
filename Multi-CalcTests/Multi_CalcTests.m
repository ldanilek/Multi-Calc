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
    XCTAssertFalse([@"NotHere" equals:@"HiThere"],@"Test equivalence string convenience method");
    NSString *letter = [[NSString randomString] substringToIndex:1];
    XCTAssertTrue([[NSString numbersAndAlphabetValues] containsObject:letter], @"All letters should work");
    XCTAssertFalse([@"NotSwear" containsSwear],@"Swears work");
    XCTAssertTrue([@"cigarette" containsDrug],@"Drugs work");
    XCTAssertTrue([@"android" isBad], @"Bad works");
    XCTAssertFalse([@"microsoft" isGood],@"Good works");
    XCTAssertEqualObjects([@"ABCD" letterBefore:@"C"], @"B",@"letter before check");
    NSString *longString=@"ABCDBCEBCF";
    XCTAssertEqualObjects([longString deleteSubstring:@"BC"], @"ADEF",@"Deleting substring");
    XCTAssertEqualObjects([longString deleteFirst:@"BC"], @"ADBCEBCF",@"Delete first works");
    XCTAssertEqualObjects([@"ABCDBCEBCF" deleteRange:NSMakeRange(3,6)], @"ABCF",@"Delete range works");
}

@end
