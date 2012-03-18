//
//  CalculatorBrain.m
//  Calculator
//
//  Created by Lee Danilek on 6/23/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "CalculatorBrain.h"
#import "Equation.h"

@implementation CalculatorBrain
@synthesize delegate=_delegate;

@synthesize operand;
@synthesize nestedParenthesis;

@synthesize functions;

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

+ (NSArray *)defaultEquations {
    return [NSArray arrayWithObjects:[[Equation alloc] initWithFunction:@"x" variable:@"x"], [[Equation alloc] initWithFunction:@"x^3" variable:@"x"], nil];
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
    NSMutableArray *graphEquations = [[NSMutableArray alloc] init];
    for (NSDictionary *equation in [self allEquations]) {
        if ([[equation objectForKey:@"Graph"] boolValue]) {
            [graphEquations addObject:[Equation equationForDictionary:equation]];
        }
    }
    return [graphEquations copy];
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
    NSMutableArray *tableEquations = [[NSMutableArray alloc] init];
    for (NSDictionary *equation in [self allEquations]) {
        if ([[equation objectForKey:@"Table"] boolValue]) {
            [tableEquations addObject:[Equation equationForDictionary:equation]];
        }
    }
    return [tableEquations copy];
}

- (NSMutableArray *)functions
{
    if (!functions) {
        functions=[[NSMutableArray alloc] initWithObjects:@"", @"", @"", @"", @"", nil];
    }
    return functions;
}

#define PROCESS_SPEED 15
@synthesize radians=_radians;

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
