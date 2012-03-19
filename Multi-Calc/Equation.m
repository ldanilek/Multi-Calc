//
//  Equation.m
//  Multi-Calc
//
//  Created by Lee Danilek on 3/17/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "Equation.h"
#import "MultiCalcProtocol.h"

@implementation Equation

+ (NSString *)dependentVariableForType:(EquationType)type {
    switch (type) {
        case EquationTypeFunction:
            return @"Y";
            break;
            
        case EquationTypeParametric:
            return @"X, Y";
            break;
            
        case EquationTypePolar:
            return @"r";
            break;
            
        default:
            return @"Y";
            NSLog(@"Unrecognized equation type");
            break;
    }
}

@synthesize type=_type;

@synthesize functionYString=_functionYString;

+ (EquationType)equationTypeForTitle:(NSString *)title {
    if ([title equals:@"Function"]) {
        return EquationTypeFunction;
    } else if ([title equals:@"Parametric"]) {
        return EquationTypeParametric;
    } else if ([title equals:@"Polar"]) {
        return EquationTypePolar;
    } else {
        NSLog(@"Unrecognized Equation Type");
        return EquationTypeFunction;
    }
}

+ (Equation *)equationForDictionary:(NSDictionary *)dict {
    Equation *answer = [[Equation alloc] initWithFunction:[dict objectForKey:@"Function"] variable:[dict objectForKey:@"Variable"]];
    answer.graph=[[dict objectForKey:@"Graph"] boolValue];
    answer.table = [[dict objectForKey:@"Table"] boolValue];
    return answer;
}

- (NSDictionary *)archiveCopy {
    NSMutableDictionary *archive = [[NSMutableDictionary alloc] initWithCapacity:4];
    [archive setObject:self.functionString forKey:@"Function"];
    [archive setObject:self.variable forKey:@"Variable"];
    [archive setObject:[NSNumber numberWithBool:self.graph] forKey:@"Graph"];
    [archive setObject:[NSNumber numberWithBool:self.table] forKey:@"Table"];
    return [archive copy];
}

+ (EquationType)equationTypeForVariable:(NSString *)variable{
    if ([variable equals:@"x"]) {
        return EquationTypeFunction;
    } else if ([variable equals:@"t"]) {
        return EquationTypeParametric;
    } else if ([variable equals:THETA]) {
        return EquationTypePolar;
    } else {
        return EquationTypeFunction;
    }
}

- (id)initWithFunction:(NSString *)function variable:(NSString *)variable {
    if (self=[super init]) {
        self.type=[Equation equationTypeForVariable:variable];
        self.functionString=function;
        self.variable=variable;
        self.graph=YES;
        self.table=YES;
    }
    return self;
}

@synthesize variable=_variable;
@synthesize functionString=_functionString;
@synthesize graph=_graph;
@synthesize table=_table;

- (NSString *)description {
    return [NSString stringWithFormat:@"Equation:%@ with variable:%@. Graph:%d. Table:%d.", self.functionString, self.variable, self.graph, self.table];
}

@end
