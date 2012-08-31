//
//  ImplicitEquation.h
//  Multi-Calc
//
//  Created by Lee Danilek on 8/31/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "Equation.h"

@interface ImplicitEquation : Equation

@property (nonatomic, strong) id <MathExpressionProtocol> expression;

@property (nonatomic, strong) ImplicitFunction implicitFunction;//only if implicit
@property (nonatomic, strong) RootImplicit implicitValues;

@end
