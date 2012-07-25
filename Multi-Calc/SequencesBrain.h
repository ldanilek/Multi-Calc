//
//  SequencesBrain.h
//  Multi-Calc
//
//  Created by Lee Danilek on 7/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "ProgramBrain.h"
#import "Expression.h"

@interface SequencesBrain : ProgramBrain

@property (strong) Expression *explicitFormula;
@property int n;
@property double tn;

@end
