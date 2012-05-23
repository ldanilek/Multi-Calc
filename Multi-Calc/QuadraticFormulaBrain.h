//
//  QuadraticFormulaBrain.h
//  Programs
//
//  Created by Lee Danilek on 8/2/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ProgramBrain.h"
#import "Expression.h"

@interface QuadraticFormulaBrain : ProgramBrain

@property NumberValue *a;
@property NumberValue *b;
@property NumberValue *c;
@property NumberValue *x1;
@property NumberValue *x2;
@property NumberValue *h;
@property NumberValue *k;
@property (nonatomic, strong) Expression *expressionX1;
@property (nonatomic, strong) Expression *expressionX2;

@end
