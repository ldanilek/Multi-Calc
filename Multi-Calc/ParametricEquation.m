//
//  ParametricEquation.m
//  Multi-Calc
//
//  Created by Lee Danilek on 8/31/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "ParametricEquation.h"
#import "Expression.h"
#import "NumberValue.h"
#import "NSString+ConvenienceString.h"
#import "NSString+MathematicAnalyzation.m"

@implementation ParametricEquation

- (id <MathExpressionProtocol>)expressionY {//parametric only
    if (!_expressionY) {
        _expressionY=[Expression expressionForString:self.functionYString withVariables:@[self.variable]];
    }
    return _expressionY;
}

- (BOOL)isEqualToEquation:(ParametricEquation *)equation {
    BOOL supers = [super isEqualToEquation:equation];
    if (![self isKindOfClass:[equation class]]) {//different classes
        return NO;
    }
    BOOL functionYSame = [self.functionYString isEqualToString:equation.functionYString];
    return functionYSame&&supers;
}

- (id)initWithFunction:(NSString *)function {
    if (self=[self initWithFunction:function yFunction:[NSString string]]) {
        
    }
    return self;
}

- (id)initWithFunction:(NSString *)function yFunction:(NSString *)yFunction {
    if (self=[super initWithFunction:function]) {
        self.functionYString=yFunction;
    }
    return self;
}

- (NSString *)functionDescription {
    return [NSString stringWithFormat:@"X=%@, Y=%@", self.functionString, self.functionYString];
}

- (Function)functionY {
    if (!_functionY) {
        _functionY=[self.expressionY functionWithVariable:self.variable];//variale is t
        //_functionY=[self.functionYString analyzeFunctionForVariable:self.variable];
    }
    return _functionY;
}

@synthesize functionYString=_functionYString;

- (NSString *)functionYString {
    if (!_functionYString) {
        _functionYString=[NSString string];
    }
    return _functionYString;
}

- (NSDictionary *)archiveCopy {
    NSMutableDictionary *archive = [[super archiveCopy] mutableCopy];
    [archive setObject:self.functionYString forKey:@"FunctionY"];
    return [archive copy];
}

- (void)setFunctionYString:(NSString *)functionYString {
    _functionYString=functionYString;
    self.expressionY=nil;
}

+ (NSString *)independentVariableDisplay {
    return @"t";
}

+ (Equation *)lineFromPointA:(NumberCoordinate *)a toPointB:(NumberCoordinate *)b {
    double changeInX = b.x.value-a.x.value;
    double changeInY = b.y.value-a.y.value;
    double initialX = a.x.value;
    double initialY = a.y.value;
    NSString *xFunction = [NSString stringWithFormat:@"%@t+%@", [NSString displayOfDouble:changeInX], [NSString displayOfDouble:initialX]];
    NSString *yFunction = [NSString stringWithFormat:@"%@t+%@", [NSString displayOfDouble:changeInY], [NSString displayOfDouble:initialY]];
    ParametricEquation *line = [[ParametricEquation alloc] initWithFunction:xFunction yFunction:yFunction];
    line.minDomain=0;
    line.maxDomain=1;
    return line;
}

@end
