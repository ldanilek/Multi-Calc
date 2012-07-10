//
//  InvestmentBrain.h
//  Multi-Calc
//
//  Created by Lee Danilek on 7/7/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "ProgramBrain.h"
#import "NSDecimalNumber+AdvancedMath.h"

@interface InvestmentBrain : ProgramBrain

@property (strong)NSDecimalNumber * interest;
@property (strong)NSDecimalNumber * principal;
@property (strong)NSDecimalNumber * total;
@property (strong)NSDecimalNumber * rate;
@property (strong)NSDecimalNumber * compoundedTimesPerYear;
@property BOOL compoundedContinuously;
@property (strong)NSDecimalNumber * time;

@end
