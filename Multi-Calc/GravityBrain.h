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
}

@property (retain, nonatomic) NSMutableArray *inputs;
@property (retain, nonatomic) NSMutableArray *outputs;
@property (retain, nonatomic, readonly) NSString *formula;
@property (retain, nonatomic, readonly) NSString *name;
- (void)compute;
@property double velocity;
@property double angle;
@property double gravity;
@property double initialX;
@property double initialY;
@property double desiredHeight;
@property double desiredDistance;
@property double time1;
@property double time2;
@property double distance1;
@property double distance2;

@end



