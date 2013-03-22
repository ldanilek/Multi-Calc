//
//  LogBaseChangeBrain.h
//  Programs
//
//  Created by Lee Danilek on 8/5/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ProgramBrain.h"

@interface LogBaseChangeBrain : ProgramBrain

@property NumberValue *b;
@property NumberValue *y;
@property NumberValue *x;

@end

//categories to do logbase conversion directly on data types

@interface DecimalNumber (LogBaseChange)

- (DecimalNumber *)logBase:(DecimalNumber *)base;

@end

@interface NumberValue (LogBaseChange)

- (NumberValue *)logBase:(NumberValue *)base;

@end