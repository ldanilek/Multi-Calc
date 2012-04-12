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

@implementation Equation

+ (Equation *)lineThroughPointA:(Cartesian)a andPointB:(Cartesian)b {
    double slope = (b.y-a.y)/(b.x-a.x);
    double yIntercept = -1*slope*a.x + a.y; //y-y1=m(x-x1), y=-mx1 + y
    NSString *function = [NSString stringWithFormat:@"%gx+%g", slope, yIntercept];
    Equation *line = [[Equation alloc] initWithFunction:function variable:@"x"];
    return line;
}

+ (Equation *)lineFromPointA:(Cartesian)a toPointB:(Cartesian)b {
    double changeInX = b.x-a.x;
    double changeInY = b.y-a.y;
    double initialX = a.x;
    double initialY = a.y;
    NSString *xFunction = [NSString stringWithFormat:@"%gt+%g", changeInX, initialX];
    NSString *yFunction = [NSString stringWithFormat:@"%gt+%g", changeInY, initialY];
    Equation *line = [[Equation alloc] initWithFunction:xFunction variable:@"t"];
    line.functionYString=yFunction;
    line.minDomain=0;
    line.maxDomain=1;
    return line;
}

@synthesize minDomain=_minDomain;
@synthesize maxDomain=_maxDomain;
@synthesize domainIncrement=_domainIncrement;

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

- (EquationType)typeFromVariable {
    if ([self.variable equals:@"x"]) {
        return EquationTypeFunction;
    } else if ([self.variable equals:THETA]) {
        return EquationTypePolar;
    } else if ([self.variable equals:@"t"]) {
        return EquationTypeParametric;
    } else {
        NSLog(@"Unrecognized Variable");
        return EquationTypeFunction;
    }
}

+ (UIColor *)anyColor {
    NSSet *allColors = [self colors];
    UIColor *color = [allColors anyObject];
    return color;
}

+ (NSSet *)colors {
    NSArray *allColors = [[self colorNames] allValues];
    allColors =[allColors mixUp];
    return [allColors set];
}

+ (NSDictionary *)colorNames {
    return [NSDictionary dictionaryWithObjectsAndKeys:[UIColor blueColor], @"Blue", [UIColor redColor], @"Red", [UIColor purpleColor], @"Purple", [UIColor greenColor], @"Green", [UIColor orangeColor], @"Orange", [UIColor yellowColor], @"Yellow", [UIColor blackColor], @"Black", [UIColor grayColor], @"Gray", nil];
}

+ (UIColor *)colorForName:(NSString *)colorName {
    if ([[[Equation colorNames] allKeys] containsObject:colorName]) {
        return [[Equation colorNames] objectForKey:colorName];
    } else {
        NSLog(@"Unrecognized Color");
        return [UIColor blackColor];
    }
}

+ (NSString *)nameForColor:(UIColor *)color {
    if ([[Equation colorNames] allKeysForObject:color].count) {
        return [[[Equation colorNames] allKeysForObject:color] lastObject];
    } else {
        return @"Black";
    }
}

+ (Equation *)equationForDictionary:(NSDictionary *)dict {
    Equation *answer = [[Equation alloc] initWithFunction:[dict objectForKey:@"Function"] variable:[dict objectForKey:@"Variable"]];
    answer.graph=[[dict objectForKey:@"Graph"] boolValue];
    answer.table = [[dict objectForKey:@"Table"] boolValue];
    answer.type=[answer typeFromVariable];
    answer.color=[Equation colorForName:[dict objectForKey:@"Color"]];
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
    }
    return answer;
}

- (NSDictionary *)archiveCopy {
    NSMutableDictionary *archive = [[NSMutableDictionary alloc] initWithCapacity:4];
    [archive setObject:self.functionString forKey:@"Function"];
    [archive setObject:self.variable forKey:@"Variable"];
    [archive setObject:[NSNumber numberWithBool:self.graph] forKey:@"Graph"];
    [archive setObject:[NSNumber numberWithBool:self.table] forKey:@"Table"];
    [archive setObject:[Equation nameForColor:self.color] forKey:@"Color"];
    if (self.type==EquationTypeParametric) {
        [archive setObject:self.functionYString forKey:@"FunctionY"];
    }
    [archive setObject:[NSNumber numberWithDouble:self.minDomain] forKey:@"Min Domain"];
    [archive setObject:[NSNumber numberWithDouble:self.maxDomain] forKey:@"Max Domain"];
    [archive setObject:[NSNumber numberWithDouble:self.domainIncrement] forKey:@"Domain Increment"];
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
        self.maxDomain=NIL_VALUE;
        self.minDomain=NIL_VALUE;
        self.domainIncrement=NIL_VALUE;
    }
    return self;
}

@synthesize function=_function;
@synthesize functionY=_functionY;

- (Function)function {
    if (!_function) {
        _function=[self.functionString analyzeFunctionForVariable:self.variable];
    }
    return _function;
}

- (Function)functionY {
    if (!_functionY) {
        _functionY=[self.functionYString analyzeFunctionForVariable:self.variable];
    }
    return _functionY;
}

- (UIColor *)color {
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
    } else {
        NSLog(@"Unrecognized Type");
        abort();
    }
}

- (NSString *)description {
    return [NSString stringWithFormat:@"Equation:%@ with variable:%@. Graph:%d. Table:%d. Color:%@", [self functionDescription], self.variable, self.graph, self.table, [Equation nameForColor:self.color]];
}

@end
