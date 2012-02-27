//
//  CalculatorBrain.m
//  Calculator
//
//  Created by Lee Danilek on 6/23/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "CalculatorBrain.h"

@implementation CalculatorBrain
@synthesize delegate=_delegate;
@synthesize polar=_polar;
@synthesize parametric=_parametric;

@synthesize operand;
@synthesize nestedParenthesis;
//@synthesize parsedFunctions=_parsedFunctions;

@synthesize selectorToCallOnEnter;

@synthesize functions;

@synthesize parametricValues = _parametricValues;
@synthesize polarValues=_polarValues;
@synthesize functionValues=_functionValues;
@synthesize functionNames=_functionNames;

- (void)deleteAllFunctionValues {
    _functionValues=[[NSMutableArray alloc] initWithObjects:[[NSMutableDictionary alloc] init], [[NSMutableDictionary alloc] init], [[NSMutableDictionary alloc] init], [[NSMutableDictionary alloc] init], [[NSMutableDictionary alloc] init], nil];
    _parametricValues=[[NSMutableArray alloc] initWithObjects:[[NSMutableArray alloc] init], [[NSMutableArray alloc] init], [[NSMutableArray alloc] init], [[NSMutableArray alloc] init], nil];
    _polarValues=[[NSMutableArray alloc] initWithObjects:[[NSMutableArray alloc] init], [[NSMutableArray alloc] init], [[NSMutableArray alloc] init], [[NSMutableArray alloc] init], [[NSMutableArray alloc] init], nil];
}

- (NSMutableArray *)functions
{
    if (!functions) {
        functions=[[NSMutableArray alloc] initWithObjects:@"", @"", @"", @"", @"", nil];
    }
    return functions;
}

- (NSMutableArray *)functionNames
{
    if (!_functionNames) {
        _functionNames=[[NSMutableArray alloc] initWithObjects:@"", @"", @"", @"", @"", nil];
    }
    return _functionNames;
}



- (NSMutableArray *)parametricValues {
    if (!_parametricValues) {
        _parametricValues=[[NSMutableArray alloc] initWithObjects:[[NSMutableArray alloc] init], [[NSMutableArray alloc] init], [[NSMutableArray alloc] init], [[NSMutableArray alloc] init], nil];
    }
    return _parametricValues;
}


- (NSMutableArray *)polarValues
{
    if (!_polarValues) {
        _polarValues=[[NSMutableArray alloc] initWithObjects:[[NSMutableArray alloc] init], [[NSMutableArray alloc] init], [[NSMutableArray alloc] init], [[NSMutableArray alloc] init], [[NSMutableArray alloc] init], nil];
    }
    return _polarValues;
}

- (void)functionIsMissing:(int)function xValue:(double)x {
    NSMutableDictionary *mutatableFunction = [self functionValues:function];
    [mutatableFunction setObject:[NSNumber numberWithDouble:[self function:function forX:x]] forKey:[NSNumber numberWithDouble:x]];
}



- (id)functionValues:(int)function//NSMutableArray or NSMutableDictionary
{
    int index = function-1;
    if (_parametric) {
        return [self.parametricValues objectAtIndex:index];
    } else if (_polar) {
        return [self.polarValues objectAtIndex:index];
    }
    return [self.functionValues objectAtIndex:index];
}

@synthesize tableXStep;

#define PROCESS_SPEED 15

- (int)usefulFunctions
{
    int toReturn = 0;
    for (NSString *functionString in self.functions) {
        if (functionString.length) toReturn++;
    }
    return toReturn;
}

- (NSMutableArray *)functionValues {
    if (!_functionValues) {
        _functionValues=[[NSMutableArray alloc] initWithObjects:[[NSMutableDictionary alloc] init], [[NSMutableDictionary alloc] init], [[NSMutableDictionary alloc] init], [[NSMutableDictionary alloc] init], [[NSMutableDictionary alloc] init], nil];
    }
    return _functionValues;
}

- (void)computeParametric:(int)parametric starting:(double)min ending:(double)max step:(double)tStep {
    NSMutableArray *functionToAddTo=[[NSMutableArray alloc] init];
    double total = (max+tStep-min)/tStep;
    total*=[self usefulFunctions];
    total/=PROCESS_SPEED;
    double number = 0;
    //NSString *message = [NSString stringWithFormat:@"ComputeFunction GraphValues TotalProcessCount %g", total];
    [[NSNotificationCenter defaultCenter] postNotificationName:COMPUTEFUNCTIONPROGRESS object:self userInfo:[NSDictionary dictionaryWithObjectsAndKeys:[NSNumber numberWithInt:total], TOTAL, TOTAL, PROGRESSPROPERTY, nil]];
    //[ProgramBrain sendMessage:message];
    for (double x=min; x<=(max+tStep); x+=tStep) {
        double divided = number/PROCESS_SPEED;
        if (divided==floor(divided)){
            [[NSNotificationCenter defaultCenter] postNotificationName:COMPUTEFUNCTIONPROGRESS object:self userInfo:[NSDictionary dictionaryWithObjectsAndKeys:[NSNumber numberWithInt:1], PROGRESSION, STARTINGNEXT, PROGRESSPROPERTY, nil]];
        }
        double newValue = [self function:parametric forX:x];
        [functionToAddTo addObject:[NSNumber numberWithDouble:newValue]];
        number++;
    }
    [self.parametricValues replaceObjectAtIndex:(parametric-1) withObject:[functionToAddTo copy]];
}

- (void)computePolar:(int)polar starting:(double)min ending:(double)max step:(double)thetaStep {
    NSMutableArray *functionToAddTo=[[NSMutableArray alloc] init];
    double total = (max+thetaStep-min)/thetaStep;
    total*=[self usefulFunctions];
    total/=PROCESS_SPEED;
    double number = 0;
    //NSString *message = [NSString stringWithFormat:@"ComputeFunction GraphValues TotalProcessCount %g", total];
    //[ProgramBrain sendMessage:message];
    [[NSNotificationCenter defaultCenter] postNotificationName:COMPUTEFUNCTIONPROGRESS object:self userInfo:[NSDictionary dictionaryWithObjectsAndKeys:[NSNumber numberWithInt:total], TOTAL, TOTAL, PROGRESSPROPERTY, nil]];
    for (double x=min; x<=(max+thetaStep); x+=thetaStep) {
        double divided = number/PROCESS_SPEED;
        if (divided==floor(divided)){
            [[NSNotificationCenter defaultCenter] postNotificationName:COMPUTEFUNCTIONPROGRESS object:self userInfo:[NSDictionary dictionaryWithObjectsAndKeys:[NSNumber numberWithInt:1], PROGRESSION, STARTINGNEXT, PROGRESSPROPERTY, nil]];
            //[ProgramBrain sendMessage:[NSString stringWithFormat:@"ComputeFunction GraphValues Starting Next"]];
        }
        double newValue = [self function:polar forX:x];
        [functionToAddTo addObject:[NSNumber numberWithDouble:newValue]];
        number++;
    }
    [self.polarValues replaceObjectAtIndex:(polar-1) withObject:[functionToAddTo copy]];
}

- (void)compute:(int)function starting:(double)min ending:(double)max step:(double)xStep {
    if (_parametric) {
        [self computeParametric:(int)function starting:min ending:max step:xStep];
        return;
    }
    if (_polar) {
        [self computePolar:function starting:min ending:max step:xStep];
        return;
    }
    [self computeFunction:function starting:min ending:max step:xStep];
}


- (void)computeFunction:(int)function starting:(double)min ending:(double)max step:(double)xStep//range loc min length max
{
    NSMutableDictionary *functionToAddTo=[[NSMutableDictionary alloc] init];
    double total = (max+xStep-min)/xStep;
    total*=[self usefulFunctions];
    total/=PROCESS_SPEED;
    double number = 0;
    //NSString *message = [NSString stringWithFormat:@"ComputeFunction GraphValues TotalProcessCount %g", total];
    //[ProgramBrain sendMessage:message];
    [[NSNotificationCenter defaultCenter] postNotificationName:COMPUTEFUNCTIONPROGRESS object:self userInfo:[NSDictionary dictionaryWithObjectsAndKeys:[NSNumber numberWithInt:total], TOTAL, TOTAL, PROGRESSPROPERTY, nil]];
    for (double x=min; x<=(max+xStep); x+=xStep) {
        double divided = number/PROCESS_SPEED;
        if (divided==floor(divided)){
            [[NSNotificationCenter defaultCenter] postNotificationName:COMPUTEFUNCTIONPROGRESS object:self userInfo:[NSDictionary dictionaryWithObjectsAndKeys:[NSNumber numberWithInt:1], PROGRESSION, STARTINGNEXT, PROGRESSPROPERTY, nil]];
            //[ProgramBrain sendMessage:[NSString stringWithFormat:@"ComputeFunction GraphValues Starting Next"]];
        }
        double newValue = [self function:function forX:x];
        [functionToAddTo setObject:[NSNumber numberWithDouble:newValue] forKey:[NSNumber numberWithDouble:x]];
        number++;
    }
    [self.functionValues replaceObjectAtIndex:(function-1) withObject:functionToAddTo];
}

@synthesize variableName=_variableName;
- (void)setVariable {
    _variableName = @"x";
    if (_parametric) _variableName=@"t";
    if (_polar) _variableName=@"θ";
}


@synthesize radians=_radians;

- (double)function:(int)function forX:(double)x
{
    NSString *functionString = [self.functions objectAtIndex:(function-1)];
    if ([functionString isEqualToString:@""]) return NIL_VALUE;
    return [functionString analyzeFunctionWithVariable:self.variableName ofValue:x radians:_radians];
}

- (void)deleteCharacter:(NSString *)character
{
    if ([character isEqualToString:@"("]) {
        nestedParenthesis--;
    } else if ([character isEqualToString:@")"]) {
        nestedParenthesis++;
    }
}

- (NumberValue)computeExpression:(NSString *)expression
{
    while (nestedParenthesis>0) {
        expression = [expression stringByAppendingString:@")"];
        nestedParenthesis--;
    }
    while (nestedParenthesis<0) {
        expression = [@"(" stringByAppendingString:expression];
        nestedParenthesis++;
    }
    if (self.selectorToCallOnEnter == @selector(maybeAnalyzeInput:)) {
        self.operand = [expression analyzeExpressionDelegate:self.delegate];
    }
    return operand;
}

- (void)dealloc
{
    [[NSUserDefaults standardUserDefaults] setObject:[self.functions objectAtIndex:0] forKey:@"FunctionOne"];
    [[NSUserDefaults standardUserDefaults] setObject:[self.functions objectAtIndex:1] forKey:@"FunctionTwo"];
    [[NSUserDefaults standardUserDefaults] setObject:[self.functions objectAtIndex:2] forKey:@"FunctionThree"];
    [[NSUserDefaults standardUserDefaults] setObject:[self.functions objectAtIndex:3] forKey:@"FunctionFour"];
    [[NSUserDefaults standardUserDefaults] setObject:[self.functions objectAtIndex:4] forKey:@"FunctionFive"];
    //[super dealloc];
}

- (id)init
{
    if (self=[super init]) {
        self.nestedParenthesis = 0;
        self.operand=value(0);
        self.selectorToCallOnEnter=nil;
        if ([[NSUserDefaults standardUserDefaults] objectForKey:@"FunctionOne"]) {
            [self.functions replaceObjectAtIndex:0 withObject:[[NSUserDefaults standardUserDefaults] objectForKey:@"FunctionOne"]];
            [self.functions replaceObjectAtIndex:2 withObject:[[NSUserDefaults standardUserDefaults] objectForKey:@"FunctionThree"]];
            [self.functions replaceObjectAtIndex:1 withObject:[[NSUserDefaults standardUserDefaults] objectForKey:@"FunctionTwo"]];
            [self.functions replaceObjectAtIndex:4 withObject:[[NSUserDefaults standardUserDefaults] objectForKey:@"FunctionFive"]];
            [self.functions replaceObjectAtIndex:3 withObject:[[NSUserDefaults standardUserDefaults] objectForKey:@"FunctionFour"]];
        }
    }
    return self;
}

@synthesize startingTableX;
@synthesize tableFunction;



@end
