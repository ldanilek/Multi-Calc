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
@property NumberValue x0;
@property NumberValue x1;
@property NumberValue y0;
@property NumberValue y1;
@property NumberValue z0;
@property NumberValue z1;
@property NumberValue d;

@end