//
//  Variables.m
//  Multi-Calc
//
//  Created by Lee Danilek on 4/7/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "Variables.h"
#import "NSString+MathematicAnalyzation.h"
#import "NSNumberFormatter+DecimalNumber.h"

@implementation Variables

+ (void)setStarterVariables {
    NumberAngle *theta = [[NSString stringWithFormat:@"42%@",DEGREE] analyzeAngle];
    NSDictionary *starter = [NSDictionary dictionaryWithObjectsAndKeys:[self storageForValue:[NumberValue value:.35]], @"tax", [self storageForValue:[NumberValue value:.15]], @"tip", [self storageForValue:[NumberValue value:42]], @"X", [self storageForValue:[NumberValue value:42]], @"Ans", [self storageForValue:[[NumberCoordinate alloc] initWithX:[NumberValue value:10] y:[NumberValue value:3] z:[NumberValue value:2]]], @"point", [self storageForValue:theta], THETA, nil];
    [[NSUserDefaults standardUserDefaults] setObject:starter forKey:@"Variables"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

+ (NSDictionary *)variables {
    return [[NSUserDefaults standardUserDefaults] dictionaryForKey:@"Variables"];
}

+ (NSDictionary *)constants {
    NSMutableDictionary *constantDictionary = [[NSMutableDictionary alloc] init];
    void(^addValueForConstant)(NSString *, NSString *) = ^(NSString *number, NSString *constant) {
        [constantDictionary setValue:number forKey:constant];
    };
    addValueForConstant(@"3.1415926535897932384626433832795", @"pi");
    addValueForConstant(@"2.71828182845904523536028747135266249", @"e");
    addValueForConstant(@"6.02214129*10^23", @"Avagadro");
    addValueForConstant(@"4.184", @"specific");
    addValueForConstant(@"1.618033988749894848204586834365638117720309", @"phi");
    addValueForConstant(@"12", @"dozen");
    addValueForConstant(@"144", @"gross");
    addValueForConstant(@"6.626*10^-34", @"Planck");
    addValueForConstant(@"299792458", @"light");
    addValueForConstant(@"6.67384*10^-11", @"gravity");
    addValueForConstant(@"8.314", @"gas");
    addValueForConstant(@"1.3806488*10^-23", @"boltzmann");
    addValueForConstant(@"1.6*10^-19", @"electroncharge");
    return [constantDictionary copy];
}

+ (NSDictionary *)hiddenConstants {//non-useful, just fun
    NSMutableDictionary *hiddenConstants = [[NSMutableDictionary alloc] init];
    void(^addValueForHiddenConstant)(NSString *, NSString *) = ^(NSString * value, NSString *hiddenConstant) {
        [hiddenConstants setValue:value forKey:hiddenConstant];
    };
    addValueForHiddenConstant(@"42",@"apple");//hee hee
    addValueForHiddenConstant(@"911",@"HELP");
    addValueForHiddenConstant(@"5",@"Riven");
    addValueForHiddenConstant(@"3",@"charm");
    addValueForHiddenConstant(@"10*10^100",@"googol");
    addValueForHiddenConstant(@"11235813213455",@"Fibonacci");
    addValueForHiddenConstant(@"12374218.75",@"calculator");
    addValueForHiddenConstant(@"13",@"bakersdozen");
    addValueForHiddenConstant(@"7",@"magic");
    
    return [hiddenConstants copy];
}

#define VARIABLE_TYPE_KEY @"Key for variable type"

#define VARIABLE_NUMBER 0
#define VARIABLE_ANGLE 1
#define VARIABLE_COORDINATE 2
#define VARIABLE_VECTOR 3
#define VARIABLE_POLAR_COORDINATE 4

#define NUMBER_VARIABLE_VALUE_KEY @"Key for number variable value"
#define NUMBER_VARIABLE_IMAGINARY_KEY @"Key for number variable imaginary value"
#define NUMBER_VARIABLE_ERROR_KEY @"Key for number variable error"

#define COORD_VECTOR_X_KEY @"Key for x part of coord or vector"
#define COORD_VECTOR_Y_KEY @"Key for y part of coord or vector"
#define COORD_VECTOR_Z_KEY @"Key for z part of coord or vector"

#define POLAR_R_KEY @"Key for polar r value"
#define POLAR_THETA_KEY @"Key for polar theta value"

+ (ErrorType)errorForInt:(int)number {
    switch (number) {
        case 0:
            return NoError;
            break;
            
        case 1:
            return BlankInput;
            break;
        
        case 2:
            return Overflow;
            
        case 3:
            return InvalidInput;
            
        case 4:
            return ComplexError;
            
        case 5:
            return DivideByZero;
            
        case 6:
            return DomainError;
            
        default:
            break;
    }
    return 0;
}

+ (int)intForErrorType:(ErrorType)error {
    switch (error) {
        case NoError:
            return 0;
            break;
            
        case BlankInput:
            return 1;
            
        case Overflow:
            return 2;
            
        case InvalidInput:
            return 3;
            
        case ComplexError:
            return 4;
            
        case DivideByZero:
            return 5;
        
        case DomainError:
            return 6;
    }
    return 0;
}

+ (id)valueForStoredVariable:(NSDictionary *)storedVariable {
    int type = [[storedVariable valueForKey:VARIABLE_TYPE_KEY] intValue];
    id variableValue;
    if (type==VARIABLE_NUMBER) {
        NumberValue *number=[NumberValue number:[NSDecimalNumber decimalNumberWithString:[storedVariable objectForKey:NUMBER_VARIABLE_VALUE_KEY]]];
        number.imaginary=[NSDecimalNumber decimalNumberWithString:[storedVariable objectForKey:NUMBER_VARIABLE_IMAGINARY_KEY]];
        number.error=[self errorForInt:[[storedVariable objectForKey:NUMBER_VARIABLE_ERROR_KEY] intValue]];
        variableValue=number;
    } else if (type==VARIABLE_ANGLE) {
        NumberAngle *angle = [[NumberAngle alloc] initWithNumberValue:[NumberValue number:[NSDecimalNumber decimalNumberWithString:[storedVariable objectForKey:NUMBER_VARIABLE_VALUE_KEY]]]];
        angle.numberValue.imaginary=[NSDecimalNumber decimalNumberWithString:[storedVariable objectForKey:NUMBER_VARIABLE_IMAGINARY_KEY]];
        angle.numberValue.error=[self errorForInt:[[storedVariable objectForKey:NUMBER_VARIABLE_ERROR_KEY] intValue]];
        variableValue=angle;
    } else if (type==VARIABLE_COORDINATE) {
        NumberCoordinate *coord = [[NumberCoordinate alloc] initWithX:[self valueForStoredVariable:[storedVariable objectForKey:COORD_VECTOR_X_KEY]] y:[self valueForStoredVariable:[storedVariable objectForKey:COORD_VECTOR_Y_KEY]] z:[self valueForStoredVariable:[storedVariable objectForKey:COORD_VECTOR_Z_KEY]]];
        variableValue=coord;
    } else if (type==VARIABLE_POLAR_COORDINATE) {
        NumberPolarCoordinate *polar = [[NumberPolarCoordinate alloc] init];
        polar.r=[self valueForStoredVariable:[storedVariable objectForKey:POLAR_R_KEY]];
        polar.theta=[self valueForStoredVariable:[storedVariable objectForKey:POLAR_THETA_KEY]];
        variableValue=polar;
    } else if (type==VARIABLE_VECTOR) {
        NumberVector *vector = [[NumberVector alloc] initWithX:[self valueForStoredVariable:[storedVariable objectForKey:COORD_VECTOR_X_KEY]] y:[self valueForStoredVariable:[storedVariable objectForKey:COORD_VECTOR_Y_KEY]] z:[self valueForStoredVariable:[storedVariable objectForKey:COORD_VECTOR_Z_KEY]]];
        variableValue=vector;
    } else {
        NSLog(@"Unrecognized variable storage key");
        abort();
    }
    return variableValue;
}

+ (NSDictionary *)storageForValue:(id)value {
    NSMutableDictionary *store = [NSMutableDictionary dictionary];
    if ([value isKindOfClass:[NumberValue class]]) {
        [store setObject:[NSNumber numberWithInt:VARIABLE_NUMBER] forKey:VARIABLE_TYPE_KEY];
        NumberValue *number = value;
        [store setObject:[NSNumberFormatter stringFromDecimal:number.real] forKey:NUMBER_VARIABLE_VALUE_KEY];
        [store setObject:[NSNumberFormatter stringFromDecimal:number.imaginary] forKey:NUMBER_VARIABLE_IMAGINARY_KEY];
        [store setObject:[NSNumber numberWithInt:[self intForErrorType:number.error]] forKey:NUMBER_VARIABLE_ERROR_KEY];
    } else if ([value isKindOfClass:[NumberAngle class]]) {
        [store setObject:[NSNumber numberWithInt:VARIABLE_ANGLE] forKey:VARIABLE_TYPE_KEY];
        NumberAngle *angle = value;
        [store setObject:[NSNumberFormatter stringFromDecimal:angle.numberValue.real] forKey:NUMBER_VARIABLE_VALUE_KEY];
        [store setObject:[NSNumberFormatter stringFromDecimal:angle.numberValue.imaginary] forKey:NUMBER_VARIABLE_IMAGINARY_KEY];
        [store setObject:[NSNumber numberWithInt:[self intForErrorType:angle.numberValue.error]] forKey:NUMBER_VARIABLE_ERROR_KEY];
    } else if ([value isKindOfClass:[NumberCoordinate class]]) {
        [store setObject:[NSNumber numberWithInt:VARIABLE_COORDINATE] forKey:VARIABLE_TYPE_KEY];
        NumberCoordinate *coordinate = value;
        [store setObject:[self storageForValue:coordinate.x] forKey:COORD_VECTOR_X_KEY];
        [store setObject:[self storageForValue:coordinate.y] forKey:COORD_VECTOR_Y_KEY];
        [store setObject:[self storageForValue:coordinate.z] forKey:COORD_VECTOR_Z_KEY];
    } else if ([value isKindOfClass:[NumberVector class]]) {
        [store setObject:[NSNumber numberWithInt:VARIABLE_VECTOR] forKey:VARIABLE_TYPE_KEY];
        NumberVector *vector = value;
        [store setObject:[self storageForValue:vector.x] forKey:COORD_VECTOR_X_KEY];
        [store setObject:[self storageForValue:vector.y] forKey:COORD_VECTOR_Y_KEY];
        [store setObject:[self storageForValue:vector.z] forKey:COORD_VECTOR_Z_KEY];
    } else if ([value isKindOfClass:[NumberPolarCoordinate class]]) {
        [store setObject:[NSNumber numberWithInt:VARIABLE_POLAR_COORDINATE] forKey:VARIABLE_TYPE_KEY];
        NumberPolarCoordinate *polar = value;
        [store setObject:[self storageForValue:polar.r] forKey:POLAR_R_KEY];
        [store setObject:[self storageForValue:polar.theta] forKey:POLAR_THETA_KEY];
    } else {
        NSLog(@"Sorry! can't store this kind of variable");
        NSLog(@"Tried to store variable:%@", [value display]);
        abort();
    }
    return [store copy];
}

+ (id)variable:(NSString *)variable
{
    return [self valueForStoredVariable:[[[NSUserDefaults standardUserDefaults] dictionaryForKey:@"Variables"] objectForKey:variable]];
}

+ (void)setVariable:(NSString *)variable toValue:(id)newMemoryValue
{
    NSDictionary *variablesDictionaryBeforeUpdate = [[NSDictionary alloc] initWithDictionary:[self variables]];
    NSMutableDictionary *changingVariables = [[NSMutableDictionary alloc] initWithDictionary:variablesDictionaryBeforeUpdate];
    NSDictionary *storageForMemory = [self storageForValue:newMemoryValue];
    [changingVariables setObject:storageForMemory forKey:variable];
    NSDictionary *variablesDictionary = [[NSDictionary alloc] initWithDictionary:changingVariables];
    [[NSUserDefaults standardUserDefaults] setObject:variablesDictionary forKey:@"Variables"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

+ (void)deleteVariable:(NSString *)variable
{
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
                [self setVariable:variable toValue:[NumberValue value:randomBetween(MIN_RANDOM_VARIABLE,MAX_RANDOM_VARIABLE)]];
            }
        }
    }
    if (firstrandom<PROBABILITY_RANDOM_VARIABLES) {
        for (int n=0; n<randomBetween(5,60); n++) {
            [self setVariable:[NSString randomString] toValue:[NumberValue value:randomBetween(MIN_RANDOM_VARIABLE,MAX_RANDOM_VARIABLE)]];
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
