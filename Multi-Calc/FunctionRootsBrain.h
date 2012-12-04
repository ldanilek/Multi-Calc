//
//  FunctionRootsBrain.h
//  Multi-Calc
//
//  Created by Lee Danilek on 6/14/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "ProgramBrain.h"
#import "DecimalNumber+Expression.h"

@interface FunctionRootsBrain : ProgramBrain

@property (strong, nonatomic) id <MathExpressionProtocol> expression;
@property (nonatomic) double guess;

@property (nonatomic) NSString *variable;

@property (nonatomic) double root;

@property (nonatomic, strong) RootOneVariable rootFinder;

@end
