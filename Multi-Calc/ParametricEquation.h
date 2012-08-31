//
//  ParametricEquation.h
//  Multi-Calc
//
//  Created by Lee Danilek on 8/31/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "Equation.h"

@interface ParametricEquation : Equation

@property (nonatomic, strong) id <MathExpressionProtocol> expressionY;
@property (nonatomic, strong) Function functionY;
@property (nonatomic, strong) NSString *functionYString;

- (id)initWithFunction:(NSString *)function yFunction:(NSString *)yFunction;

@end
