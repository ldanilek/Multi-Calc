//
//  DataTest.m
//  Multi-Calc
//
//  Created by Lee Danilek on 12/23/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

//#import <XCTest/XCTest.h>
#import <SenTestingKit/SenTestingKit.h>
#import "NumberValue.h"
#import "MultiCalcProtocol.h"

@interface DataTest : SenTestCase

@end

@implementation DataTest

- (void)setUp
{
    [super setUp];
    // Put setup code here; it will be run once, before the first test case.
}

- (void)tearDown
{
    // Put teardown code here; it will be run once, after the last test case.
    [super tearDown];
}
/*
- (void)testExample
{
    XCTFail(@"No implementation for \"%s\"", __PRETTY_FUNCTION__);
}
*/

- (void)testDataCreation {
    NumberDataSet *data = [[NumberDataSet alloc] init];
}

@end
