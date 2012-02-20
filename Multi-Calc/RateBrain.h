//
//  RateBrain.h
//  Calculator
//
//  Created by Lee Danilek on 9/17/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//
#import <Foundation/Foundation.h>
#import "ProgramBrain.h"

@interface RateBrain : ProgramBrain

@property (retain, nonatomic) NSMutableArray *inputs;
@property (retain, nonatomic) NSMutableArray *outputs;
@property (retain, nonatomic, readonly) NSString *formula;
@property (retain, nonatomic, readonly) NSString *name;
- (void)compute;
@property NumberValue distance;
@property NumberValue rate;
@property NumberValue time;

@end
