//
//  PermutComboBrain.h
//  Calculator
//
//  Created by Lee Danilek on 11/10/11.
//  Copyright (c) 2011 Hanover High School. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ProgramBrain.h"

@interface PermutComboBrain : ProgramBrain {
	NumberValue n;
	NumberValue r;
    NumberValue answer;
    BOOL combo;
}

@property (readonly, nonatomic) BOOL onlyOneInput;

@end