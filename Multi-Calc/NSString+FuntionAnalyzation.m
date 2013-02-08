//
//  NSString+FuntionAnalyzation.m
//  Multi-Calc
//
//  Created by Lee Danilek on 3/15/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "NSString+FuntionAnalyzation.h"
#import "MultiCalcProtocol.h"
#import "NSArray+Convenience.h"
#import "NumberValue.h"
#import "Expression.h"
//fornil value

typedef double(^ImplicitFunctionDifference)(double x, double y);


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
#define DIVIDE_IN_PARENTHESIS @"∆"
#define POWER_IN_PARENTHESIS @"$"

#define MINUS @"-"

- (NSString *)replaceOperationsInParenthesisBack {
    return [[[[[self stringByReplacingOccurrencesOfString:PLUS_IN_PARENTHESIS withString:@"+"] stringByReplacingOccurrencesOfString:MINUS_IN_PARENTHESIS withString:MINUS] stringByReplacingOccurrencesOfString:TIMES_IN_PARENTHESIS withString:@"*"] stringByReplacingOccurrencesOfString:DIVIDE_IN_PARENTHESIS withString:@"/"] stringByReplacingOccurrencesOfString:POWER_IN_PARENTHESIS withString:@"^"];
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
            } else if ([letter equals:@"^"]) {
                toReturn = [toReturn stringByReplacingCharactersInRange:rangeOfLetter withString:POWER_IN_PARENTHESIS];
            }
        }
    }
    return toReturn;
}

+ (NSSet *)parenthesisPrefixes {
    static NSSet *prefixes;
    if (!prefixes) {
        prefixes = [NSSet setWithObjects:@"–", @"(", @"sqrt", @"sin", @"cos", @"tan", @"sec", @"csc", @"cot", @"asin", @"acos", @"atan", @"asec", @"acsc", @"acot", @"sinh", @"cosh", @"tanh", @"sech", @"csch", @"coth", @"asinh", @"acosh", @"atanh", @"asech", @"acsch", @"acoth", @"ln", @"log", @"abs", @"int", @"cis", nil];
    }
    return prefixes;
}

+ (NSSet *)replacements {
    static NSSet *replacements;
    if (!replacements) {
        replacements = [NSSet setWithObjects:PLUS_IN_PARENTHESIS, MINUS_IN_PARENTHESIS, TIMES_IN_PARENTHESIS, DIVIDE_IN_PARENTHESIS, POWER_IN_PARENTHESIS, nil];
    }
    return replacements;
}

+ (NSSet *)operationsBeforeParenthesis {
    static NSSet *operations;
    if (!operations) {
        operations = [[[self parenthesisPrefixes] setByAddingObjectsFromSet:[self replacements]] setByAddingObjectsFromSet:[NSSet setWithObjects:@"*", @"/", @"+", @"-", @"^", nil]];
    }
    return operations;
}

+ (NSSet *)operationsAfterParenthesis {
    static NSSet *operations;
    if (!operations) {
        operations = [[NSString replacements] setByAddingObjectsFromSet:[NSSet setWithObjects:@")", @"*", @"-", @"/", @"+", @"^", nil]];
    }
    return operations;
}

- (NSString *)phantomMultiplication {
    NSString *phantomString = [NSString stringWithString:self];
    
    for (int index=1; index<phantomString.length; index++) {
        NSString *ending = [phantomString substringFromIndex:index];//go through all possible endings
        if ([ending hasPrefix:@")"]) {//end of parenthetical expression
            NSString *after = [phantomString substringFromIndex:index+1];
            if (after.length) {
                BOOL hasOperationAfter = [[[NSString operationsAfterParenthesis] allObjects] containsObjectWhichPasses:^(NSString *string) {
                    return [after hasPrefix:string];
                }];
                if (!hasOperationAfter) {
                    NSString *before= [phantomString substringToIndex:index+1];
                    phantomString=[NSString stringWithFormat:@"%@*%@", before, after];
                }
            }
        } else if ([[[NSString parenthesisPrefixes] allObjects] containsObjectWhichPasses:^(NSString *prefix) {
            BOOL isPrefix = [ending hasPrefix:prefix];
            BOOL parenthesisAfter = NO;
            if (prefix.length<ending.length) {
                NSRange rangeOfParenthesis = NSMakeRange(prefix.length, 1);
                NSString *maybeParenthesis = [ending substringWithRange:rangeOfParenthesis];
                parenthesisAfter=[maybeParenthesis isEqualToString:@"("];
            }
            BOOL isFunction = isPrefix&&parenthesisAfter;
            if ([prefix isEqualToString:@"("]) {
                isFunction = isPrefix;
            }
            return isFunction;
        }]) {//looks funny!
            
            NSString *before = [phantomString substringToIndex:index];
            BOOL hasOperationBefore = [[[NSString operationsBeforeParenthesis] allObjects] containsObjectWhichPasses:^(NSString *string){
                return [before hasSuffix:string];
            }];
            BOOL endingHasTrigFunction = [@[@"sin", @"cos", @"tan", @"csc", @"sec", @"cot", @"sinh", @"cosh", @"tanh", @"csch", @"sech", @"coth",] containsObjectWhichPasses:^BOOL(NSString *trig) {
                return [ending hasPrefix:trig];
            }];
            BOOL falseAlarmBecauseOfInverseTrig = [before hasSuffix:@"a"]&&endingHasTrigFunction;
            BOOL phantomMultiply = !(hasOperationBefore || falseAlarmBecauseOfInverseTrig);//for difference sin and asin
            if (phantomMultiply) {
                NSString *after = [phantomString substringFromIndex:index];
                phantomString=[NSString stringWithFormat:@"%@*%@", before, after];//insert *
            }
        }
    }
    
    return phantomString;
}

- (NSString *)replaceNegative {
    NSString *negativeString = [NSString stringWithString:self];
    negativeString=[negativeString stringByReplacingOccurrencesOfString:@"*-" withString:@"*–"];
    negativeString=[negativeString stringByReplacingOccurrencesOfString:@"+-" withString:@"+–"];
    negativeString=[negativeString stringByReplacingOccurrencesOfString:@"--" withString:@"-–"];
    negativeString=[negativeString stringByReplacingOccurrencesOfString:@"^-" withString:@"^–"];
    negativeString=[negativeString stringByReplacingOccurrencesOfString:@"/-" withString:@"/–"];
    negativeString=[negativeString stringByReplacingOccurrencesOfString:@"(-" withString:@"(–"];
    return negativeString;
}

- (Relationship)relationship {
    if ([self containsString:@"<"]) {
        return isLessThan;
    } else if ([self containsString:@">"]) {
        return isGreaterThan;
    } else if ([self containsString:@"≤"]) {
        return isLessThanOrEqualTo;
    } else if ([self containsString:@"≥"]) {
        return isGreaterThanOrEqualTo;
    } else {
        return isEqualTo;
    }
}

- (NSString *)relationshipString {
    __block NSString *relationship = @"=";
    [[[self.class relationshipSigns] allObjects] performOnObjects:^(id object) {
        if ([self containsString:object]) {
            relationship=object;
        }
    }];
    return relationship;
}

- (Function)analyzeFunctionForVariable:(NSString *)independentVariable {//all inputs radians! All Outputs Radians!
    Function2Inputs function = [self functionForVariable:independentVariable andVariable:nil];
    Function simplifiedFunction = ^(double x) {
        return function(x,0);
    };
    return simplifiedFunction;
}

- (Function2Inputs)functionForVariable:(NSString *)first andVariable:(NSString *)second {
    NSMutableArray *vars = [NSMutableArray arrayWithCapacity:2];
    if (first) {[vars addObject:first];}
    else if (second){[vars addObject:second];}
    else {vars=nil;}
    id <MathExpressionProtocol> expression = [Expression expressionForString:self withVariables:vars];
    
    Function2Inputs function = [expression functionWithVariables:first :second];
    return function;
}

- (ImplicitFunctionDifference)differenceFromFunction:(NSString *)otherImplicitFunction withVariable:(NSString *)first andVariable:(NSString *)second {
    Function2Inputs firstFunction = [self functionForVariable:first andVariable:second];
    Function2Inputs secondFunction = [otherImplicitFunction functionForVariable:first andVariable:second];
    ImplicitFunctionDifference difference = ^ (double x, double y) {
        //f(x,y)=g(x,y)+difference
        //difference=f(x,y)-g(x,y)
        double f = firstFunction(x,y);
        double g = secondFunction(x,y);
        double difference = f - g;
        return difference;
    };
    return difference;
}

+ (NSSet *)relationshipSigns {
    static NSSet *signs;
    if (!signs) {
        signs = [NSSet setWithObjects:@">", @"<", @"≤", @"≥", @"=", nil];
    }
    return signs;
}

- (ImplicitFunction)analyzeImplicitFunctionForVariable:(NSString *)one andVariable:(NSString *)other {
    NSString *relationshipSign;
    for (NSString *possibleRelationshipSign in [self.class relationshipSigns]) {
        if ([self containsString:possibleRelationshipSign]) {
            relationshipSign=possibleRelationshipSign;
        }
    }
    NSArray *parts = [self componentsSeparatedByString:relationshipSign];
    NSString *first=[parts objectAtIndex:0];
    NSString *second=[parts lastObject];
    ImplicitFunctionDifference differenceFunction = [first differenceFromFunction:second withVariable:one andVariable:other];
    
    ImplicitFunction function = ^ (double x, double y, double error) {
        double difference = differenceFunction(x,y);
        NumberRelationship relationship = lessThan;
        BOOL(^veryLow)(double) = ^(double difference) {
            double change = difference;
            if (change<0) {
                change*=-1;
            }
            BOOL isClose = change<error;
            return isClose;
        };
        if (veryLow(difference)) {
            relationship = equalTo;
        } else if (difference>0) {
            relationship = greaterThan;
        } else {
            relationship = lessThan;
        }
        return relationship;
    };
    return function;
}

@end
