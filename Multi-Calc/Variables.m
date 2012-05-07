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
    NSMutableDictionary *contantDictionary = [[NSMutableDictionary alloc] init];
    [contantDictionary setValue:[NSNumber numberWithDouble:M_PI] forKey:@"pi"];
    [contantDictionary setValue:[NSNumber numberWithDouble:M_E] forKey:@"e"];
    [contantDictionary setValue:[NSNumber numberWithDouble:(6.023*pow(10, 23))] forKey:@"Avagadro"];
    [contantDictionary setValue:[NSNumber numberWithDouble:4.184] forKey:@"specific"];
    [contantDictionary setValue:[NSNumber numberWithDouble:334] forKey:@"fusion"];
    [contantDictionary setValue:[NSNumber numberWithDouble:2260] forKey:@"vapor"];
    [contantDictionary setValue:[NSNumber numberWithDouble:1.618033988749894848204586834365638117720309] forKey:@"phi"];
    [contantDictionary setValue:[NSNumber numberWithDouble:12] forKey:@"dozen"];
    [contantDictionary setValue:[NSNumber numberWithDouble:144] forKey:@"gross"];
    [contantDictionary setValue:[NSNumber numberWithDouble:6.626*pow(10, -34)] forKey:@"Planck"];
    [contantDictionary setValue:[NSNumber numberWithDouble:299792458] forKey:@"light"];
    [contantDictionary setValue:[NSNumber numberWithDouble:scientificnotation(6.67,-11)] forKey:@"gravity"];
    [contantDictionary setValue:[NSNumber numberWithDouble:8.314] forKey:@"gas"];
    [contantDictionary setValue:[NSNumber numberWithDouble:scientificnotation(1.38,-23)] forKey:@"boltzmann"];
    [contantDictionary setValue:[NSNumber numberWithDouble:scientificnotation(1.6,-19)] forKey:@"electroncharge"];
    //NSLog(@"Constants are %@", contantDictionary);
    return [contantDictionary copy];
}

+ (NSDictionary *)hiddenConstants {//non-useful, just fun
    NSMutableDictionary *contants = [[NSMutableDictionary alloc] init];
    [contants setValue:[NSNumber numberWithDouble:42] forKey:@"apple"];//hee hee
    [contants setValue:[NSNumber numberWithDouble:911] forKey:@"HELP"];
    [contants setValue:[NSNumber numberWithDouble:5] forKey:@"Riven"];
    [contants setValue:[NSNumber numberWithDouble:3] forKey:@"charm"];
    [contants setValue:[NSNumber numberWithDouble:(pow(10, 100))] forKey:@"googol"];
    [contants setValue:[NSNumber numberWithDouble:112358] forKey:@"Fibonacci"];
    [contants setValue:[NSNumber numberWithDouble:NIL_VALUE] forKey:@"calculator"];
    [contants setValue:[NSNumber numberWithDouble:13] forKey:@"bakersdozen"];
    [contants setValue:[NSNumber numberWithDouble:7] forKey:@"magic"];
    
    return [contants copy];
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
