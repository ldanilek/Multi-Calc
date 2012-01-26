//
//  System2EquationsBrain.h
//  Calculator
//
//  Created by Lee Danilek on 8/25/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ProgramBrain.h"

@interface System2EquationsBrain : ProgramBrain

@property (retain, nonatomic) NSMutableArray *inputs;
@property (retain, nonatomic) NSMutableArray *outputs;
@property (retain, nonatomic, readonly) NSString *formula;
@property (retain, nonatomic, readonly) NSString *name;
- (void)compute;
@property double a;
@property double b;
@property double c;
@property double d;
@property double e;
@property double f;
@property double x;
@property double y;

@end
