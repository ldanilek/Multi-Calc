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

- (void)testStringConvenience {
    STAssertFalse([@"NotHere" equals:@"HiThere"],@"Test equivalence string convenience method");
    STAssertTrue([[NSString numbersAndAlphabetValues] containsObject:[[NSString randomString] substringToIndex:1]], @"All letters should work");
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
