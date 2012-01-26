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
@property double x1;
@property double x2;
@property double x3;
@property double x4;
@property double x5;
@property double x6;
@property double x7;
@property double x8;
@property double x9;
@property double x10;



@end
