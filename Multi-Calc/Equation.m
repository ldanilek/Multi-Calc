//
//  Equation.m
//  Multi-Calc
//
//  Created by Lee Danilek on 3/17/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "Equation.h"
#import "MultiCalcProtocol.h"
#import "NSArray+Convenience.h"
#import "UIColor+Convenience.h"
#import "NumberValue.h"
#import "Expression.h"
#import "NSString+ConvenienceString.h"
#import "NSString+MathematicAnalyzation.h"

#import "FunctionEquation.h"
#import "PolarEquation.h"
#import "ParametricEquation.h"
#import "ImplicitEquation.h"
#import "StatPlotEquation.h"

@implementation Equation

- (BOOL)fast {
    return NO;
}

- (BOOL)isEqualToEquation:(Equation *)equation {
    BOOL functionSame = [self.functionString equals:equation.functionString];
    BOOL colorSame = [self.color equalToColor:equation.color];
    BOOL variableSame = [self.variable equals:equation.variable];
    BOOL graphSame = self.graph==equation.graph;
    BOOL tableSame = self.table==equation.table;
    BOOL all = functionSame&&colorSame&&variableSame&&graphSame&&tableSame;
    return all;
}

@synthesize expression=_expression;

- (id <MathExpressionProtocol>)expression {
    if (!_expression) {
        _expression = [Expression expressionForString:self.functionString withVariables:@[self.variable]];
    }
    return _expression;
}

- (void)setExpression:(id<MathExpressionProtocol>)expression {
    _expression=expression;
}

+ (Equation *)lineThroughPointA:(NumberCoordinate *)a andPointB:(NumberCoordinate *)b {
    double slope = (b.y.value-a.y.value)/(b.x.value-a.x.value);
    double yIntercept = -1*slope*a.x.value + a.y.value; //y-y1=m(x-x1), y=-mx1 + y
    NSString *function = [NSString stringWithFormat:@"%gx+%g", slope, yIntercept];
    Equation *line = [[FunctionEquation alloc] initWithFunction:function];
    return line;
}

+ (Equation *)lineFromPointA:(NumberCoordinate *)a toPointB:(NumberCoordinate *)b {
    
    return [ParametricEquation lineFromPointA:a toPointB:b];
}

+ (Class)classForTitle:(NSString *)title {
    if ([title equals:@"Function"]) {
        return [FunctionEquation class];
    } else if ([title equals:@"Parametric"]) {
        return [ParametricEquation class];
    } else if ([title equals:@"Polar"]) {
        return [PolarEquation class];
    } else if ([title equals:@"Implicit"]) {
        return [ImplicitEquation class];
    } else if ([title equals:@"Statistics Plot"]) {
        return [StatPlotEquation class];
    } else {
        NSLog(@"Unrecognized Equation Type");
        return [FunctionEquation class];
    }
}

+ (Equation *)equationForDictionary:(NSDictionary *)dict {
    NSString *variable = [dict objectForKey:@"Variable"];
    NSString *functionString = [dict objectForKey:@"Function"];
    Equation *answer;
    if ([variable isEqualToString:@"x"]) {
        answer=[[FunctionEquation alloc] initWithFunction:functionString];
    } else if ([variable isEqualToString:@"y"]) {
        answer = [[ImplicitEquation alloc] initWithFunction:functionString];
    } else if ([variable isEqualToString:@"t"]) {
        answer = [[ParametricEquation alloc] initWithFunction:functionString yFunction:[dict objectForKey:@"FunctionY"]];
    } else if ([variable isEqualToString:THETA]) {
        answer = [[PolarEquation alloc] initWithFunction:functionString];
    }
    answer.graph=[[dict objectForKey:@"Graph"] boolValue];
    answer.table = [[dict objectForKey:@"Table"] boolValue];
    answer.color=[UIColor colorForName:[dict objectForKey:@"Color"]];
    NSNumber *minDomain = [dict objectForKey:@"Min Domain"];//domain values are accessed separately in case dict has no values for these keys
    NSNumber *maxDomain = [dict objectForKey:@"Max Domain"];
    NSNumber *domainIncrement = [dict objectForKey:@"Domain Increment"];
    if (minDomain) {
        answer.minDomain=[minDomain doubleValue];
        answer.maxDomain=[maxDomain doubleValue];
        answer.domainIncrement=[domainIncrement doubleValue];
    } else {
        answer.minDomain=DEFAULT_EQUATION_BOUNDS_VALUE;
        answer.maxDomain=DEFAULT_EQUATION_BOUNDS_VALUE;
        answer.domainIncrement=DEFAULT_EQUATION_BOUNDS_VALUE;
    }
    id <MathExpressionProtocol> expression = [Expression objectForArchive:[dict objectForKey:@"Expression"]];
    answer.expression=expression;
    return answer;
}

- (NSDictionary *)archiveCopy {
    NSMutableDictionary *archive = [[NSMutableDictionary alloc] initWithCapacity:4];
    [archive setObject:self.functionString forKey:@"Function"];
    [archive setObject:self.variable forKey:@"Variable"];
    [archive setObject:[NSNumber numberWithBool:self.graph] forKey:@"Graph"];
    [archive setObject:[NSNumber numberWithBool:self.table] forKey:@"Table"];
    [archive setObject:[self.color name] forKey:@"Color"];
    [archive setObject:[NSNumber numberWithDouble:self.minDomain] forKey:@"Min Domain"];
    [archive setObject:[NSNumber numberWithDouble:self.maxDomain] forKey:@"Max Domain"];
    [archive setObject:[NSNumber numberWithDouble:self.domainIncrement] forKey:@"Domain Increment"];
    [archive setObject:[self.expression archiveCopy] forKey:@"Expression"];
    return [archive copy];
}

- (void)setFunctionString:(NSString *)functionString {
    _functionString=functionString;
    self.expression=nil;
}

- (id)initWithFunction:(NSString *)function {
    if (self=[super init]) {
        self.functionString=function;
        self.graph=YES;
        self.table=YES;
        self.variable=[self.class independentVariableDisplay];
        self.color=[UIColor blackColor];
        self.maxDomain=DEFAULT_EQUATION_BOUNDS_VALUE;
        self.minDomain=DEFAULT_EQUATION_BOUNDS_VALUE;
        self.domainIncrement=DEFAULT_EQUATION_BOUNDS_VALUE;
    }
    return self;
}

- initWithExpression:(id <MathExpressionProtocol>)expression {
    if (self=[self initWithFunction:[expression display]]) {
        if (!expression) return nil;
        self.expression=expression;
        self.variable=[expression independentVariable];
    }
    return self;
}

- (id)copyWithZone:(NSZone *)zone {
    Equation *equation = [Equation equationForDictionary:[self archiveCopy]];
    return equation;
}

- (Function)function {
    if (!_function) {
        _function=[self.expression functionWithVariable:self.variable];
    }
    return _function;
}

+ (NSString *)independentVariableDisplay {
    return nil;
}

- (id)color {
    if (!_color) {
        _color=[UIColor blackColor];
    }
    return _color;
}

@synthesize color=_color;
@synthesize variable=_variable;
@synthesize functionString=_functionString;
@synthesize graph=_graph;
@synthesize table=_table;

- (NSString *)functionDescription {
    return nil;
}

- (NSString *)description {
    return [NSString stringWithFormat:@"Equation:%@ with variable:%@. Graph:%d. Table:%d. Color:%@", [self functionDescription], self.variable, self.graph, self.table, [self.color name]];
}

@end
