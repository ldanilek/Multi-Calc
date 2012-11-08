//
//  MaxMinBrain.h
//  Multi-Calc
//
//  Created by Lee Danilek on 8/8/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "ProgramBrain.h"
#import "DecimalNumber+Expression.h"

@interface MaxMinBrain : ProgramBrain

@property (nonatomic, strong) id <MathExpressionProtocol> expression;
@property (nonatomic) double guess;

@property (nonatomic, strong) RootOneVariable minMaxFinder;
@property (nonatomic) double minMaxValue;
@property (nonatomic) double y;
@property (nonatomic) MaxMinType minMaxType;

@property (nonatomic, strong) NSString *variable;

@end
