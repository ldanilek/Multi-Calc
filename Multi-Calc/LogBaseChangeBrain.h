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

@property (retain, nonatomic) NSMutableArray *inputs;
@property (retain, nonatomic) NSMutableArray *outputs;
@property (retain, nonatomic, readonly) NSString *formula;
@property (retain, nonatomic, readonly) NSString *name;
- (void)compute;
@property NumberValue b;
@property NumberValue y;
@property NumberValue x;


@end
