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

- (Function2Inputs)performPreParenthesisOperation:(NSString *)operation withVariable:(NSString *)first andVariable:(NSString *)second {
    Function2Inputs functionForInParenthesis = [self functionForVariable:first andVariable:second];
    BOOL(^veryLow)(double) = ^(double difference) {
        if (difference<0) {
            difference*=-1;
        }
        BOOL isClose = difference<.005;
        return isClose;
    };
    if ([operation equals:@"sqrt"]) {
        return ^ (double value, double other) {
            double inParenthesis=functionForInParenthesis(value, other);
            if (inParenthesis==NIL_VALUE) {
                return NIL_VALUE;
            }
            if (inParenthesis<0) {
                return NIL_VALUE;
            }
            return sqrt(inParenthesis);
        };
    } else if ([operation equals:@"acos"]) {//domain -1 to 1
        return ^ (double value, double other) {
            double inParenthesis=functionForInParenthesis(value, other);
            if (inParenthesis==NIL_VALUE) {
                return NIL_VALUE;
            }
            if (inParenthesis<-1) {
                return NIL_VALUE;
            }
            if (inParenthesis>1) {
                return NIL_VALUE;
            }
            return acos(inParenthesis);
        };
    } else if ([operation equals:@"atan"]) {
        return ^ (double value, double other) {
            double inParenthesis = functionForInParenthesis(value,other);
            if (inParenthesis==NIL_VALUE) {
                return NIL_VALUE;
            }
            return atan(inParenthesis);
        };
    } else if ([operation equals:@"asin"]) {
        return ^ (double value,double other) {
            double inParenthesis = functionForInParenthesis(value,other);
            if (inParenthesis==NIL_VALUE) {
                return NIL_VALUE;
            }
            if (inParenthesis<-1) {
                return NIL_VALUE;
            }
            if (inParenthesis>1) {
                return NIL_VALUE;
            }
            return asin(inParenthesis);
        };
    } else if ([operation equals:@"csc"]) {
        return ^ (double value, double other) {
            double inParenthesis = functionForInParenthesis(value, other);
            if (inParenthesis==NIL_VALUE) {
                return NIL_VALUE;
            }
            if (veryLow(inParenthesis/M_PI)) {
                return NIL_VALUE;
            }
            return 1/sin(inParenthesis);
        };
    } else if ([operation equals:@"sec"]) {
        return ^ (double value, double other) {
            double inParenthesis = functionForInParenthesis(value, other);
            if (inParenthesis==NIL_VALUE) {
                return NIL_VALUE;
            }
            if (veryLow((inParenthesis-(M_PI/2))/M_PI)) {
                return NIL_VALUE;
            }
            return 1/cos(inParenthesis);
        };
    } else if ([operation equals:@"cot"]) {
        return ^ (double value, double other) {
            double inParenthesis = functionForInParenthesis(value, other);
            if (inParenthesis==NIL_VALUE) {
                return NIL_VALUE;
            }
            if (veryLow(inParenthesis)) {
                return NIL_VALUE;
            }
            return 1/tan(inParenthesis);
        };
    } else if ([operation equals:@"acsc"]) {
        return ^ (double value, double other) {
            double csc = functionForInParenthesis(value, other);
            if (csc==NIL_VALUE) {
                return NIL_VALUE;
            }
            if (csc>-1&&csc<1) {
                return NIL_VALUE;
            }
            double sin=1/csc;
            return asin(sin);
        };
    } else if ([operation equals:@"asec"]) {
        return ^ (double value, double other) {
            double sec = functionForInParenthesis(value, other);
            if (sec==NIL_VALUE) {
                return NIL_VALUE;
            }
            if (sec>-1&&sec<1) {
                return NIL_VALUE;
            }
            double cos=1/sec;
            return acos(cos);
        };
    } else if ([operation equals:@"acot"]) {
        return ^ (double value, double other) {
            double cot = functionForInParenthesis(value, other);
            if (cot==NIL_VALUE) {
                return NIL_VALUE;
            }
            double tan = 1/cot;
            return atan(tan);
        };
    } else if ([operation equals:@"tan"]) {
        return ^ (double value, double other) {
            double inParenthesis = functionForInParenthesis(value, other);
            if (inParenthesis==NIL_VALUE) {
                return NIL_VALUE;
            }
            BOOL cosineIsZero = veryLow((inParenthesis-(M_PI/2))/M_PI);
            if (cosineIsZero) {
                return NIL_VALUE;
            }
            return tan(inParenthesis);
        };
    } else if ([operation equals:@"sin"]) {
        return ^ (double value, double other) {
            double inParenthesis = functionForInParenthesis(value, other);
            if (inParenthesis==NIL_VALUE) {
                return NIL_VALUE;
            }
            return sin(inParenthesis);
        };
    } else if ([operation equals:@"cos"]) {
        return ^ (double value, double other) {
            double inParenthesis = functionForInParenthesis(value, other);
            if (inParenthesis==NIL_VALUE) {
                return NIL_VALUE;
            }
            return cos(inParenthesis);
        };
    } else if ([operation equals:@"log"]) {
        return ^ (double value, double other) {
            double inParenthesis = functionForInParenthesis(value, other);
            if (inParenthesis==NIL_VALUE) {
                return NIL_VALUE;
            }
            if (inParenthesis<=0) {
                return NIL_VALUE;
            }
            return log10(inParenthesis);
        };
    } else if ([operation equals:@"ln"]) {
        return ^(double value, double other) {
            double inParenthesis = functionForInParenthesis(value, other);
            if (inParenthesis==NIL_VALUE) {
                return NIL_VALUE;
            }
            if (inParenthesis<=0) {
                return NIL_VALUE;
            }
            return log(inParenthesis);
        };
    } else if ([operation equals:@"abs"]) {//don't have to check for nilvalue because nilvalue is postive, will return anyway
        return ^ (double value, double other) {
            double inParenthesis = functionForInParenthesis(value, other);
            if (inParenthesis<0) {
                return inParenthesis*-1;
            }
            return inParenthesis;
        };
    } else if ([operation equals:@"int"]) {
        return ^(double value, double other) {
            double inParenthesis = functionForInParenthesis(value, other);
            if (inParenthesis==NIL_VALUE) {
                return NIL_VALUE;
            }
            return floor(inParenthesis);
        };
    } else if ([operation equals:NEGATIVE_FUNCTION]) {
        return ^(double value, double other) {
            double inParenthesis = functionForInParenthesis(value, other);
            if (inParenthesis==NIL_VALUE) {
                return NIL_VALUE;
            }
            return inParenthesis*-1;
        };
    } else {
        NSLog(@"Unrecognized operation");
        abort();
    }
}

+ (NSArray *)parenthesisPrefixes {
    return [NSArray arrayWithObjects:@"–", @"(", @"sqrt", @"sin", @"cos", @"tan", @"sec", @"csc", @"cot", @"asin", @"acos", @"atan", @"asec", @"acsc", @"acot", @"ln", @"log", @"abs", @"int", nil];
}

+ (NSArray *)replacements {
    return [NSArray arrayWithObjects:PLUS_IN_PARENTHESIS, MINUS_IN_PARENTHESIS, TIMES_IN_PARENTHESIS, DIVIDE_IN_PARENTHESIS, POWER_IN_PARENTHESIS, nil];
}

+ (NSArray *)operationsBeforeParenthesis {
    return [[[self parenthesisPrefixes] arrayByAddingObjectsFromArray:[NSString replacements]] arrayByAddingObjectsFromArray:[NSArray arrayWithObjects:@"*", @"/", @"+", @"-", @"^", nil]];
}

+ (NSArray *)operationsAfterParenthesis {
    return [[NSString replacements] arrayByAddingObjectsFromArray:[NSArray arrayWithObjects:@")", @"*", @"-", @"/", @"+", @"^", nil]];
}

- (NSString *)phantomMultiplication {
    NSString *phantomString = [NSString stringWithString:self];
    
    for (int index=1; index<phantomString.length; index++) {
        NSString *ending = [phantomString substringFromIndex:index];//go through all possible endings
        if ([ending hasPrefix:@")"]) {//end of parenthetical expression
            NSString *after = [phantomString substringFromIndex:index+1];
            if (after.length) {
                BOOL hasOperationAfter = [[NSString operationsAfterParenthesis] containsObjectWhichPasses:^(NSString *string) {
                    return [after hasPrefix:string];
                }];
                if (!hasOperationAfter) {
                    NSString *before= [phantomString substringToIndex:index+1];
                    phantomString=[NSString stringWithFormat:@"%@*%@", before, after];
                }
            }
        } else if ([[NSString parenthesisPrefixes] containsObjectWhichPasses:^(NSString *prefix) {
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
            BOOL hasOperationBefore = [[NSString operationsBeforeParenthesis] containsObjectWhichPasses:^(NSString *string){
                return [before hasSuffix:string];
            }];
            BOOL endingHasTrigFunction = [@[@"sin", @"cos", @"tan", @"csc", @"sec", @"cot"] containsObjectWhichPasses:^BOOL(NSString *trig) {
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
    NSString *functionString = [self stringByReplacingOccurrencesOfString:first withString:[NSString stringWithFormat:@"(%@)", first]];
    if (second) {
        functionString=[functionString stringByReplacingOccurrencesOfString:second withString:[NSString stringWithFormat:@"(%@)", second]];
    }
    functionString = [functionString insideParenthesis];//strips of parenthesis on both ends which are redundant
    Function2Inputs function = ^(double value, double other) {
        return (double)0;
    };
    
    functionString=[functionString stringByReplacingOccurrencesOfString:@"²" withString:@"^2"];
    functionString = [functionString stringByReplacingOccurrencesOfString:@"³" withString:@"^3"];
    
    BOOL(^veryLow)(double) = ^(double number) {
        if (number<0) {
            number*=-1;
        }
        BOOL isClose = number<.005;
        return isClose;
    };
    
    if ([functionString containsString:@"("]) {
        int farthestToGo=4;
        if (functionString.length-3<farthestToGo) {
            farthestToGo=(int)functionString.length-3;
        }
        for (int index=1; index<=farthestToGo; index++) {
            NSString *prefix = [functionString substringToIndex:index];
            if ([[NSString parenthesisPrefixes] containsObject:prefix]) {
                NSString *notPrefix = [functionString substringFromIndex:index];
                NSString *maybeInParenthesis = [notPrefix insideParenthesis];
                if (![notPrefix equals:maybeInParenthesis]) {//rest of equation besides prefix was enclosed in parenthesis
                    return [maybeInParenthesis performPreParenthesisOperation:prefix withVariable:first andVariable:second];
                }
            }
        }
    }
    functionString = [functionString phantomMultiplication];
    functionString = [functionString replaceNegative];
    functionString = [functionString replaceOperationsInParenthesis];
    
    if ([functionString containsString:@"+"]) {
        NSArray *stringsToAdd=[functionString componentsSeparatedByString:@"+"];
        for (NSString *toAdd in stringsToAdd) {
            Function2Inputs subFunctionToAdd = [toAdd functionForVariable:first andVariable:second];
            Function2Inputs oldFunction = function;
            function = ^ (double value, double other) {
                double firstValue = oldFunction(value, other);
                double secondValue = subFunctionToAdd(value, other);
                if (firstValue==NIL_VALUE||secondValue==NIL_VALUE) {
                    return NIL_VALUE;
                }
                return firstValue + secondValue;
            };
        }
        return function;
    }
    
    if ([functionString containsString:@"-"]) {
        NSArray *stringsToSubtract = [functionString componentsSeparatedByString:@"-"];
        BOOL firstThingToSubtract=YES;
        for (NSString *toSubtract in stringsToSubtract) {
            Function2Inputs subFunctionToSubtract = [toSubtract functionForVariable:first andVariable:second];
            if (firstThingToSubtract) {
                firstThingToSubtract=NO;
                function = ^ (double value, double other) {
                    return subFunctionToSubtract(value, other);
                };
            } else {
                Function2Inputs oldFunction = function;
                function = ^ (double value, double other) {
                    double firstValue = oldFunction(value, other);
                    double secondValue = subFunctionToSubtract(value, other);
                    if (firstValue==NIL_VALUE||secondValue==NIL_VALUE) {
                        return NIL_VALUE;
                    }
                    return firstValue - secondValue;
                };
            }
        }
        return function;
    }
    
    if ([functionString containsString:@"*"]) {
        NSArray *stringsToMultiply = [functionString componentsSeparatedByString:@"*"];
        BOOL firstToMultiply = YES;
        for (NSString *toMultiply in stringsToMultiply) {
            Function2Inputs subFunctionToMultiply = [toMultiply functionForVariable:first andVariable:second];
            if (firstToMultiply) {
                function=^ (double value, double other) {
                    return subFunctionToMultiply(value, other);
                };
                firstToMultiply=NO;
            } else {
                Function2Inputs oldFunction = function;
                function = ^ (double value, double other) {
                    double oldFunctionValue = oldFunction(value,other);
                    double subFunctionValue = subFunctionToMultiply(value, other);
                    if (oldFunctionValue==NIL_VALUE||subFunctionValue==NIL_VALUE) {
                        return NIL_VALUE;
                    }
                    return oldFunctionValue * subFunctionValue;
                };
            }
        }
        return function;
    }
    
    if ([functionString containsString:@"/"]) {
        NSArray *stringsToDivide = [functionString componentsSeparatedByString:@"/"];
        BOOL firstThingToDivide = YES;
        for (NSString *toDivide in stringsToDivide) {
            Function2Inputs subFunctionToDivide = [toDivide functionForVariable:first andVariable:second];
            if (firstThingToDivide) {
                firstThingToDivide=NO;
                function = ^ (double value, double other) {
                    double firstThingInDivision = subFunctionToDivide(value, other);
                    return firstThingInDivision;
                };
            } else {
                Function2Inputs oldFunction = function;
                function=^(double value, double other) {
                    double oldFunctionValue = oldFunction(value, other);
                    double subFunctionDivideValue = subFunctionToDivide(value, other);
                    if (oldFunctionValue==NIL_VALUE||subFunctionDivideValue==NIL_VALUE) {
                        return NIL_VALUE;
                    }
                    if (veryLow(subFunctionDivideValue)) {
                        return NIL_VALUE;
                    }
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
            Function2Inputs subFunctionToExponent = [toExponent functionForVariable:first andVariable:second];
            if (firstThingToExponent) {
                function = ^ (double value, double other) {
                    return subFunctionToExponent(value, other);
                };
                firstThingToExponent=NO;
            } else {
                Function2Inputs oldFunction = function;
                function=^(double value, double other) {
                    double base = oldFunction(value, other);
                    double exponent= subFunctionToExponent(value, other);
                    if (base==NIL_VALUE||exponent==NIL_VALUE) {
                        return NIL_VALUE;
                    }
                    return pow(base,exponent);
                };
            }
        }
        return function;
    }
    
    if ([first equals:functionString]) {
        return ^ (double value, double other) {
            return value;
        };
    } else if ([second equals:functionString]) {
        return ^ (double value, double other) {
            return other;
        };
    }
    functionString=[functionString stringByReplacingOccurrencesOfString:NEGATIVE_FUNCTION withString:@"-"];
    double doubleValue = [functionString doubleValue];
    return ^ (double value, double other) {
        return doubleValue;
    };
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
    return [NSSet setWithObjects:@">", @"<", @"≤", @"≥", @"=", nil];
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
