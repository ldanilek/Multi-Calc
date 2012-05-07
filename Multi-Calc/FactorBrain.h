//
//  FactorBrain.h
//  Calculator
//
//  Created by Lee Danilek on 8/24/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ProgramBrain.h"

@interface FactorBrain : ProgramBrain

+ (NSMutableArray *)factor:(int)multiple;
+ (NSMutableArray *)commonFactorsOf:(int)one andOf:(int)two;

@property int multiple;
@property int other;

@end
