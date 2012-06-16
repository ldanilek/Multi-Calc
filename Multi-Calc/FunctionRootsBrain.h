//
//  FunctionRootsBrain.h
//  Multi-Calc
//
//  Created by Lee Danilek on 6/14/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "ProgramBrain.h"
@class Expression;

@interface FunctionRootsBrain : ProgramBrain

@property (strong) NSString *function;
@property (strong) Expression *expression;
@property double guess;

@end
