//
//  PermutComboBrain.h
//  Calculator
//
//  Created by Lee Danilek on 11/10/11.
//  Copyright (c) 2011 Hanover High School. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ProgramBrain.h"

@interface PermutComboBrain : ProgramBrain 

@property (nonatomic) NumberValue *n;
@property (nonatomic) NumberValue *r;
@property (nonatomic) NumberValue *permutN;
@property (nonatomic) NumberValue *permutR;
@property (nonatomic) int toFactorial;
@property (nonatomic) unsigned long long factorialed;
@property (nonatomic) unsigned long long comboAnswer;
@property (nonatomic) unsigned long long permutAnswer;

@property (readonly, nonatomic) BOOL onlyOneInput;

@end