//
//  Equation.h
//  Multi-Calc
//
//  Created by Lee Danilek on 3/17/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "NSString+FuntionAnalyzation.h"
#import "DecimalNumber.h"
@class NumberCoordinate;

#define DEFAULT_EQUATION_BOUNDS_VALUE NIL_VALUE

@interface Equation : NSObject <NSCopying> //for use in dictionary

+ (Class)classForTitle:(NSString *)title;

- (BOOL)fast;
+ (Equation *)lineFromPointA:(NumberCoordinate *)a toPointB:(NumberCoordinate *)b;//bounds to stop at these points
- (BOOL)isEqualToEquation:(Equation *)equation;
- (NSString *)functionDescription;
+ (NSString *)independentVariableDisplay;
- (NSDictionary *)archiveCopy;
+ (Equation *)equationForDictionary:(NSDictionary *)dict;
- (id)initWithFunction:(NSString *)function;
@property (nonatomic, strong) NSString *variable;
@property (nonatomic, strong) NSString *functionString;
@property (nonatomic) BOOL graph;
@property (nonatomic) BOOL table;
@property (nonatomic, strong) Function function;

@property (nonatomic) BOOL displayInfo;

@property (strong, nonatomic) id color;

//for domain parameters, NIL_VALUE means default
@property (nonatomic) double minDomain;//ignored in function
@property (nonatomic) double maxDomain;//ignored in function
@property (nonatomic) double domainIncrement;//for functions, this is in pixels per point graphed

@property (nonatomic, strong) id <MathExpressionProtocol> expression;

- initWithExpression:(id <MathExpressionProtocol>)expression;

@end

@interface PolarEquation : Equation

@end

@interface FunctionEquation : Equation

@end

@interface ParametricEquation : Equation

@property (nonatomic, strong) id <MathExpressionProtocol> expressionY;
@property (nonatomic, strong) Function functionY;
@property (nonatomic, strong) NSString *functionYString;

- (id)initWithFunction:(NSString *)function yFunction:(NSString *)yFunction;

@end

@interface ImplicitEquation : Equation

//@property (nonatomic, strong) id <MathExpressionProtocol> expression;

@property (nonatomic, strong) ImplicitFunction implicitFunction;//only if implicit
@property (nonatomic, strong) RootImplicit implicitValues;

@end

@interface StatPlotEquation : Equation

@end

@interface Equation3D : Equation

@property (nonatomic, strong) Function2Inputs function2Inputs;

@end

