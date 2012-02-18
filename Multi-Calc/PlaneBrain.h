//
//  PlaneBrain.h
//  Multi-Calc
//
//  Created by Lee Danilek on 2/14/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import "ProgramBrain.h"

@interface PlaneBrain : ProgramBrain {
	ThreeD point1;
    ThreeD point2;
    ThreeD point3;
	NumberValue a;
	NumberValue b;
	NumberValue c;
    NumberValue d;
}

@property (strong, nonatomic) NSMutableArray *inputs;
@property (strong, nonatomic) NSMutableArray *outputs;
@property (strong, nonatomic, readonly) NSString *formula;
@property (strong, nonatomic, readonly) NSString *name;
- (void)compute;

@end
