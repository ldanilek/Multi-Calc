//
//  FunctionAnalyzeBrain.h
//  Multi-Calc
//
//  Created by Lee Danilek on 12/2/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "ProgramBrain.h"
#import "DecimalNumber+Expression.h"

@interface FunctionAnalyzeBrain : ProgramBrain

@property (nonatomic, strong) id <MathExpressionProtocol> expression;
@property (nonatomic, strong) Function function;
@property (nonatomic) double guess;
@property (nonatomic, strong) NSString *variable;

#pragma mark - CRITICAL_VALUE
@property (nonatomic, strong) RootOneVariable minMaxFinder;
@property (nonatomic) double minMaxValue;
@property (nonatomic) double y;
@property (nonatomic) MaxMinType minMaxType;

#pragma mark - ROOT
@property (nonatomic) double root;
@property (nonatomic, strong) RootOneVariable rootFinder;

#pragma mark - INFLECTION_POINT
@property (nonatomic) double inflectionPoint;
@property (nonatomic) double inflectionY;
@property (nonatomic, strong) RootOneVariable inflectionFinder;


#pragma mark - INCREASE/DECREASE INTERVAL
@property (nonatomic) double *directionIntervalStarts;
@property (nonatomic) double *directionIntervalEnds;
@property (nonatomic) BOOL increasing;//if no, decreasing
@property (nonatomic, strong) NSArray *directionIntervalOutputTitles;
@property (nonatomic, strong) NSArray *directionIntervalOutputs;

#pragma mark - CONCAVITY INTERVAL
@property (nonatomic) BOOL concaveUp;//if no, concave down
@property (nonatomic) double *concavityIntervalStarts;//data length ten
@property (nonatomic) double *concavityIntervalEnds;
@property (nonatomic, strong) NSArray *concavityIntervalOutputTitles;
@property (nonatomic, strong) NSArray *concavityIntervalOutputs;

@end
