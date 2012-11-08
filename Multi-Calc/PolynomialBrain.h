//
//  PolynomialBrain.h
//  Multi-Calc
//
//  Created by Lee Danilek on 7/31/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "ProgramBrain.h"
@class Expression;
@protocol MathExpressionProtocol;

@interface PolynomialBrain : ProgramBrain

@property id <MathExpressionProtocol> inputExpression;
@property Expression * polynomial;
@property (nonatomic, strong) NSString *variable;
@property unsigned int degree;
@property (nonatomic) double x;

@end
