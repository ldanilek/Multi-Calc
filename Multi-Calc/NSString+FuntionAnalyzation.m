//
//  NSString+FuntionAnalyzation.m
//  Multi-Calc
//
//  Created by Lee Danilek on 3/15/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "NSString+FuntionAnalyzation.h"

@implementation NSString (FuntionAnalyzation)

- (BOOL)firstAndLastAreCorrespondingParenthesis {
    if (!self.length) {
        return NO;
    }
    NSString *firstLetter = [self substringToIndex:1];
    NSString *secondLetter = [self substringFromIndex:self.length-1];
    if ([firstLetter equals:@"("]&&[secondLetter equals:@")"]) {
        int nestedParenthesis = 1;
        for (int index=1; index<self.length-1; index++) {
            NSRange rangeOfLetter = NSMakeRange(index, 1);
            NSString *letter = [self substringWithRange:rangeOfLetter];
            if ([letter equals:@"("]) {
                nestedParenthesis++;
            } else if ([letter equals:@")"]) {
                nestedParenthesis--;
            }
            if (!nestedParenthesis) {
                return NO;
            }
        }
        return YES;
    } else {
        return NO;
    }
}

#define PLUS_IN_PARENTHESIS @"&"
#define MINUS_IN_PARENTHESIS @"_"
#define TIMES_IN_PARENTHESIS @"#"
#define DIVIDE_IN_PARENTHESIS @"%"

#define MINUS @"-"

- (NSString *)replaceOperationsInParenthesisBack {
    return [[[[self stringByReplacingOccurrencesOfString:PLUS_IN_PARENTHESIS withString:@"+"] stringByReplacingOccurrencesOfString:MINUS_IN_PARENTHESIS withString:MINUS] stringByReplacingOccurrencesOfString:TIMES_IN_PARENTHESIS withString:@"*"] stringByReplacingOccurrencesOfString:DIVIDE_IN_PARENTHESIS withString:@"/"];
}

- (NSString *)insideParenthesis {
    NSString *toReturn = [NSString stringWithString:self];
    BOOL wasEnclosedByParenthesis = NO;
    while ([toReturn firstAndLastAreCorrespondingParenthesis]) {
        wasEnclosedByParenthesis=YES;
        toReturn = [[toReturn substringFromIndex:1] substringToIndex:toReturn.length-2];
    }
    if (wasEnclosedByParenthesis) {
        toReturn = [toReturn replaceOperationsInParenthesisBack];
    }
    return toReturn;
}

- (NSString *)replaceOperationsInParenthesis {
    NSString *toReturn = [NSString stringWithString:self];
    int nestedParenthesis = 0;
    for (int indexToLookAt = 0; indexToLookAt<toReturn.length; indexToLookAt++) {
        NSRange rangeOfLetter = NSMakeRange(indexToLookAt, 1);
        NSString *letter = [toReturn substringWithRange:rangeOfLetter];
        if ([letter equals:@"("]) {
            nestedParenthesis++;
        } else if ([letter equals:@")"]) {
            nestedParenthesis--;
        }
        if (nestedParenthesis) {
            if ([letter equals:@"+"]) {
                toReturn = [toReturn stringByReplacingCharactersInRange:rangeOfLetter withString:PLUS_IN_PARENTHESIS];
            } else if ([letter equals:MINUS]) {
                toReturn = [toReturn stringByReplacingCharactersInRange:rangeOfLetter withString:MINUS_IN_PARENTHESIS];
            } else if ([letter equals:@"*"]) {
                toReturn = [toReturn stringByReplacingCharactersInRange:rangeOfLetter withString:TIMES_IN_PARENTHESIS];
            } else if ([letter equals:@"/"]) {
                toReturn = [toReturn stringByReplacingCharactersInRange:rangeOfLetter withString:DIVIDE_IN_PARENTHESIS];
            }
        }
    }
    return toReturn;
}

- (Function)analyzeFunctionForVariable:(NSString *)independentVariable {
    NSString *functionString = [self stringByReplacingOccurrencesOfString:independentVariable withString:[NSString stringWithFormat:@"(%@)", independentVariable]];
    functionString = [functionString insideParenthesis];
    Function function = ^(double value) {
        return (double)0;
    };
    
    functionString = [functionString replaceOperationsInParenthesis];
    
    if ([functionString containsString:@"+"]) {
        NSArray *stringsToAdd=[functionString componentsSeparatedByString:@"+"];
        for (NSString *toAdd in stringsToAdd) {
            Function subFunctionToAdd = [toAdd analyzeFunctionForVariable:independentVariable];
            Function oldFunction = function;
            function = ^ (double value) {
                return oldFunction(value) + subFunctionToAdd(value);
            };
        }
        return function;
    }
    
    if ([functionString containsString:@"-"]) {
        NSArray *stringsToSubtract = [functionString componentsSeparatedByString:@"-"];
        BOOL firstThingToSubtract=YES;
        for (NSString *toSubtract in stringsToSubtract) {
            Function subFunctionToSubtract = [toSubtract analyzeFunctionForVariable:independentVariable];
            if (firstThingToSubtract) {
                firstThingToSubtract=NO;
                function = ^ (double value) {
                    return subFunctionToSubtract(value);
                };
            } else {
                Function oldFunction = function;
                function = ^ (double value) {
                    return oldFunction(value) - subFunctionToSubtract(value);
                };
            }
        }
        return function;
    }
    
    if ([functionString containsString:@"*"]) {
        NSArray *stringsToMultiply = [functionString componentsSeparatedByString:@"*"];
        function = ^ (double value) {
            return (double)1;
        };
        for (NSString *toMultiply in stringsToMultiply) {
            Function subFunctionToMultiply = [toMultiply analyzeFunctionForVariable:independentVariable];
            Function oldFunction = function;
            function = ^ (double value) {
                double oldFunctionValue = oldFunction(value);
                double subFunctionValue = subFunctionToMultiply(value);
                //NSLog(@"%g * %g", oldFunctionValue, subFunctionValue);
                return oldFunctionValue * subFunctionValue;
            };
        }
        return function;
    }
    
    if ([functionString containsString:@"/"]) {
        NSArray *stringsToDivide = [functionString componentsSeparatedByString:@"/"];
        BOOL firstThingToDivide = YES;
        for (NSString *toDivide in stringsToDivide) {
            Function subFunctionToDivide = [toDivide analyzeFunctionForVariable:independentVariable];
            if (firstThingToDivide) {
                firstThingToDivide=NO;
                function = ^ (double value) {
                    double firstThingInDivision = subFunctionToDivide(value);
                    return firstThingInDivision;
                };
            } else {
                Function oldFunction = function;
                function=^(double value) {
                    double oldFunctionValue = oldFunction(value);
                    double subFunctionDivideValue = subFunctionToDivide(value);
                    return oldFunctionValue/subFunctionDivideValue;
                };
            }
        }
        return function;
    }
    
    if ([functionString containsString:@"^"]) {
        NSArray *stringsToExponent = [functionString componentsSeparatedByString:@"^"];
        BOOL firstThingToExponent=YES;
        for (NSString *toExponent in stringsToExponent) {
            Function subFunctionToExponent = [toExponent analyzeFunctionForVariable:independentVariable];
            if (firstThingToExponent) {
                function = ^ (double value) {
                    return subFunctionToExponent(value);
                };
                firstThingToExponent=NO;
            } else {
                Function oldFunction = function;
                function=^(double value) {
                    double base = oldFunction(value);
                    double exponent= subFunctionToExponent(value);
                    return pow(base,exponent);
                };
            }
        }
        return function;
    }
    
    if ([functionString equals:independentVariable]) {
        return ^ (double value) {
            return value;
        };
    }
    double doubleValue = [functionString doubleValue];
    return ^ (double value) {
        return doubleValue;
    };
}

@end
