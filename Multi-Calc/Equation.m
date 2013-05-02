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

- (ExpressionType)expression {
    if (!_expression) {
        _expression = [Expression expressionForString:self.functionString withVariables:@[self.variable]];
    }
    return _expression;
}

- (void)setExpression:(id<MathExpressionProtocol>)expression {
    self.function=nil;
    self.extrema=nil;
    self.roots=nil;
    self.slopes=nil;
    self.inflectionPoints=nil;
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
    answer.displayInfo = [[dict objectForKey:@"Display Info"] boolValue];
    ExpressionType expression = [Expression objectForArchive:[dict objectForKey:@"Expression"]];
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
    [archive setObject:[NSNumber numberWithBool:self.displayInfo] forKey:@"Display Info"];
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
        self.displayInfo=NO;
    }
    return self;
}

- initWithExpression:(ExpressionType)expression {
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
        _function=[self calculatedFunction];
    }
    return _function;
}

- (Root)yIntercepts {
    if (!_yIntercepts) _yIntercepts = [self calculatedYIntercepts];
    return _yIntercepts;
}

- (Root)roots {
    if (!_roots) _roots = [self calculatedRoots];
    return _roots;
}

- (Root)extrema {
    if (!_extrema) _extrema = [self calculatedExtrema];
    return _extrema;
}

- (Root)inflectionPoints {
    if (!_inflectionPoints) _inflectionPoints = [self calculatedInflectionPoints];
    return _inflectionPoints;
}

- (Function)slopes {
    if (!_slopes) _slopes = [self calculatedSlopes];
    return _slopes;
}

- (Root)xExtrema {
    if (!_xExtrema) _xExtrema = [self calculatedXExtrema];
    return _xExtrema;
}

- (Function)calculatedFunction {return nil;}
- (Function)calculatedSlopes {return nil;}
- (Root)calculatedInflectionPoints {return nil;}
- (Root)calculatedExtrema {return nil;}
- (Root)calculatedXExtrema {return nil;}
- (Root)calculatedRoots {return nil;}
- (Root)calculatedYIntercepts {return nil;}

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




@implementation PolarEquation

- (Function)xFunction {
    return ^(double theta) {
        return cos(theta)*self.function(theta);
    };
}

- (Function)yFunction {
    return ^(double theta) {
        return sin(theta)*self.function(theta);
    };
}

+ (NSString *)independentVariableDisplay {
    return THETA;
}

- (NSString *)functionDescription {
    return [NSString stringWithFormat:@"r=%@", self.functionString];
}

- (ParametricEquation *)parametricEquationRepresentation {
    //x = f(x)*cos(x)
    //y =
    Expression *variable = [Expression variable:self.variable];
    Expression *cosine = [Expression expressionType:OperationCosine operand:variable additionalOperands:nil];
    Expression *sine = [Expression expressionType:OperationSine operand:variable additionalOperands:nil];
    ParametricEquation *parametric = [[ParametricEquation alloc] initWithExpression:[Expression expressionType:OperationMultiply operand:self.expression additionalOperands:@[cosine]]];
    parametric.expressionY = [Expression expressionType:OperationMultiply operand:self.expression additionalOperands:@[sine]];
    return parametric;
}

- (Root)calculatedRoots {
    return [[self parametricEquationRepresentation] calculatedRoots];
}

- (Root)calculatedYIntercepts {
    return [[self parametricEquationRepresentation] calculatedYIntercepts];
}

- (Root)calculatedExtrema {
    return [[self parametricEquationRepresentation] calculatedExtrema];
}

- (Root)calculatedInflectionPoints {
    return [[self parametricEquationRepresentation] calculatedInflectionPoints];
}

- (Function)calculatedSlopes {
    return [[self parametricEquationRepresentation] slopes];
}

- (Function)calculatedFunction {
    return [self.expression functionWithVariable:self.variable];
}

- (Root)calculatedXExtrema {
    return [[self parametricEquationRepresentation] xExtrema];
}

@end



@implementation FunctionEquation

- (BOOL)fast {
    return YES;//!self.displayInfo;
}

+ (NSString *)independentVariableDisplay {
    return @"x";
}

- (NSString *)functionDescription {
    return [NSString stringWithFormat:@"Y=%@", self.functionString];
}

- (id)initWithFunction:(NSString *)function {
    if (self=[super initWithFunction:function]) {
        self.displayInfo=NO;
    }
    return self;
}

- (Function)slope {
    return [self.expression slopeWithRespectTo:self.variable];
}

- (Function)calculatedFunction {
    return [self.expression functionWithVariable:self.variable];
}

- (Root)calculatedRoots {
    return [self.expression rootWithVariable:self.variable];
}

- (Root)calculatedYIntercepts {
    Function function = [self function];
    return ^double(double guess, Precision precision) {
        return function(0);
    };
}

- (Root)calculatedExtrema {
    return [self.expression maximaAndMinimaWithIndependentVariable:self.variable];
}

- (Root)calculatedInflectionPoints {
    return [self.expression inflectionPointWithVariable:self.variable];
}

- (Function)calculatedSlopes {
    return [self.expression slopeWithRespectTo:self.variable];
}

@end




@implementation ParametricEquation

- (Function)calculatedSlopes {
    return [[self dydx] functionWithVariable:self.variable];
}
//dy/dt
- (ExpressionType)dydt {
    return [self.expressionY derivativeWithRespectTo:self.variable];
}
//dx/dt
- (ExpressionType)dxdt {
    return [self.expression derivativeWithRespectTo:self.variable];
}

//this is dy/dx, in terms of t
- (ExpressionType)dydx {
    Expression *dxOverDt = [self dxdt];
    Expression *dyOverDt = [self dydt];
    Expression *divided = [Expression expressionType:OperationMultiply operand:dyOverDt additionalOperands:@[[dxOverDt reciprocal]]];
    return divided;
}

//this is dx/dy, in terms of t
- (ExpressionType)dxdy {
    Expression *dxOverDt = [self dxdt];
    Expression *dyOverDt = [self dydt];
    Expression *divided = [Expression expressionType:OperationMultiply operand:dxOverDt additionalOperands:@[[dyOverDt reciprocal]]];
    return divided;
}

- (Function)calculatedFunction {//for graphing
    return [self.expression functionWithVariable:self.variable];
}

- (Root)calculatedExtrema {
    return [[self dydx] rootWithVariable:self.variable];
}

- (Root)calculatedXExtrema {
    return [[self dxdy] rootWithVariable:self.variable];
}

//y must be equal to 0
- (Root)calculatedRoots {
    return [self.expressionY rootWithVariable:self.variable];
}

//x must be equal to 0
- (Root)calculatedYIntercepts {
    return [self.expression rootWithVariable:self.variable];
}

- (Root)calculatedInflectionPoints {
    return [[[self dydx] derivativeWithRespectTo:self.variable] rootWithVariable:self.variable];
}

@synthesize expressionY=_expressionY;
- (ExpressionType)expressionY {//parametric only
    if (!_expressionY) {
        _expressionY=[Expression expressionForString:self.functionYString withVariables:@[self.variable]];
    }
    return _expressionY;
}
- (void)setExpressionY:(ExpressionType)expressionY {
    _expressionY=expressionY;
    if ((expressionY && ![[expressionY display] isEqualToString:self.functionYString])||(!expressionY && !self.functionYString.length)) {
        self.functionYString=nil;
    }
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
        if (_expressionY) {
            _functionYString=[self.expressionY display];
        } else {
            _functionYString = [NSString string];
        }
        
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
    if (functionYString && ![functionYString isEqualToString:[self.expressionY display]]) {
        self.expressionY=nil;
    }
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





@implementation ImplicitEquation

- (Function2Inputs)slope {
    return [self.expression slopeWithIndependentVariable:@"x" andOtherVariable:self.variable];
}

@synthesize expression=_implicitExpression;

- (ExpressionType)expression {
    if (!_implicitExpression) {
        NSString *relationship = [self.functionString relationshipString];
        if (!self.functionString.length) {
            self.functionString=relationship;
        }
        NSString *before = [self.functionString substringToIndex:[self.functionString rangeOfString:relationship].location];
        NSString *after = [self.functionString substringFromIndex:[self.functionString rangeOfString:relationship].location+1];
        _implicitExpression = [Expression expressionForString:[NSString stringWithFormat:@"(%@)-(%@)", before, after] withVariables:@[@"x", self.variable]];
    }
    return _implicitExpression;
}

- (ImplicitValue)implicitValues {
    if (!_implicitValues) {
        _implicitValues = [[self expression] implicitValueWithInput:@"x" andGuess:self.variable];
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

- (ImplicitValue2)implicitSlopes {
    return [self.expression implicitSlopeWithGuesses:@"x" :self.variable];
}

- (ImplicitValue)implicitExtrema {
    return [self.expression implicitExtremaWithGuesses:@"x" :self.variable];
}

- (ImplicitValue)implicitInflectionPoints {
    return [self.expression implicitInflectionsWithGuesses:@"x" :self.variable];
}

- (Root)calculatedRoots {
    return [self.expression implicitRootWithGuess:@"x" toBeZero:self.variable];
}

- (Root)calculatedYIntercepts {
    return [self.expression implicitRootWithGuess:self.variable toBeZero:@"x"];
}

+ (NSString *)independentVariableDisplay {
    return @"y";
}

@end

@implementation StatPlotEquation

- (NSDictionary *)archiveCopy {
    return nil;
}

@end

@implementation Equation3D

@synthesize expression=_expression3D;

- (ExpressionType)expression {
    if (!_expression3D) {
        _expression3D = [Expression expressionForString:self.functionString withVariables:@[@"x", @"y"]];
    }
    return _expression3D;
}

- (Function2Inputs)function2Inputs {
    if (!_function2Inputs) {
        _function2Inputs=[self.expression functionWithVariables:@"x" :@"y"];
    }
    return _function2Inputs;
}

+ (NSString *)independentVariableDisplay {
    return @"x,y";
}

@end

