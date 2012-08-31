//
//  FunctionEquation.m
//  Multi-Calc
//
//  Created by Lee Danilek on 8/31/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "FunctionEquation.h"

@implementation FunctionEquation

- (BOOL)fast {
    return YES;
}

+ (NSString *)independentVariableDisplay {
    return @"x";
}

- (NSString *)functionDescription {
    return [NSString stringWithFormat:@"Y=%@", self.functionString];
}

@end
