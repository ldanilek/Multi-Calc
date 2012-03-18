//
//  Equation.m
//  Multi-Calc
//
//  Created by Lee Danilek on 3/17/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "Equation.h"

@implementation Equation

@synthesize type=_type;

@synthesize functionYString=_functionYString;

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

- (id)initWithFunction:(NSString *)function variable:(NSString *)variable {
    if (self=[super init]) {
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

@end
