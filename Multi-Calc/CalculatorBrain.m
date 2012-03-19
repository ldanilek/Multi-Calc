//
//  CalculatorBrain.m
//  Calculator
//
//  Created by Lee Danilek on 6/23/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "CalculatorBrain.h"
#import "Equation.h"
#import "NSArray+Convenience.h"

@implementation CalculatorBrain

@synthesize radians=_radians;
@synthesize delegate=_delegate;

@synthesize operand;
@synthesize nestedParenthesis;

@synthesize functions;

- (Cartesian)cartesianCoordinateFromPolarCoordinate:(Polar)polarCoordinate {
    BOOL degrees = ![self.delegate valueForSettingTitle:@"Radians"];
    if (degrees) {
        polarCoordinate.theta*=(M_PI/180);
    }
    Cartesian cartesian;
    cartesian.x=cos(polarCoordinate.theta)*polarCoordinate.r;
    cartesian.y=sin(polarCoordinate.theta)*polarCoordinate.r;
    return cartesian;
}

- (NSMutableDictionary *)allStoredFunctions {
    NSString *documentsDirectoryPath = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) objectAtIndex:0];
    NSString *finalPath = [documentsDirectoryPath stringByAppendingPathComponent:@"SavedEquations.plist"];
    NSMutableDictionary *pListData = [NSMutableDictionary dictionaryWithContentsOfFile:finalPath];
    return pListData;
}

- (Function)fetchFunctionFromPList:(NSString *)equation {
    NSMutableDictionary *pListData = [self allStoredFunctions];
    return [pListData valueForKey:equation];
}

- (void)storeFunction:(Function)function inPListForEquation:(NSString *)equation {
    NSString *documentsDirectoryPath = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) objectAtIndex:0];
    NSString *finalPath = [documentsDirectoryPath stringByAppendingPathComponent:@"SavedEquations.plist"];
    NSMutableDictionary *pListData = [NSMutableDictionary dictionaryWithContentsOfFile:finalPath];
    [pListData setValue:function forKey:equation];
    [pListData writeToFile:finalPath atomically:NO];
}

- (Function)functionForEquation:(NSString *)equation variable:(NSString *)variable {
    Function function = [self fetchFunctionFromPList:equation];
    if (!function) {
        function=[equation analyzeFunctionForVariable:variable];
        [self storeFunction:(Function)function inPListForEquation:(NSString *)equation];
    }
    return function;
}

- (Function)functionForEquation:(Equation *)equation {
    return [self functionForEquation:equation.functionString variable:equation.variable];
}

#define EQUATIONS_ARRAY_KEY @"Array of All Equations"

- (NSArray *)equations {
    return [[self allEquations] convertToEquations];
}

- (NSArray *)equationsForType:(EquationType)equationType {
    return [[[self allEquations] filter:^BOOL(NSDictionary *equationDict) {
        Equation *equation = [Equation equationForDictionary:equationDict];
        return equation.type==equationType;
    }] convertToEquations];
}

+ (NSArray *)defaultEquations {
    return [NSArray arrayWithObjects:[[[Equation alloc] initWithFunction:@"x" variable:@"x"] archiveCopy], [[[Equation alloc] initWithFunction:@"x^3" variable:@"x"] archiveCopy], nil];
}

- (NSArray *)allEquations {
    if (![[NSUserDefaults standardUserDefaults] arrayForKey:EQUATIONS_ARRAY_KEY]) {
        [[NSUserDefaults standardUserDefaults] setObject:[self.class defaultEquations] forKey:EQUATIONS_ARRAY_KEY];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
    return [[NSUserDefaults standardUserDefaults] arrayForKey:EQUATIONS_ARRAY_KEY];
}

- (void)storeEquation:(Equation *)equation {
    NSMutableArray *currentEquations = [NSMutableArray arrayWithArray:[self allEquations]];
    [currentEquations addObject:[equation archiveCopy]];
    [[NSUserDefaults standardUserDefaults] setObject:[currentEquations copy] forKey:EQUATIONS_ARRAY_KEY];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (void)removeEquation:(Equation *)equation {
    NSMutableArray *currentEquations = [NSMutableArray arrayWithArray:[self allEquations]];
    [currentEquations removeObject:[equation archiveCopy]];
    [[NSUserDefaults standardUserDefaults] setObject:[currentEquations copy] forKey:EQUATIONS_ARRAY_KEY];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (NSArray *)graphEquations {
    return [[[self allEquations] filter:^BOOL(NSDictionary *dict) {
        return [[dict objectForKey:@"Graph"] boolValue];
    }] convertToEquations];
}

- (NSArray *)functionsForParametric:(Equation *)equation {
    if (equation.type==EquationTypeParametric) {
        Function first = [self functionForEquation:equation.functionString variable:equation.variable];
        Function second = [self functionForEquation:equation.functionYString variable:equation.variable];
        return [NSArray arrayWithObjects:first, second, nil];
    } else {
        return [self functionForEquation:equation];
    }
}

- (NSArray *)tableEquations {
    return [[self allEquations] filter:^BOOL(NSDictionary *dict) {
        return [[dict objectForKey:@"Table"] boolValue];
    }];
}

- (NSMutableArray *)functions
{
    if (!functions) {
        functions=[[NSMutableArray alloc] initWithObjects:@"", @"", @"", @"", @"", nil];
    }
    return functions;
}

#define PROCESS_SPEED 15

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
    self.operand = [expression analyzeExpressionDelegate:self.delegate];
    return operand;
}
- (id)init
{
    if (self=[super init]) {
        self.nestedParenthesis = 0;
        self.operand=value(0);
    }
    return self;
}

@end
