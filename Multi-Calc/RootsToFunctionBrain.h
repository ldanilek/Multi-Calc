//
//  RootsToFunctionBrain.h
//  Calculator
//
//  Created by Lee Danilek on 8/26/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ProgramBrain.h"

@interface RootsToFunctionBrain : ProgramBrain

@property (retain, nonatomic) NSMutableArray *inputs;
@property (retain, nonatomic) NSMutableArray *outputs;
@property (retain, nonatomic, readonly) NSString *formula;
@property (retain, nonatomic, readonly) NSString *name;
- (void)compute;
@property double x1;
@property double x2;
@property double x3;
@property double x4;
@property double h;
@property double k;
@property double a;
@property double b;
@property double c;
@property double d;
@property double e;

@end

