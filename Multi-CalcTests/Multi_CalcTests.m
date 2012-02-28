//
//  Multi_CalcTests.m
//  Multi-CalcTests
//
//  Created by Lee Danilek on 1/25/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//
#import "NSString+MathematicAnalyzation.h"
#import "Multi_CalcTests.h"

@implementation Multi_CalcTests

- (void)setUp
{
    [super setUp];
    
    // Set-up code here.
}

- (void)tearDown
{
    // Tear-down code here.
    
    [super tearDown];
}

- (void)testExpressionAnalyzer {
    NumberValue answer=[@"5log(100)^sqrt(5^2-4^2)" analyzeExpressionDelegate:nil];
    NSString *stringForAnswer=[NSString displayOfValue:answer delegate:nil];
    STAssertEquals(answer, value(40),@"Expression should evluate correctly");
    STAssertEqualObjects(stringForAnswer, @"40", @"Expression should be displayed correctly");
}

@end
