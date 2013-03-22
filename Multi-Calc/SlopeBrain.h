//
//  SlopeBrain.h
//  Multi-Calc
//
//  Created by Lee Danilek on 8/5/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "ProgramBrain.h"
#import "DecimalNumber+Expression.h"

@interface SlopeBrain : ProgramBrain

@property (strong, nonatomic) ExpressionType equation;
@property (nonatomic) double x;

@property (nonatomic, strong) NSString *variable;
@property (strong, nonatomic) Function slope;
@property (nonatomic) double slopeAtX;
@property (nonatomic) double perpendicularSlopeAtX;
@property (strong) ExpressionType tangent;
@property (strong) ExpressionType perpendicular;
@property (strong) ExpressionType derivative;

@end
