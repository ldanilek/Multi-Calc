//
//  GravityBrain.h
//  Calculator
//
//  Created by Lee Danilek on 9/3/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ProgramBrain.h"

@interface GravityBrain : ProgramBrain {
    double desiredTime;
    double angle;
}

@property double velocity;
@property double gravity;
@property double initialX;
@property double initialY;
@property double desiredHeight;
@property double desiredDistance;
@property double time1;
@property double time2;
@property NumberCoordinate * distance1;
@property NumberCoordinate * distance2;

@end



