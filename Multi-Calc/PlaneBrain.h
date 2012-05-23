//
//  PlaneBrain.h
//  Multi-Calc
//
//  Created by Lee Danilek on 2/14/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import "ProgramBrain.h"

@interface PlaneBrain : ProgramBrain {
	NumberCoordinate *point1;
    NumberCoordinate *point2;
    NumberCoordinate *point3;
	NumberValue *a;
	NumberValue *b;
	NumberValue *c;
    NumberValue *d;
}
@end
