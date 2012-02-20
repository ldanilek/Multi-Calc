//
//  RootsBrain.h
//  Programs
//
//  Created by Lee Danilek on 8/10/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ProgramBrain.h"

@interface RootsBrain : ProgramBrain 
{
    BOOL forceRationalRoot;
    int searches;
}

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
@property double a0;
@property double b0;
@property double c0;
@property double d0;
@property double e0;
@property NumberValue x1;
@property NumberValue x2;
@property NumberValue x3;
@property NumberValue x4;
@property NumberValue x5;
@property NumberValue x6;
@property NumberValue x7;
@property NumberValue x8;
@property NumberValue x9;
@property NumberValue x10;



@end
