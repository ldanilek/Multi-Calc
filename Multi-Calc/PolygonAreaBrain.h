//
//  PolygonAreaBrain.h
//  Multi-Calc
//
//  Created by Lee Danilek on 2/5/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import "ProgramBrain.h"

@interface PolygonAreaBrain : ProgramBrain {
	NSMutableArray *points;
    NumberValue area;
    NumberValue perimeter;
}

@property (readonly, nonatomic) BOOL onlyOneInput;


@end
