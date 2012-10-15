//
//  InvestmentBrain.h
//  Multi-Calc
//
//  Created by Lee Danilek on 7/7/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "ProgramBrain.h"
#import "DecimalNumber.h"

@interface InvestmentBrain : ProgramBrain

@property (strong)DecimalNumber * interest;
@property (strong)DecimalNumber * principal;
@property (strong)DecimalNumber * total;
@property (strong)DecimalNumber * rate;
@property (strong)DecimalNumber * compoundedTimesPerYear;
@property BOOL compoundedContinuously;
@property (strong)DecimalNumber * time;

@end
