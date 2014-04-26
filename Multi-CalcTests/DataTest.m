//
//  DataTest.m
//  Multi-Calc
//
//  Created by Lee Danilek on 12/23/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

//#import <XCTest/XCTest.h>
#import <XCTest/XCTest.h>
#import "NumberValue.h"
#import "MultiCalcProtocol.h"

@interface DataTest : XCTestCase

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
    data.binary=YES;
    double slope = uniform(-2, 2);
    double intercept = uniform(-5, 5);
    for (double x = -10; x<=10; x+=1) {
        for (double y=-10; y<=10; y+=1) {
            NumberNVector *vector = [[NumberNVector alloc] initWithDimensions:2];
            [vector setValue:[NumberValue value:x] atDimension:0];
            [vector setValue:[NumberValue value:y] atDimension:1];
            BOOL above = slope*x+intercept>y;
            NumberValue *result = [NumberValue value:above*2-1];
            [data setResult:result forInput:vector];
        }
    }
    NumberHyperplane *perceptron = [data perceptron];
    NumberHyperplane *regression = [data linearRegression];
    NumberHyperplane *smartPerceptron = [data smartPerceptron];
    [perceptron standardize];
    [regression standardize];
    [smartPerceptron standardize];
    NSLog(nil);
}

@end
