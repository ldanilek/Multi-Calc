//
//  PolygonAreaBrain.h
//  Multi-Calc
//
//  Created by Lee Danilek on 2/5/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import "ProgramBrain.h"

@interface PolygonAreaBrain : ProgramBrain {
    NumberValue *area;
    NumberValue *perimeter;
}

@property (nonatomic, strong) NSMutableArray *points;
@property (nonatomic) unsigned int possiblePoints;
@property (nonatomic, strong) NSMutableArray *equationsForGraphing;


@end
