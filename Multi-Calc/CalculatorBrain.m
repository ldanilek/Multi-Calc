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
#import "Setting.h"
#import "UIColor+Convenience.h"

@interface CalculatorBrain ()

@end

@implementation CalculatorBrain

@synthesize operand;
@synthesize nestedParenthesis;

- (Cartesian)cartesianCoordinateFromPolarCoordinate:(Polar)polarCoordinate {
    Cartesian cartesian;
    cartesian.x=cos(polarCoordinate.theta)*polarCoordinate.r;
    cartesian.y=sin(polarCoordinate.theta)*polarCoordinate.r;
    return cartesian;
}

- (Function)functionForEquation:(NSString *)equation variable:(NSString *)variable {
    Function function = [equation analyzeFunctionForVariable:variable];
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
    Equation *x = [[Equation alloc] initWithFunction:@"x" variable:@"x"];
    Equation *xcubed = [[Equation alloc] initWithFunction:@"x^3" variable:@"x"];
    xcubed.color=[UIColor blueColor];
    Equation *tangent = [[Equation alloc] initWithFunction:@"tan(x)" variable:@"x"];
    tangent.color=[UIColor yellowColor];
    Equation *sidewaysParabola = [[Equation alloc] initWithFunction:@"t²" variable:@"t"];
    sidewaysParabola.functionYString=@"t/3";
    sidewaysParabola.color=[UIColor redColor];
    Equation *circle = [[Equation alloc] initWithFunction:@"sin(t)" variable:@"t"];
    circle.functionYString=@"cos(t)";
    circle.color=[UIColor orangeColor];
    Equation *spiral = [[Equation alloc] initWithFunction:THETA variable:THETA];
    spiral.color=[UIColor greenColor];
    Equation *ellipse = [[Equation alloc] initWithFunction:@"(x-5)^2/4+(y-4)^2/9≤1" variable:@"y"];
    ellipse.color=[UIColor blackColor];
    
    return [NSArray arrayWithObjects:[x archiveCopy], [xcubed archiveCopy], [tangent archiveCopy], [sidewaysParabola archiveCopy], [circle archiveCopy], [spiral archiveCopy], [ellipse archiveCopy], nil];
}

- (NSArray *)allEquations {
    if (![[NSUserDefaults standardUserDefaults] arrayForKey:EQUATIONS_ARRAY_KEY]) {
        [[NSUserDefaults standardUserDefaults] setObject:[self.class defaultEquations] forKey:EQUATIONS_ARRAY_KEY];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
    return [[NSUserDefaults standardUserDefaults] arrayForKey:EQUATIONS_ARRAY_KEY];
}

- (void)replaceEquation:(Equation *)oldEquation withEquation:(Equation *)newEquation {
    if (oldEquation.functionString.length||![[oldEquation.color name] equals:@"Black"]||oldEquation.type!=EquationTypeFunction) {
        NSMutableArray *currentEquations = [NSMutableArray arrayWithArray:[self allEquations]];
        NSDictionary *hashableOldEquation = [oldEquation archiveCopy];
        NSDictionary *hashableNewEquation = [newEquation archiveCopy];
        int indexOfOld = [currentEquations indexOfObject:hashableOldEquation];
        [currentEquations replaceObjectAtIndex:indexOfOld withObject:hashableNewEquation];
        [[NSUserDefaults standardUserDefaults] setObject:[currentEquations copy] forKey:EQUATIONS_ARRAY_KEY];
        [[NSUserDefaults standardUserDefaults] synchronize];
    } else {
        [self storeEquation:newEquation];
    }
}

- (void)storeEquation:(Equation *)equation {
    NSMutableArray *currentEquations = [NSMutableArray arrayWithArray:[self allEquations]];
    [currentEquations addObject:[equation archiveCopy]];
    [[NSUserDefaults standardUserDefaults] setObject:[currentEquations copy] forKey:EQUATIONS_ARRAY_KEY];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (void)removeEquationDictionary:(NSDictionary *)equationDictionary {
    NSMutableArray *currentEquations = [NSMutableArray arrayWithArray:[self allEquations]];
    NSDictionary *archive = equationDictionary;//new version
    
    [currentEquations removeObject:archive];
    
    [[NSUserDefaults standardUserDefaults] setObject:[currentEquations copy] forKey:EQUATIONS_ARRAY_KEY];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (void)removeEquation:(Equation *)equation {
    [self removeEquationDictionary:[equation archiveCopy]];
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
        return [NSArray arrayWithObject:[self functionForEquation:equation]];
    }
}

- (NSArray *)tableEquations {
    return [[[self allEquations] filter:^BOOL(NSDictionary *dict) {
        Equation *equation = [Equation equationForDictionary:dict];
        if (equation.type!=EquationTypeImplicit) {
            return equation.table;
        }
        return NO;
    }] reverseArray];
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

- (NumberValue *)computeExpression:(NSString *)expression
{
    while (nestedParenthesis>0) {
        expression = [expression stringByAppendingString:@")"];
        nestedParenthesis--;
    }
    while (nestedParenthesis<0) {
        expression = [@"(" stringByAppendingString:expression];
        nestedParenthesis++;
    }
    self.operand = [expression analyzeExpression];
    return operand;
}
#define SHOULD_NOT_CHANGE_EQUATION_DICTIONARY @"Shouldn't change equations"

- (id)init
{
    if (self=[super init]) {
        BOOL shouldChangeEquations = [[NSUserDefaults standardUserDefaults] boolForKey:SHOULD_NOT_CHANGE_EQUATION_DICTIONARY];
        if (!shouldChangeEquations) {
            NSMutableArray *equationsToAdd=[NSMutableArray array];
            for (NSDictionary *equationDictionary in [self allEquations]) {
                [self removeEquationDictionary:equationDictionary];
                Equation *updatedEquation = [Equation equationForDictionary:equationDictionary];
                [equationsToAdd addObject:updatedEquation];
            }
            for (Equation *equation in equationsToAdd) {
                [self storeEquation:equation];
            }
        }
        self.nestedParenthesis = 0;
        self.operand=[NumberValue value:0];
    }
    return self;
}

@end
