//
//  UnitTests.m
//  Multi-Calc
//
//  Created by Lee Danilek on 6/30/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "NumberValue.h"
#import "UnitTests.h"

@implementation UnitTests

- (void)testCreationWithUnits {
    NumberValue *five = [NumberValue integer:5];
    five.units = [[MCUnit alloc] initWithNumerator:[NSSet setWithObjects:[MCSubUnit subunitWithName:@"mile"], nil] denominator:[NSSet setWithObjects:[MCSubUnit subunitWithName:@"hour"], nil]];
    NSString *withUnits = [five description];
    XCTAssertEqualObjects(withUnits, @"5 mi/h", @"display with units");
    
    NumberValue *torque = [NumberValue integer:4];
    torque.units=[[MCUnit alloc] initWithNumerator:[NSSet setWithObjects:[MCSubUnit subunitWithName:@"newton"], [MCSubUnit subunitWithName:@"meters"], nil] denominator:nil];
    XCTAssertEqualObjects([torque description], @"4 Nm", @"display without denominator");
    
    NumberValue *distance = [NumberValue value:5];
    distance.units=[[MCUnit alloc] initWithNumerator:[NSSet setWithObjects:[MCSubUnit subunitWithName:@"kilometers"], nil] denominator:nil];
    XCTAssertEqualObjects([distance description], @"5 km", @"kilometers");
}

- (void)testCompoundUnitDenominatorOrder {
    NSSet *denominator = [NSSet setWithArray:@[[MCSubUnit subunitWithName:@"meters"],
                                             [MCSubUnit subunitWithName:@"newton"]]];
    MCUnit *reciprocal = [[MCUnit alloc] initWithNumerator:nil denominator:denominator];
    XCTAssertEqualObjects([reciprocal display], @"1/Nm");
}

@end
