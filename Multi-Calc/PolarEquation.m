//
//  PolarEquation.m
//  Multi-Calc
//
//  Created by Lee Danilek on 8/31/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "PolarEquation.h"
#import "MultiCalcProtocol.h"

@implementation PolarEquation

+ (NSString *)independentVariableDisplay {
    return THETA;
}

- (NSString *)functionDescription {
    return [NSString stringWithFormat:@"r=%@", self.functionString];
}

@end
