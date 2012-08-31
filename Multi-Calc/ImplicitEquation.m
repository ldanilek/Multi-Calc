//
//  ImplicitEquation.m
//  Multi-Calc
//
//  Created by Lee Danilek on 8/31/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "ImplicitEquation.h"
#import "Expression.h"

@implementation ImplicitEquation

@synthesize expression=_expression;

- (id <MathExpressionProtocol>)expression {
    if (!_expression) {
        NSString *relationship = [self.functionString relationshipString];
        if (!self.functionString.length) {
            self.functionString=relationship;
        }
        NSString *before = [self.functionString substringToIndex:[self.functionString rangeOfString:relationship].location];
        NSString *after = [self.functionString substringFromIndex:[self.functionString rangeOfString:relationship].location+1];
        _expression = [Expression expressionForString:[NSString stringWithFormat:@"(%@)-(%@)", before, after] withVariables:@[@"x", self.variable]];
    }
    return _expression;
}

- (RootImplicit)implicitValues {
    if (!_implicitValues) {
        _implicitValues = [[self expression] rootWithInput:@"x" andGuess:self.variable];
    }
    return _implicitValues;
}

- (ImplicitFunction)implicitFunction {
    if (!_implicitFunction) {
        _implicitFunction=[self.functionString analyzeImplicitFunctionForVariable:@"x" andVariable:self.variable];
    }
    return _implicitFunction;
}

- (NSString *)functionDescription {
    return self.functionString;
}


+ (NSString *)independentVariableDisplay {
    return @"y";
}

@end
