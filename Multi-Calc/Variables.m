//
//  Variables.m
//  Multi-Calc
//
//  Created by Lee Danilek on 4/7/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "Variables.h"
#import "NSString+MathematicAnalyzation.h"

@implementation Variables

+ (void)setStarterVariables {
    NumberValue theta=value(42);
    theta.unit=Degree;
    NSDictionary *starter = [NSDictionary dictionaryWithObjectsAndKeys:[NSString displayOfValue:value(.35)], @"tax", [NSString displayOfValue:value(.15)], @"tip", [NSString displayOfValue:value(42)], @"X", [NSString displayOfValue:value(42)], @"Ans", [NSString displayOfValue:theta], THETA, nil];
    [[NSUserDefaults standardUserDefaults] setObject:starter forKey:@"Variables"];
}

+ (NSDictionary *)variables {
    if (![[NSUserDefaults standardUserDefaults] dictionaryForKey:@"Variables"]) {
        [self setStarterVariables];
    }
    return [[NSUserDefaults standardUserDefaults] dictionaryForKey:@"Variables"];
}

+ (NSDictionary *)constants {
    double(^scientificnotation)(double, int) = ^(double P, int E) {
        return P*pow(10, E);
    };
    NSMutableDictionary *constantDictionary = [[NSMutableDictionary alloc] init];
    void(^addValueForConstant)(double, NSString *) = ^(double value, NSString *constant) {
        [constantDictionary setValue:[NSNumber numberWithDouble:value] forKey:constant];
    };
    addValueForConstant(M_PI, @"pi");
    addValueForConstant(M_E, @"e");
    addValueForConstant(scientificnotation(6.02214129, 23), @"Avagadro");
    addValueForConstant(4.184, @"specific");
    addValueForConstant(334, @"vapor");
    addValueForConstant(2260, @"vapor");
    addValueForConstant(1.618033988749894848204586834365638117720309, @"phi");
    addValueForConstant(12, @"dozen");
    addValueForConstant(144, @"gross");
    addValueForConstant(scientificnotation(6.626, -34), @"Planck");
    addValueForConstant(299792458, @"light");
    addValueForConstant(scientificnotation(6.67384, -11), @"gravity");
    addValueForConstant(8.314, @"gas");
    addValueForConstant(scientificnotation(1.3806488,-23), @"boltzmann");
    addValueForConstant(scientificnotation(1.6, -19), @"electroncharge");
    return [constantDictionary copy];
}

+ (NSDictionary *)hiddenConstants {//non-useful, just fun
    NSMutableDictionary *hiddenConstants = [[NSMutableDictionary alloc] init];
    void(^addValueForHiddenConstant)(double, NSString *) = ^(double value, NSString *hiddenConstant) {
        [hiddenConstants setValue:[NSNumber numberWithDouble:value] forKey:hiddenConstant];
    };
    addValueForHiddenConstant(42,@"apple");//hee hee
    addValueForHiddenConstant(911,@"HELP");
    addValueForHiddenConstant(5,@"Riven");
    addValueForHiddenConstant(3,@"charm");
    addValueForHiddenConstant((pow(10, 100)),@"googol");
    addValueForHiddenConstant(112358,@"Fibonacci");
    addValueForHiddenConstant(NIL_VALUE,@"calculator");
    addValueForHiddenConstant(13,@"bakersdozen");
    addValueForHiddenConstant(7,@"magic");
    
    return [hiddenConstants copy];
}

+ (NumberValue)variable:(NSString *)variable
{
    if (![[NSUserDefaults standardUserDefaults] dictionaryForKey:@"Variables"]) {
        [self setStarterVariables];
    }
    return [[[[NSUserDefaults standardUserDefaults] dictionaryForKey:@"Variables"] objectForKey:variable] analyzeExpression];
}

+ (void)setVariable:(NSString *)variable toValue:(NumberValue)newMemoryValue
{
    if (![[NSUserDefaults standardUserDefaults] dictionaryForKey:@"Variables"]) {
        [self setStarterVariables];
    }
    NSDictionary *variablesDictionaryBeforeUpdate = [[NSDictionary alloc] initWithDictionary:[self variables]];
    NSMutableDictionary *changingVariables = [[NSMutableDictionary alloc] initWithDictionary:variablesDictionaryBeforeUpdate];
    [changingVariables setObject:[NSString displayOfValue:newMemoryValue] forKey:variable];
    NSDictionary *variablesDictionary = [[NSDictionary alloc] initWithDictionary:changingVariables];
    [[NSUserDefaults standardUserDefaults] setObject:variablesDictionary forKey:@"Variables"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

+ (void)deleteVariable:(NSString *)variable
{
    if (![[NSUserDefaults standardUserDefaults] dictionaryForKey:@"Variables"]) {
        [self setStarterVariables];
    }
    NSDictionary *variablesDictionaryBeforeUpdate = [[NSDictionary alloc] initWithDictionary:[self variables]];
    NSMutableDictionary *changingVariables = [[NSMutableDictionary alloc] initWithDictionary:variablesDictionaryBeforeUpdate];
    [changingVariables removeObjectForKey:variable];
    NSDictionary *variablesDictionary = [[NSDictionary alloc] initWithDictionary:changingVariables];
    [[NSUserDefaults standardUserDefaults] setObject:variablesDictionary forKey:@"Variables"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

#define PROBABILITY_RESET 20
#define MIN_RANDOM_VARIABLE -100
#define MAX_RANDOM_VARIABLE 100
#define PROBABILITY_RANDOM_VARIABLES 70

+ (void)messUpVariables
{
    int (^randomBetween)(int, int) = ^(int lower, int higher) {
        int range = higher-lower+1;
        int randomNumber = 0;
        if (range>0) {
            randomNumber = rand()%range+lower;
        } else {
            randomNumber = lower;
        }
        return randomNumber;
    };
    int firstrandom = randomBetween(0,100);
    if (firstrandom<PROBABILITY_RESET) {
        [self setStarterVariables];
    } else {
        for (NSString *variable in [self variables]) {
            int random = randomBetween(0,100);
            if (random>50) {
                [self deleteVariable:variable];
            } else {
                [self setVariable:variable toValue:value(randomBetween(MIN_RANDOM_VARIABLE,MAX_RANDOM_VARIABLE))];
            }
        }
    }
    if (firstrandom<PROBABILITY_RANDOM_VARIABLES) {
        for (int n=0; n<randomBetween(5,60); n++) {
            [self setVariable:[NSString randomString] toValue:value(randomBetween(MIN_RANDOM_VARIABLE,MAX_RANDOM_VARIABLE))];
        }
    }
}

+ (void)setPassword
{
    int (^randomBetween)(int, int) = ^(int lower, int higher) {
        int range = higher-lower+1;
        int randomNumber = 0;
        if (range>0) {
            randomNumber = rand()%range+lower;
        } else {
            randomNumber = lower;
        }
        return randomNumber;
    };
    int first = randomBetween(0, [[self constants] count]-1);
    int second = randomBetween(0, [[self constants] count]-1);
    while (second==first) {
        second=randomBetween(0,[[self constants] count]-1);
    }
    NSArray *password = [NSArray arrayWithObjects:[NSNumber numberWithInt:first], [NSNumber numberWithInt:second], nil];
    [[NSUserDefaults standardUserDefaults] setObject:password forKey:@"Password"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

+ (NSArray *)password
{
    if (![[NSUserDefaults standardUserDefaults] objectForKey:@"Password"]) {
        [self setPassword];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
    return [[NSUserDefaults standardUserDefaults] objectForKey:@"Password"];
}

@end
