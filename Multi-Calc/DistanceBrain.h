//
//  DistanceBrain.h
//  Programs
//
//  Created by Lee Danilek on 8/10/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ProgramBrain.h"

@interface DistanceBrain : ProgramBrain

@property (retain, nonatomic, readonly) NSString *formula;
@property (retain, nonatomic, readonly) NSString *name;

@property (retain, nonatomic) NSMutableArray *inputs;
@property (retain, nonatomic) NSMutableArray *outputs;
- (void)compute;
@property ThreeD point1;
@property ThreeD point2;
@property NumberValue d;

@end