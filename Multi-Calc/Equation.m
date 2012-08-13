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

@implementation Equation

- (BOOL)fast {
    return (self.type==EquationTypeFunction);
}

@synthesize implicitValues = _implicitValues;

- (BOOL)isEqualToEquation:(Equation *)equation {
    BOOL functionSame = [self.functionString equals:equation.functionString];
    BOOL colorSame = [self.color equalToColor:equation.color];
    BOOL variableSame = [self.variable equals:equation.variable];
    BOOL functionYSame = [self.functionYString equals:equation.functionYString]||(!self.functionYString&&!equation.functionYString);
    BOOL graphSame = self.graph==equation.graph;
    BOOL tableSame = self.table==equation.table;
    BOOL all = functionSame&&colorSame&&variableSame&&functionYSame&&graphSame&&tableSame;
    return all;
}

@synthesize expression=_expression;

- (id <MathExpressionProtocol>)expression {
    if (!_expression) {
        if (self.type==EquationTypeImplicit) {
            NSString *relationship = [self.functionString relationshipString];
            NSString *before = [self.functionString substringToIndex:[self.functionString rangeOfString:relationship].location];
            NSString *after = [self.functionString substringFromIndex:[self.functionString rangeOfString:relationship].location+1];
            _expression = [Expression expressionForString:[NSString stringWithFormat:@"(%@)-(%@)", before, after] withVariables:@[@"x", self.variable]];
        } else {
            _expression = [Expression expressionForString:self.functionString withVariables:@[self.variable]];
        }
    }
    return _expression;
}

- (id <MathExpressionProtocol>)expressionY {//parametric only
    if (!_expressionY) {
        _expressionY=[Expression expressionForString:self.functionYString withVariables:@[self.variable]];
    }
    return _expressionY;
}

- (RootImplicit)implicitValues {
    if (!_implicitValues) {
        _implicitValues = [[self expression] rootWithInput:@"x" andGuess:self.variable];
    }
    return _implicitValues;
}

+ (Equation *)lineThroughPointA:(NumberCoordinate *)a andPointB:(NumberCoordinate *)b {
    double slope = (b.y.value-a.y.value)/(b.x.value-a.x.value);
    double yIntercept = -1*slope*a.x.value + a.y.value; //y-y1=m(x-x1), y=-mx1 + y
    NSString *function = [NSString stringWithFormat:@"%gx+%g", slope, yIntercept];
    Equation *line = [[Equation alloc] initWithFunction:function variable:@"x"];
    return line;
}

+ (Equation *)lineFromPointA:(NumberCoordinate *)a toPointB:(NumberCoordinate *)b {
    double changeInX = b.x.value-a.x.value;
    double changeInY = b.y.value-a.y.value;
    double initialX = a.x.value;
    double initialY = a.y.value;
    NSString *xFunction = [NSString stringWithFormat:@"%@t+%@", [NSString displayOfDouble:changeInX], [NSString displayOfDouble:initialX]];
    NSString *yFunction = [NSString stringWithFormat:@"%@t+%@", [NSString displayOfDouble:changeInY], [NSString displayOfDouble:initialY]];
    Equation *line = [[Equation alloc] initWithFunction:xFunction variable:@"t"];
    line.functionYString=yFunction;
    line.minDomain=0;
    line.maxDomain=1;
    return line;
}

@synthesize minDomain=_minDomain;
@synthesize maxDomain=_maxDomain;
@synthesize domainIncrement=_domainIncrement;

+ (NSString *)dependentVariableDisplayForType:(EquationType)type {
    switch (type) {
        case EquationTypeFunction:
            return @"Y =";
            break;
            
        case EquationTypeParametric:
            return @"X, Y =";
            break;
            
        case EquationTypePolar:
            return @"r =";
            break;
            
        case EquationTypeImplicit:
            return @"x < y";
            
            
        default:
            return @"Y =";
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
    } else if ([title equals:@"Implicit"]) {
        return EquationTypeImplicit;
    } else {
        NSLog(@"Unrecognized Equation Type");
        return EquationTypeFunction;
    }
}

- (EquationType)typeFromVariable {
    if ([self.variable equals:@"x"]) {
        return EquationTypeFunction;
    } else if ([self.variable equals:THETA]) {
        return EquationTypePolar;
    } else if ([self.variable equals:@"t"]) {
        return EquationTypeParametric;
    } else if ([self.variable equals:@"y"]) {
        return EquationTypeImplicit;
    } else {
        NSLog(@"Unrecognized Variable");
        return EquationTypeFunction;
    }
}

+ (Equation *)equationForDictionary:(NSDictionary *)dict {
    Equation *answer = [[Equation alloc] initWithFunction:[dict objectForKey:@"Function"] variable:[dict objectForKey:@"Variable"]];
    answer.graph=[[dict objectForKey:@"Graph"] boolValue];
    answer.table = [[dict objectForKey:@"Table"] boolValue];
    answer.type=[answer typeFromVariable];
    answer.color=[UIColor colorForName:[dict objectForKey:@"Color"]];
    if (answer.type==EquationTypeParametric) {
        answer.functionYString=[dict objectForKey:@"FunctionY"];
    }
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
    if (self.type==EquationTypeParametric) {
        [archive setObject:self.functionYString forKey:@"FunctionY"];
    }
    [archive setObject:[NSNumber numberWithDouble:self.minDomain] forKey:@"Min Domain"];
    [archive setObject:[NSNumber numberWithDouble:self.maxDomain] forKey:@"Max Domain"];
    [archive setObject:[NSNumber numberWithDouble:self.domainIncrement] forKey:@"Domain Increment"];
    [archive setObject:[self.expression archiveCopy] forKey:@"Expression"];
    return [archive copy];
}

+ (EquationType)equationTypeForVariable:(NSString *)variable{
    if ([variable equals:@"x"]) {
        return EquationTypeFunction;
    } else if ([variable equals:@"t"]) {
        return EquationTypeParametric;
    } else if ([variable equals:THETA]) {
        return EquationTypePolar;
    } else if ([variable equals:@"y"]) {//implicit
        return EquationTypeImplicit;
    } else {
        return EquationTypeFunction;
    }
}

+ (NSString *)variableForType:(EquationType)type {
    switch (type) {
        case EquationTypeFunction:
            return @"x";
            break;
            
        case EquationTypeParametric:
            return @"t";
            break;
            
        case EquationTypePolar:
            return THETA;
            break;
            
        case EquationTypeImplicit:
            return @"y";
            break;
            
        default:
            NSLog(@"Unrecognized Type");
            abort();
            break;
    }
}

- (id)initWithFunction:(NSString *)function variable:(NSString *)variable {
    if (self=[super init]) {
        self.type=[Equation equationTypeForVariable:variable];
        self.functionString=function;
        self.variable=variable;
        self.graph=YES;
        self.table=YES;
        self.color=[UIColor blackColor];
        if (self.type==EquationTypeParametric) {
            self.functionYString = @"";
        }
        self.maxDomain=DEFAULT_EQUATION_BOUNDS_VALUE;
        self.minDomain=DEFAULT_EQUATION_BOUNDS_VALUE;
        self.domainIncrement=DEFAULT_EQUATION_BOUNDS_VALUE;
    }
    return self;
}

- initWithExpression:(id <MathExpressionProtocol>)expression {
    if (self=[self initWithFunction:[expression display] variable:[expression independentVariable]]) {
        if (!expression) return nil;
        self.expression=expression;
    }
    return self;
}

@synthesize function=_function;
@synthesize implicitFunction=_implicitFunction;
@synthesize functionY=_functionY;

- (id)copyWithZone:(NSZone *)zone {
    Equation *equation = [Equation equationForDictionary:[self archiveCopy]];
    return equation;
}

- (Function)function {
    if (!_function) {
        //_function=[self.functionString analyzeFunctionForVariable:self.variable];
        _function=[self.expression functionWithVariable:self.variable];
    }
    return _function;
}

- (ImplicitFunction)implicitFunction {
    if (!_implicitFunction) {
        _implicitFunction=[self.functionString analyzeImplicitFunctionForVariable:@"x" andVariable:self.variable];
    }
    return _implicitFunction;
}

- (Function)functionY {
    if (!_functionY) {
        _functionY=[self.expressionY functionWithVariable:self.variable];//variale is t
        //_functionY=[self.functionYString analyzeFunctionForVariable:self.variable];
    }
    return _functionY;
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
    if (self.type==EquationTypeParametric) {
        return [NSString stringWithFormat:@"X=%@, Y=%@", self.functionString, self.functionYString];
    } else if (self.type==EquationTypeFunction) {
        return [NSString stringWithFormat:@"Y=%@", self.functionString];
    } else if (self.type==EquationTypePolar) {
        return [NSString stringWithFormat:@"r=%@", self.functionString];
    } else if (self.type==EquationTypeImplicit) {
        return self.functionString;
    } else {
        NSLog(@"Unrecognized Type");
        abort();
    }
}

- (NSString *)description {
    return [NSString stringWithFormat:@"Equation:%@ with variable:%@. Graph:%d. Table:%d. Color:%@", [self functionDescription], self.variable, self.graph, self.table, [self.color name]];
}

@end
