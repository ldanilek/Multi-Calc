//
//  QuadraticFormulaBrain.h
//  Programs
//
//  Created by Lee Danilek on 8/2/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ProgramBrain.h"

@interface QuadraticFormulaBrain : ProgramBrain

@property (retain, nonatomic) NSMutableArray *inputs;
@property (retain, nonatomic) NSMutableArray *outputs;
@property (retain, nonatomic, readonly) NSString *formula;
@property (retain, nonatomic, readonly) NSString *name;
- (void)compute;
@property NumberValue a;
@property NumberValue b;
@property NumberValue c;
@property NumberValue x1;
@property NumberValue x2;
@property NumberValue h;
@property NumberValue k;

@end
