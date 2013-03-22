//
//  CurveAreaBrain.h
//  Multi-Calc
//
//  Created by Lee Danilek on 8/6/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "ProgramBrain.h"
@protocol MathExpressionProtocol;

@interface CurveAreaBrain : ProgramBrain

@property (nonatomic, strong) ExpressionType curve;
@property (nonatomic, strong) ExpressionType antidifferentiated;
@property (nonatomic) double start;
@property (nonatomic) double end;
@property (nonatomic) double area;

@property (nonatomic, strong) NSString *variable;

@property (nonatomic) BOOL inputsGood;

@end
