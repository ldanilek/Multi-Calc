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

@property (nonatomic, strong) NSSet *roots;



@end
