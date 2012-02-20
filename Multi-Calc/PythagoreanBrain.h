//
//  PythagoreanBrain.h
//  Programs
//
//  Created by Lee Danilek on 8/2/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ProgramBrain.h"

@interface PythagoreanBrain : ProgramBrain

@property (retain, nonatomic, readonly) NSString *formula;
@property (retain, nonatomic, readonly) NSString *name;

@property (retain, nonatomic) NSMutableArray *inputs;
@property (retain, nonatomic) NSMutableArray *outputs;
- (void)compute;
@property NumberValue a;
@property NumberValue b;
@property NumberValue c;

@end
