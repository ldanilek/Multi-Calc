//
//  NSString+MathematicAnalyzation.m
//  Multi-Calc
//
//  Created by Lee Danilek on 2/25/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "NSString+MathematicAnalyzation.h"
#import "Variables.h"

@implementation NSString (MathematicAnalyzation)

- (NSString *)replaceText:(NSString *)text withValue:(NSString *)value //replaces with (value)
{
    NSString *toReplace = [NSString stringWithFormat:@"(%@)", value];
    return [self stringByReplacingOccurrencesOfString:text withString:toReplace];
}

+ (NSSet *)operations {
    return [NSSet setWithObjects:@"+", @"-", @"*", @"/", @"^", nil];
}

- (BOOL)hasOperationSuffix {
    for (NSString *operation in [NSString operations]) {
        if ([self hasSuffix:operation]) {
            return YES;
        }
    }
    return [self length]==0;
}

- (BOOL)hasOperationPrefix {
    for (NSString *operation in [NSString operations]) {
        if ([self hasPrefix:operation]) {
            return YES;
        }
    }
    return [self length]==0;
}

#define PHI @"Φ"
#define PI @"π"

- (NSString *)replaceSymbols {
    NSString *symbolsReplaced = [NSString stringWithString:self];
    symbolsReplaced=[symbolsReplaced stringByReplacingOccurrencesOfString:PI withString:@"pi"];
    symbolsReplaced=[symbolsReplaced stringByReplacingOccurrencesOfString:PHI withString:@"phi"];
    return symbolsReplaced;
}

- (NSString *)preRenderForCalculation {
    NSString *preRendered = [self pad];
    preRendered=[preRendered replaceSymbols];
    for (NSString *variable in [Variables variables]) {
        if (![THETA equals:variable]) {//don't want to replace theta
            NSString *value = [[Variables variables] objectForKey:variable];
            //replace varibles
            preRendered=[preRendered replaceText:variable withValue:value];
        }
    }
    for (NSString *constant in [Variables constants]) {
        NSString *value = [[[Variables constants] objectForKey:constant] description];
        //replace constants
        if (![constant equals:@"e"]) {
            preRendered=[preRendered replaceText:constant withValue:value];
        } else {
            NSString *toReplace = [NSString stringWithFormat:@"(%@)", value];
            for (int indexOfLetter = 0; indexOfLetter<[preRendered length]; indexOfLetter++) {
                NSRange letterRange = NSMakeRange(indexOfLetter, 1);
                NSString *letter = [preRendered letterAtIndex:indexOfLetter];
                if ([letter equals:@"e"]) {
                    NSString *before = [preRendered substringToIndex:indexOfLetter];
                    NSString *after = [preRendered substringFromIndex:indexOfLetter+1];
                    BOOL beforeHasOperationAsSuffix = [before hasOperationSuffix];
                    BOOL afterHasOperationAsPrefix = [after hasOperationPrefix];
                    if (beforeHasOperationAsSuffix&&afterHasOperationAsPrefix) {
                        preRendered=[preRendered stringByReplacingCharactersInRange:letterRange withString:toReplace];
                    }
                }
            }
        }
    }
    for (NSString *hiddenConstant in [Variables hiddenConstants]) {
        NSString *value = [[[Variables hiddenConstants] objectForKey:hiddenConstant] description];
        //replace hiddens
        preRendered=[preRendered replaceText:hiddenConstant withValue:value];
    }
    return preRendered;
}

- (NSString *)pad {
    NSString *padded = [NSString stringWithString:self];
    while ([padded occurancesOfString:@"("]>[padded occurancesOfString:@")"]) {
        padded=[padded stringByAppendingString:@")"];
    }
    while ([padded occurancesOfString:@")"]>[padded occurancesOfString:@"("]) {
        padded=[@"(" stringByAppendingString:padded];
    }
    return padded;
}

static long long factorial(long long toFactorial) {
    if (toFactorial<=1) {
        return 1;
    } else {
        return factorial(toFactorial-1)*toFactorial;
    }
}

#pragma mark Analyze Expression

#define PLUS @";;;;;"
#define MINUS @":::::"

- (NumberValue)error {
    if ([self isEqualToString:DIVIDEBYZEROERROR]) {
        return error(DivideByZero);
    } else if ([self isEqualToString:BLANKINPUTERROR]) {
        return error(BlankInput);
    } else if ([self isEqualToString:OVERFLOWERROR]) {
        return error(Overflow);
    } else if ([self isEqualToString:COMPLEXERROR]) {
        return error(ComplexError);
    } else if ([self isEqualToString:DOMAINERROR]) {
        return error(DomainError);
    } else if ([self isEqualToString:INVALIDINPUT]) {
        return error(InvalidInput);
    } else {
        return error(NoError);
    }
}

- (NumberValue)maybeAnalyzeExpression {//often called from other thread
    NSString *expression = [self deleteSubstring:@" "];
    NumberValue analyzedInput = value([expression doubleValue]);
    NSLog(@"Analyzing %@", expression);
    if ([expression isBad]) return error(InvalidInput);
    if ([expression isGood]) return value(42);
    if ([expression containsSwear]) {sleep(1); abort();}
    if ([expression containsDrug]) {
        [[NSOperationQueue mainQueue] addOperationWithBlock:^{
            [Setting messUpStuff];
            [[NSOperationQueue currentQueue] addOperationWithBlock:^{
                sleep(5);
                abort();
            }];
        }];
        return error(InvalidInput);
    }
    if ([expression equals:@"rehab"]) {
        [[NSOperationQueue mainQueue] addOperationWithBlock:^{
            [Variables setStarterVariables];
            [Setting resetAllSettings];
        }];
        return value(42);
    }
    
    if (![expression hasPrefix:@"e"]) expression = [expression stringByReplacingOccurrencesOfString:@"e-" withString:@"e@%!"];
    expression = [expression stringByReplacingOccurrencesOfString:@"π" withString:@"pi"];
    expression = [expression stringByReplacingOccurrencesOfString:@"Φ" withString:@"phi"];
    
    NSDictionary *variables = [Variables variables];;
    NSDictionary *constants = [Variables constants];
    NSDictionary *hiddenConstants = [Variables hiddenConstants];
    for (NSString *variable in variables) {
        if ([expression containsString:variable]) {
            NSString *value = [variables objectForKey:variable];
            if ([value error].error!=NoError) {
                return [value error];
            }
            NSString *toReplace = [NSString stringForDouble:[value analyzeExpression].value];
            NSString *replacement = [NSString stringWithFormat:@"(%@)", toReplace];
            expression = [expression stringByReplacingOccurrencesOfString:variable withString:replacement];
        }
    }
    
    for (NSString *hiddenConstant in hiddenConstants) {
        if ([expression containsString:hiddenConstant]) {
            NSString *replacement = [NSString stringWithFormat:@"(%@)", [NSString displayOfDouble:[[hiddenConstants objectForKey:hiddenConstant] doubleValue]]];
            expression = [expression stringByReplacingOccurrencesOfString:hiddenConstant withString:replacement];
        }
    }
    
    for (NSString *constant in constants) {
        if ([expression containsString:constant]&&![constant equals:@"e"]) {
            NSNumber *numberValue = [constants objectForKey:constant];
            double value = [numberValue doubleValue];
            NSString *replacement = [NSString stringWithFormat:@"(%@)", [NSString displayOfDouble:value]];
            expression = [expression stringByReplacingOccurrencesOfString:constant withString:replacement];
        }
    }
    
    if ([expression equals:@"e"]) {
        return value([[constants objectForKey:@"e"] doubleValue]);
    }
    expression = [expression stringByReplacingOccurrencesOfString:@"√" withString:@"sqrt"];
    expression = [expression stringByReplacingOccurrencesOfString:@"×" withString:@"*"];
    expression = [expression stringByReplacingOccurrencesOfString:@"÷" withString:@"/"];
    expression = [expression stringByReplacingOccurrencesOfString:@"²" withString:@"^2"];
    expression = [expression stringByReplacingOccurrencesOfString:@"*-" withString:@"*@%!"];
    expression = [expression stringByReplacingOccurrencesOfString:@"+-" withString:@"+@%!"];
    expression = [expression stringByReplacingOccurrencesOfString:@"--" withString:@"-@%!"];
    expression = [expression stringByReplacingOccurrencesOfString:@"/-" withString:@"/@%!"];
    expression = [expression stringByReplacingOccurrencesOfString:@"^-" withString:@"^@%!"];
    expression = [expression stringByReplacingOccurrencesOfString:@"(-" withString:@"(@%!"];
    
    int howManyTimes = 1;
    int nested = 0;
    for (int indexForNested=0; indexForNested<expression.length; indexForNested++) {
        NSRange rangeForSearch = NSMakeRange(indexForNested, 1);
        NSString *theLetter = [expression substringWithRange:rangeForSearch];
        if ([theLetter isEqualToString:@"("]) {
            if (nested==0) {
                howManyTimes++;
            }
            nested ++;
        } else if ([theLetter isEqualToString:@")"]) {
            nested--;
        }
    }
    for (int n=1; n<=howManyTimes; n++) {//10 times
        if ([expression containsString:@")"]) {
            NSRange rangeOfEnd = [expression rangeOfString:@")"];
            if (expression.length>rangeOfEnd.location+1) {
                NSRange rangeOfAfter = NSMakeRange(rangeOfEnd.location+1, 1);
                NSString *after = [expression substringWithRange:rangeOfAfter];
                if (![after isOperation]&&![after isEqualToString:@")"]&&![after equals:@"%"]&&![after equals:@"!"]) {
                    expression = [expression stringByReplacingCharactersInRange:rangeOfEnd withString:@")*"];
                }
            }
        }
        if (![expression isEqualToString:@""]) {//if something is in the string
            analyzedInput = value([expression doubleValue]);
            
            //PEMDAS!
            if ([expression containsString:@"("]) {
                NSString *beforeParenthesis = [expression substringToIndex:[expression rangeOfString:@"("].location];
                if ([expression letterBeforeIsntOperation:@"("] && ![beforeParenthesis hasSuffix:@"sqrt"] && ![beforeParenthesis hasSuffix:@"sin"] && ![beforeParenthesis hasSuffix:@"csc"] && ![beforeParenthesis hasSuffix:@"cos"] && ![beforeParenthesis hasSuffix:@"sec"] && ![beforeParenthesis hasSuffix:@"tan"] && ![beforeParenthesis hasSuffix:@"cot"] && ![beforeParenthesis hasSuffix:@"abs"] && ![beforeParenthesis hasSuffix:@"log"] && ![beforeParenthesis hasSuffix:@"int"] && ![beforeParenthesis hasSuffix:@"sin"] && ![beforeParenthesis hasSuffix:@"ln"] && ![beforeParenthesis hasSuffix:NEGATIVE]) {
                    NSRange rangeOfFirstParenthesisToDoPhantom = [expression rangeOfString:@"("];
                    NSString *before = [expression substringToIndex:rangeOfFirstParenthesisToDoPhantom.location];
                    NSString *after = [expression substringFromIndex:rangeOfFirstParenthesisToDoPhantom.location];
                    expression= [NSString stringWithFormat:@"%@%@%@", before, @"*", after];
                    //expression = [expression insertString:@"*" atIndex:rangeOfFirstParenthesisToDoPhantom.location];
                }
                
                NSUInteger endLocation = [expression rangeOfString:@")"].location;
                NSUInteger startLocation = [expression rangeOfString:@"("].location+1;
                NSRange letterSearch = NSMakeRange(startLocation, 1);
                int nestedParenthesis = 1;
                while (letterSearch.location<expression.length) {
                    NSString *letterToCheck = [expression substringWithRange:letterSearch];
                    if ([letterToCheck equals:@")"]) {
                        nestedParenthesis--;
                        if (!nestedParenthesis) {
                            endLocation=letterSearch.location;
                            nestedParenthesis=-100;
                        }
                    } else if ([letterToCheck equals:@"("]) {
                        nestedParenthesis++;
                    }
                    
                    NSUInteger nextLetter = letterSearch.location + 1;
                    letterSearch = NSMakeRange(nextLetter, 1);
                }
                if (endLocation>100) endLocation = expression.length;
                NSRange rangeOfParenthesis = NSMakeRange(startLocation, (endLocation-startLocation));
                NSString *inParenthesis = [expression substringWithRange:rangeOfParenthesis];
                
                NumberValue numberInParenthesis=[inParenthesis analyzeExpression];
                if (!GoodValue(numberInParenthesis)) return error(numberInParenthesis.error);
                
                BOOL specialBeginning = NO;
                
                if (startLocation>=5) {
                    NSRange range4before = NSMakeRange((startLocation-5), 4);
                    NSString *beforeParenthesis4 = [expression substringWithRange:range4before];
                    
                    if ([beforeParenthesis4 isEqualToString:@"sqrt"]) {
                        specialBeginning=YES;
                        if (numberInParenthesis.imaginaryPart) {
                            return error(ComplexError);
                        }
                        numberInParenthesis=SquareRoot(numberInParenthesis);
                    } else if ([beforeParenthesis4 isEqualToString:@"atan"]) {//input ratio output radian or degree, depending on setting
                        specialBeginning=YES;
                        if (numberInParenthesis.imaginaryPart) {
                            return error(ComplexError);
                        }
                        numberInParenthesis.value = atan(numberInParenthesis.value);//radians
                        BOOL inDegrees = ![Setting valueForSettingTitle:@"Radians"];
                        numberInParenthesis.unit=Radian;
                        if (inDegrees) {
                            numberInParenthesis = Multiply(numberInParenthesis,value(180/M_PI));
                            numberInParenthesis.unit=Degree;
                        }
                    } else if ([beforeParenthesis4 isEqualToString:@"acot"]) {
                        specialBeginning=YES;
                        if (numberInParenthesis.imaginaryPart) {
                            return error(ComplexError);
                        }
                        numberInParenthesis.value = atan(Divide(value(1),numberInParenthesis).value);//radians
                        BOOL inDegrees = ![Setting valueForSettingTitle:@"Radians"];
                        numberInParenthesis.unit=Radian;
                        if (inDegrees) {
                            numberInParenthesis = Multiply(numberInParenthesis,value(180/M_PI));
                            numberInParenthesis.unit=Degree;
                        }
                    } else if ([beforeParenthesis4 isEqualToString:@"asin"]) {
                        specialBeginning=YES;
                        if ((numberInParenthesis.value<-1)||(numberInParenthesis.value>1))return error(DomainError);
                        if (numberInParenthesis.imaginaryPart) {
                            return error(ComplexError);
                        }
                        numberInParenthesis.value = asin(numberInParenthesis.value);//radians
                        numberInParenthesis.unit=Radian;
                        BOOL inDegrees = ![Setting valueForSettingTitle:@"Radians"];
                        //numberInParenthesis.unit=Radian;
                        if (inDegrees) {
                            numberInParenthesis = Multiply(numberInParenthesis,value(180/M_PI));
                            numberInParenthesis.unit=Degree;
                        }
                    } else if ([beforeParenthesis4 isEqualToString:@"acsc"]) {
                        specialBeginning=YES;
                        if ((numberInParenthesis.value>-1)&&(numberInParenthesis.value<1))return error(DomainError);
                        if (numberInParenthesis.imaginaryPart) {
                            return error(ComplexError);
                        }
                        numberInParenthesis.value = asin(Divide(value(1),numberInParenthesis).value);//radians
                        numberInParenthesis.unit=Radian;
                        BOOL inDegrees = ![Setting valueForSettingTitle:@"Radians"];
                        numberInParenthesis.unit=Radian;
                        if (inDegrees) {
                            numberInParenthesis = Multiply(numberInParenthesis,value(180/M_PI));
                            numberInParenthesis.unit=Degree;
                        }
                    } else if ([beforeParenthesis4 isEqualToString:@"acos"]) {
                        specialBeginning=YES;
                        if ((numberInParenthesis.value<-1)||(numberInParenthesis.value>1))return error(DomainError);
                        if (numberInParenthesis.imaginaryPart) {
                            return error(ComplexError);
                        }
                        numberInParenthesis.value = acos(numberInParenthesis.value);//radians
                        numberInParenthesis.unit=Radian;
                        BOOL inDegrees = ![Setting valueForSettingTitle:@"Radians"];
                        numberInParenthesis.unit=Radian;
                        if (inDegrees) {
                            numberInParenthesis = Multiply(numberInParenthesis,value(180/M_PI));
                            numberInParenthesis.unit=Degree;
                        }
                    } else if ([beforeParenthesis4 isEqualToString:@"asec"]) {
                        specialBeginning=YES;
                        if ((numberInParenthesis.value>-1)&&(numberInParenthesis.value<1))return error(DomainError);
                        if (numberInParenthesis.imaginaryPart) {
                            return error(ComplexError);
                        }
                        numberInParenthesis.value = acos(Divide(value(1),numberInParenthesis).value);//radians
                        numberInParenthesis.unit=Radian;
                        BOOL inDegrees = ![Setting valueForSettingTitle:@"Radians"];
                        numberInParenthesis.unit=Radian;
                        if (inDegrees) {
                            numberInParenthesis = Multiply(numberInParenthesis,value(180/M_PI));
                            numberInParenthesis.unit=Degree;
                        }
                    }
                    if (specialBeginning) {
                        expression = [expression deleteRange:range4before];
                        rangeOfParenthesis.location-=4;
                        if ([beforeParenthesis letterBeforeIsntOperation:beforeParenthesis4]){
                            NSString *before=[expression substringToIndex:range4before.location];
                            NSString *after = [expression substringFromIndex:range4before.location];
                            expression=[NSString stringWithFormat:@"%@*%@", before, after];
                            //range4before=NSMakeRange(range4before.location+1, range4before.length);
                            rangeOfParenthesis.location++;
                        }
                    }
                }
                if (startLocation>=4 && !specialBeginning) {
                    NSRange range3before = NSMakeRange((startLocation-4), 3);
                    NSString *beforeParenthesis3 = [expression substringWithRange:range3before];
                    
                    if ([beforeParenthesis3 isEqualToString:@"log"]) {
                        specialBeginning=YES;
                        if (numberInParenthesis.imaginaryPart) {
                            return error(ComplexError);
                        }
                        if (numberInParenthesis.value>0) numberInParenthesis.value = log10(numberInParenthesis.value);
                        else return error(DomainError);
                    } else if ([beforeParenthesis3 isEqualToString:@"sin"]) {
                        specialBeginning=YES;
                        if (numberInParenthesis.imaginaryPart) {
                            return error(ComplexError);
                        }
                        NSString *string = inParenthesis;
                        numberInParenthesis.value = sin([string analyzeAngle].value);
                    } else if ([beforeParenthesis3 isEqualToString:@"csc"]) {
                        specialBeginning=YES;
                        if (numberInParenthesis.imaginaryPart) {
                            return error(ComplexError);
                        }
                        NSString *string = inParenthesis;
                        double sine = sin([string analyzeAngle].value);
                        if (!sine) {
                            return error(DivideByZero);
                        }
                        numberInParenthesis.value = 1/sine;
                    } else if ([beforeParenthesis3 isEqualToString:@"cos"]) {
                        specialBeginning=YES;
                        if (numberInParenthesis.imaginaryPart) {
                            return error(ComplexError);
                        }
                        NSString *string = inParenthesis;
                        numberInParenthesis.value = cos([string analyzeAngle].value);
                    } else if ([beforeParenthesis3 isEqualToString:@"sec"]) {
                        specialBeginning=YES;
                        if (numberInParenthesis.imaginaryPart) {
                            return error(ComplexError);
                        }
                        NSString *string = inParenthesis;
                        double cosine = cos([string analyzeAngle].value);
                        if (!cosine) {
                            return error(DivideByZero);
                        }
                        numberInParenthesis.value = 1/cosine;
                    } else if ([beforeParenthesis3 isEqualToString:@"tan"]) {
                        specialBeginning=YES;
                        if (numberInParenthesis.imaginaryPart) {
                            return error(ComplexError);
                        }
                        NSString *string = inParenthesis;
                        numberInParenthesis.value = tan([string analyzeAngle].value);
                    } else if ([beforeParenthesis3 isEqualToString:@"cot"]) {
                        specialBeginning=YES;
                        if (numberInParenthesis.imaginaryPart) {
                            return error(ComplexError);
                        }
                        NSString *string = inParenthesis;
                        double radians = [string analyzeAngle].value;
                        double tangent =tan(radians);
                        if (!tangent) {
                            return error(DivideByZero);
                        }
                        numberInParenthesis.value = 1/tangent;
                    } else if ([beforeParenthesis3 isEqualToString:@"abs"]) {
                        specialBeginning=YES;
                        numberInParenthesis = AbsoluteValue(numberInParenthesis);
                    } else if ([beforeParenthesis3 isEqualToString:@"int"]) {
                        if (numberInParenthesis.imaginaryPart) {
                            return error(ComplexError);
                        }
                        specialBeginning=YES;
                        double old = numberInParenthesis.value;
                        numberInParenthesis.value = floor(numberInParenthesis.value);
                        double difference = old-numberInParenthesis.value;
                        if (difference>=.92) return error(DomainError);
                    } else if ([beforeParenthesis3 isEqualToString:@"@%!"]) {
                        specialBeginning=YES;
                        numberInParenthesis = Multiply(value(-1), numberInParenthesis);
                    }
                    if (specialBeginning) {
                        expression = [expression deleteRange:range3before];
                        rangeOfParenthesis.location-=3;
                        if ([beforeParenthesis letterBeforeIsntOperation:beforeParenthesis3]){
                            NSString *before = [expression substringToIndex:range3before.location];
                            NSString *after = [expression substringFromIndex:range3before.location];
                            expression = [NSString stringWithFormat:@"%@*%@", before, after];
                            rangeOfParenthesis.location++;
                        }
                    }
                }
                if (startLocation>=3 && !specialBeginning) {
                    NSRange range2before = NSMakeRange((startLocation-3), 2);
                    NSString *beforeParenthesis2 = [expression substringWithRange:range2before];
                    
                    if ([beforeParenthesis2 isEqualToString:@"ln"]) {
                        specialBeginning=YES;
                        if (numberInParenthesis.imaginaryPart) {
                            return error(ComplexError);
                        }
                        if (numberInParenthesis.value>0) numberInParenthesis.value = log(numberInParenthesis.value);
                        else return error(DomainError);
                    }
                    if (specialBeginning) {
                        expression = [expression deleteRange:range2before];
                        rangeOfParenthesis.location-=2;
                        if ([beforeParenthesis letterBeforeIsntOperation:beforeParenthesis2]){
                            NSString *before = [expression substringToIndex:range2before.location];
                            NSString *after = [expression substringFromIndex:range2before.location];
                            expression = [NSString stringWithFormat:@"%@*%@", before, after];
                            rangeOfParenthesis.location++;
                        }
                    }
                }
                NSString *toReplace = [NSString replacementForValue:numberInParenthesis];
                if (numberInParenthesis.value<0) toReplace = [@"@%!" stringByAppendingString:[toReplace deleteSubstring:@"-"]];
                
                if ([[expression deleteSubstring:inParenthesis] equals:@"()"]) return numberInParenthesis;
                
                expression = [expression stringByReplacingCharactersInRange:rangeOfParenthesis withString:toReplace];
                
                expression = [expression deleteFirst:@"("];
                expression = [expression deleteFirst:@")"];
                
            } else if ([expression containsString:@"+"]/* && ![ProgramBrain string:input containsString:@"e+"]*/) {
                
                NSArray *partsToAdd = [expression componentsSeparatedByString:@"+"];
                NumberValue sum = value(0);
                for (NSString *partToAdd in partsToAdd) {//for every string
                    NumberValue nextPart = [partToAdd analyzeExpression];
                    if (GoodValue(nextPart)) sum = Add(sum, nextPart);
                    else return error(nextPart.error);
                }
                return sum;
            } else if ([expression containsString:@"-"]) {
                NSArray *partsToSubtract = [expression componentsSeparatedByString:@"-"];
                NumberValue difference = value(0);
                BOOL firstTime=YES;
                for (NSString *part in partsToSubtract) {//for every string
                    NumberValue nextPart = [part analyzeExpression];
                    if (GoodValue(nextPart)) {
                        if (firstTime) {
                            difference=nextPart;
                            firstTime=NO;
                        } else {
                            difference=Subtract(difference, nextPart);
                        }
                    } else {
                        return error(nextPart.error);
                    }
                }
                return difference;
            } else if ([expression containsString:@"*"]) {
                NSArray *partsToMultiply = [expression componentsSeparatedByString:@"*"];
                NumberValue product = value(1);
                for (NSString *toMultiply in partsToMultiply) {//for every string
                    NumberValue nextPart = [toMultiply analyzeExpression];
                    if (GoodValue(nextPart)) product = Multiply(product, nextPart);
                    else return error(nextPart.error);
                }
                return product;
            } else if ([expression containsString:@"/"]) {
                NSArray *partsToDivide = [expression componentsSeparatedByString:@"/"];
                NumberValue quotient=value(0);
                BOOL firstTime=YES;
                for (NSString *divisorstring in partsToDivide) {//for every string
                    NumberValue divisor = [divisorstring analyzeExpression];
                    double divisorvalue=AbsoluteValue(divisor).value;
                    if (!GoodValue(divisor)) {
                        return error(divisor.error);
                    }
                    if (firstTime) {
                        quotient=divisor;
                        firstTime=NO;
                    } else {
                        if ((divisorvalue<.0000001) && (divisorvalue>-.0000001)) {
                            return error(DivideByZero);
                        }
                        quotient=Divide(quotient, divisor);
                    }
                }
                return quotient;
            } else if ([expression containsString:@"^"]) {
                NSArray *partsToExponent = [expression componentsSeparatedByString:@"^"];
                NumberValue decimalLonghand = [[partsToExponent objectAtIndex:0] analyzeExpression];
                NumberValue initialDecimal = decimalLonghand;
                for (int n=1; n<partsToExponent.count; n++) {
                    NumberValue exponent = [[partsToExponent objectAtIndex:n] analyzeExpression];
                    if (exponent.imaginaryPart) {
                        return error(ComplexError);
                    }
                    if (exponent.value==floor(exponent.value)) {
                        if (exponent.value<0) {
                            exponent.value*=-1;
                            decimalLonghand=Divide(value(1),decimalLonghand);
                            initialDecimal=decimalLonghand;
                        }
                        if (exponent.value==0) {
                            return value(1);
                        }
                        for (int n=2; n<=exponent.value; n++) {
                            decimalLonghand=Multiply(decimalLonghand, initialDecimal);
                        }
                    } else {
                        double test = pow(decimalLonghand.value, exponent.value);
                        //double otherTest = pow(-10,(1/3));//return 1
                        if (![[NSString stringWithFormat:@"%g", test] doubleValue] && decimalLonghand.value<0) {
                            return error(ComplexError);
                        }
                        decimalLonghand.value = pow(decimalLonghand.value,exponent.value);
                    }
                }
                return decimalLonghand;
            } else if ([expression containsString:@"P"]) {
                NSString *n = [expression substringToIndex:[expression rangeOfString:@"P"].location];
                NSString *r = [expression substringFromIndex:[expression rangeOfString:@"P"].location+1];
                NumberValue nFactorial = [[n stringByAppendingString:@"!"] analyzeExpression];
                NumberValue nMinusR = [[NSString stringWithFormat:@"((%@)-(%@))!", n, r] analyzeExpression];
                //NumberValue rFactorial = [[r stringByAppendingString:@"!"] analyzeExpression];
                analyzedInput=Divide(nFactorial, nMinusR);
            } else if ([expression containsString:@"C"]) {
                NSString *n = [expression substringToIndex:[expression rangeOfString:@"C"].location];
                NSString *r = [expression substringFromIndex:[expression rangeOfString:@"C"].location+1];
                NumberValue nFactorial = [[n stringByAppendingString:@"!"] analyzeExpression];
                NumberValue nMinusR = [[NSString stringWithFormat:@"((%@)-(%@))!", n, r] analyzeExpression];
                NumberValue rFactorial = [[r stringByAppendingString:@"!"] analyzeExpression];
                analyzedInput=Divide(nFactorial, Multiply(nMinusR,rFactorial));
            } else if ([expression containsString:@"e"]) {
                NSArray *partsToScientificNotate = [expression componentsSeparatedByString:@"e"];
                NumberValue decimalLonghand = [[partsToScientificNotate objectAtIndex:0] analyzeExpression];
                decimalLonghand = Multiply(decimalLonghand, value(pow(10, [[[[partsToScientificNotate objectAtIndex:1] deleteSubstring:@"+"] deleteSubstring:@"-"] analyzeExpression].value)));
                return decimalLonghand;
            } else {
                if ([expression hasSuffix:@"%"]) {
                    NSString *allbutPercent=[expression substringToIndex:expression.length-1];
                    analyzedInput=[allbutPercent analyzeExpression];
                    analyzedInput=Divide(analyzedInput, value(100));
                    return analyzedInput;
                } else if ([expression hasSuffix:@"!"]) {
                    NSString *allbutExclamation=[expression substringToIndex:expression.length-1];
                    int factorialNumber =floor([allbutExclamation analyzeExpression].value);
                    if (abs(factorialNumber)>20) {
                        return error(Overflow);
                    }
                    int fact=factorial(factorialNumber);
                    analyzedInput.value=fact;
                    analyzedInput.unit=Int;
                    if (!analyzedInput.value) return error(Overflow);
                    return analyzedInput;
                } else if ([expression hasSuffix:@"i"]) {//imaginary!
                    NSString *allbutI=[expression substringToIndex:expression.length-1];
                    if (!allbutI.length) {//only i in input
                        analyzedInput.value=1;
                    } else if ([allbutI isEqualToString:NEGATIVE]) {
                        analyzedInput.value=-1;
                    } else if ([allbutI isEqualToString:@"-"]) {
                        analyzedInput.value=-1;
                    } else {
                        analyzedInput.value=[allbutI doubleValue];
                    }
                    analyzedInput.imaginaryPart=analyzedInput.value;
                    analyzedInput.value=0;
                }
            }
        } else {
            return error(BlankInput);
        }
    }
    NSLog(@"Evaluated %g", analyzedInput);
    return analyzedInput;
}

- (NumberValue)analyzeExpression {
    if (!self.length) {
        return error(BlankInput);
    }
    if ([self equals:DIVIDEBYZEROERROR]) {
        return error(DivideByZero);
    }
    if ([self equals:COMPLEXERROR]) {
        return error(ComplexError);
    }
    if ([self equals:OVERFLOWERROR]) {
        return error(Overflow);
    }
    if ([self equals:BLANKINPUTERROR]) {
        return error(BlankInput);
    }
    if ([self equals:DOMAINERROR]) {
        return error(DomainError);
    }
    if ([self equals:INVALIDINPUT]) {
        return error(InvalidInput);
    }
    NumberValue analyzed;
    NSString *toCutDown = [NSString stringWithString:self];
    if ([self hasPrefix:@"-"]) {
        toCutDown=[self deleteFirst:@"-"];
    }
    BOOL justNumber = [[[[[[[[[[[[toCutDown deleteSubstring:@"0"] deleteSubstring:@"1"] deleteSubstring:@"2"] deleteSubstring:@"3"] deleteSubstring:@"4"] deleteSubstring:@"5"] deleteSubstring:@"6"] deleteSubstring:@"7"] deleteSubstring:@"8"] deleteSubstring:@"9"] deleteSubstring:@"."] equals:@""];
    if (justNumber) {
        return value([self doubleValue]);
    }
    if (![toCutDown equals:self]) {
        return [[@"@%!" stringByAppendingString:toCutDown] analyzeExpression];
    }
    BOOL noOperations=(![self containsString:@"+"] && ([self occurancesOfString:@"-"]==[self occurancesOfString:@"e-"]) && ![self containsString:@"*"] && ![self containsString:@"/"] && ![self containsString:@"^"] && ![self containsString:@"²"] && ![self containsString:@")"] && ![self containsString:@"("]);
    if (self.length>2) {
        NSString *first3Letters = [self substringToIndex:3];
        if ([first3Letters isEqual:@"@%!"] && noOperations) {
            NSString *positive = [self substringFromIndex:3];
            if ([positive isEqualToString:@""]) return value(-1);
            if ([positive hasSuffix:@"i"]) {
                NumberValue number = value(0);
                double positiveImaginary = [positive doubleValue];
                if (!positiveImaginary) {
                    positiveImaginary=1;
                }
                number.imaginaryPart=-1*positiveImaginary;
                return number;
            } else {
                return value(-1*[positive doubleValue]);
            }
        }
    }
    if ([self containsString:PLUS]&&noOperations) {
        return [[self stringByReplacingOccurrencesOfString:PLUS withString:@"+"] analyzeExpression];
    } else if ([self containsString:MINUS]&&noOperations) {
        return [[self stringByReplacingOccurrencesOfString:MINUS withString:@"-"] analyzeExpression];
    }
    if ([self containsString:@"→"]) {
        analyzed = [self analyzeVariableSetter];
    } else {
        analyzed = [self maybeAnalyzeExpression];
    }
    return analyzed;
}

- (NumberValue)analyzeVariableSetter {
    NSArray *array = [self componentsSeparatedByString:@"→"];
    NumberValue variableValue = [[array objectAtIndex:0] analyzeExpression];
    [Variables setVariable:[array lastObject] toValue:variableValue];
    return variableValue;
}

#pragma mark Analyze Other Inputs

- (ThreeD)analyzePoint {
    if (!self.length) {
        return ThreeDCoordinate(error(BlankInput), error(BlankInput), error(BlankInput));
    }
    NSString *toAnalyze=[NSString stringWithString:self];
    ThreeD point;
    if ([[toAnalyze firstCharacter] equals:@"("]) {
        toAnalyze = [toAnalyze deleteRange:NSMakeRange(0, 1)];
    }
    if ([[toAnalyze lastCharacter] equals:@")"]) {
        toAnalyze = [toAnalyze deleteLastCharacter];
    }
    int partsInCoordinate = [self occurancesOfString:@","]+1;
    NSArray *coordinateParts = [toAnalyze componentsSeparatedByString:@","];
    if (partsInCoordinate>=1) {
        point.x = [[coordinateParts objectAtIndex:0] analyzeExpression];
    } else {
        point.x=error(BlankInput);
    }
    if (partsInCoordinate>=2) {
        point.y=[[coordinateParts objectAtIndex:1] analyzeExpression];
    } else {
        point.y=error(BlankInput);
    }
    if (partsInCoordinate>=3) {
        point.z=[[coordinateParts objectAtIndex:2] analyzeExpression];
    } else {
        point.z=error(BlankInput);
    }
    return point;
}

+ (NSString *)displayOfCoordinate:(ThreeD)coordinate {
    if (nonBlankGoodCoordinate(coordinate)) {
        if (nonBlankGoodValue(coordinate.z)) {
            return [NSString stringWithFormat:@"(%@, %@, %@)", [NSString displayOfValue:coordinate.x], [NSString displayOfValue:coordinate.y], [NSString displayOfValue:coordinate.z]];
        } else {
            return [NSString stringWithFormat:@"(%@, %@)", [NSString displayOfValue:coordinate.x], [NSString displayOfValue:coordinate.y]];
        }
    } else {
        return @"";
    }
}

- (Vector)analyzeVector {
    Vector(^emptyVector)() = ^ {
        NumberValue x=value(NIL_VALUE);
        x.error=BlankInput;
        NumberValue y=value(NIL_VALUE);
        y.error=BlankInput;
        NumberValue z=value(NIL_VALUE);
        z.error=BlankInput;
        return VectorWithComponents(x, y, z);
    };
    if (!self.length) {
        return emptyVector();
    }
    NSString *vectorString= [NSString stringWithString:self];
    vectorString=[vectorString deleteSubstring:@"<"];
    vectorString=[vectorString deleteSubstring:@">"];
    ThreeD pointFromVectorString=[vectorString analyzePoint];
    return VectorWithComponents(pointFromVectorString.x, pointFromVectorString.y, pointFromVectorString.z);
}

- (NumberValue)analyzeAngle {
    if (!self.length) {
        return error(BlankInput);
    }
    NumberValue angleInRadians;
    BOOL inDegrees = ![Setting valueForSettingTitle:@"Radians"];
    if ([self hasSuffix:@"degrees"]) inDegrees=YES;
    if ([self hasSuffix:@"°"]) inDegrees=YES;
    if (inDegrees) {
        NumberValue angleInDegrees = [self analyzeExpression];
        angleInRadians=Multiply(angleInDegrees, value(M_PI / 180));
    } else {
        angleInRadians = [self analyzeExpression];
    }
    return angleInRadians;
}

#pragma mark Math Convenience

- (BOOL)containsLetters {
    NSArray *allLetters = [NSArray arrayWithObjects:@"a", @"b", @"c", @"d", @"e", @"f", @"g", @"h", @"i", @"j", @"k", @"l", @"m", @"n", @"o", @"p", @"q", @"r", @"s", @"t", @"u", @"v", @"w", @"x", @"y", @"z", nil];
    NSString *selfLowerCase = [self lowercaseString];
    for (NSString *letter in allLetters) {
        if ([selfLowerCase containsString:letter]) {
            return YES;
        }
    }
    return NO;
}

- (BOOL)justDouble {
    double beginningDouble=[self doubleValue];
    NSString *beginning = [NSString stringWithFormat:@"%g", beginningDouble];
    return [beginning equals:self];
}

- (BOOL)letterBeforeIsntOperation:(NSString *)string {
    return ![[self letterBefore:string] isOperation];
}

- (BOOL)isOperation {
    if ([self isEqualToString:@"^"]) return YES;
    if ([self isEqualToString:@"*"]) return YES;
    if ([self isEqualToString:@"/"]) return YES;
    if ([self isEqualToString:@"+"]) return YES;
    if ([self isEqualToString:@"-"]) return YES;
    if ([self isEqualToString:@""]) {
        return YES;
    }
    return NO;
}

#pragma mark Strings From Math Objects

+ (NSString *)displayOfVector:(Vector)vector
{
    if (GoodVector(vector)) {
        if (nonBlankGoodValue(vector.deltaZ)) {
            return [NSString stringWithFormat:@"<%@, %@, %@>", [self displayOfValue:vector.deltaX], [self displayOfValue:vector.deltaY], [self displayOfValue:vector.deltaZ]];
        } else {
            return [NSString stringWithFormat:@"<%@, %@>", [self displayOfValue:vector.deltaX], [self displayOfValue:vector.deltaY]];
        }
    }
    else {
        return @"Bad Vector";
    }
}

+ (NSString *)replacementForValue:(NumberValue)number {
    if (number.error==Overflow) {
        return OVERFLOWERROR;
    }
    if (number.error==BlankInput) {
        return BLANKINPUTERROR;
    }
    if (number.error==DivideByZero) {
        return DIVIDEBYZEROERROR;
    }
    if (number.error==ComplexError) {
        return COMPLEXERROR;
    }
    if (number.error==DomainError) {
        return DOMAINERROR;
    }
    if (number.error==InvalidInput) {
        return INVALIDINPUT;
    }
    NSString *(^realimagDisplay)(double, double) = ^(double real, double imag) {
        double minimum=-1*pow(10,-50);
        double maximum=pow(10, -50);
        if (!((minimum<imag)&&(imag<maximum))) {
            NSString *imagDisplay=[self stringForDouble:imag];
            NSString *plusOrMinus=PLUS;
            if (imag==1) {
                imagDisplay=@"1";
            } else if (imag<0) {
                plusOrMinus=MINUS;
                imagDisplay=[imagDisplay stringByReplacingOccurrencesOfString:@"-" withString:@""];
            }
            if (!((minimum<real)&&(real<maximum))) {
                return [NSString stringWithFormat:@"%@%@%@i", [self stringForDouble:real], plusOrMinus, imagDisplay];
            } else {
                return [NSString stringWithFormat:@"%@i", imagDisplay];
            }
        }
        else {
            if (real==-1*0) {//get rid of -0?
                real=0;
            }
            return [self stringForDouble:real];
        }
    };
    if (number.unit==Radian) {
        if ([Setting valueForSettingTitle:@"Radians"]) {
            return realimagDisplay(number.value, number.imaginaryPart);
        } else {
            return [NSString stringWithFormat:@"%@°", realimagDisplay((number.value*180/M_PI),(number.imaginaryPart*180/M_PI))];
        }
    } else if (number.unit==Degree) {
        if ([Setting valueForSettingTitle:@"Radians"]) {
            return realimagDisplay((number.value/180*M_PI),(number.imaginaryPart/180*M_PI));
        } else {
            return [NSString stringWithFormat:@"%@°", realimagDisplay(number.value, number.imaginaryPart)];
        }
    }
    return realimagDisplay(number.value, number.imaginaryPart);
}

- (NSString *)convertBase:(int)base toBase:(int)newBase
{
    if (newBase==1) return @"";
    double inDecimal = 0;
    //!convert to Decimal
    double startingPlaceValue = 1;
    NSString *mutatingSelf = [NSString stringWithString:self];
    if ([mutatingSelf containsString:@"."]) {
        int decimalPlaces = [mutatingSelf substringFromIndex:[mutatingSelf rangeOfString:@"."].location+1].length;
        startingPlaceValue = 1/pow(base, decimalPlaces);
        mutatingSelf = [mutatingSelf deleteSubstring:@"."];
    }
    double placeValue = startingPlaceValue;
    NSArray *values = [NSString numbersAndAlphabetValues];
    for (int n=mutatingSelf.length-1; n>=0; n--) {
        NSString *letter = [mutatingSelf substringWithRange:NSMakeRange(n, 1)];
        if ([letter isEqual:@"-"]) {
            inDecimal*=-1;
        } else {
            int valueOfLetter = [values indexOfObject:letter];
            inDecimal += valueOfLetter*placeValue;
            placeValue *= base;
        }
    }
    //inDecimal=inDecimal;
    NSMutableString *stringAnswer = [[NSMutableString alloc] initWithString:@""];
    double thePlaceValue = pow(newBase, 10);
    BOOL firstPlaceValueFound = NO;
    while (thePlaceValue>=1) {
        int fullTimesItGoesIntoDecimal = floor(inDecimal/thePlaceValue);
        if (fullTimesItGoesIntoDecimal) firstPlaceValueFound=YES;
        int times = floor(inDecimal/thePlaceValue);
        int toSubtract = times*thePlaceValue;
        inDecimal -= toSubtract;
        
        if (firstPlaceValueFound) [stringAnswer appendString:[values objectAtIndex:fullTimesItGoesIntoDecimal]];
        //}
        thePlaceValue /= newBase;
    }
    
    //!convert to New Base From Decimal
    NSString *answer = [stringAnswer copy];
    return answer;
}

+ (NSString *)displayOfDouble:(double)doubleNumber {
    if (doubleNumber==-1*0) {//get rid of -0?
        doubleNumber=0;
    }
    NSString *display = [NSString stringRepresentationOfDouble:doubleNumber];
    NSString *rounded = [display roundDecimalPlaces:[Setting valueForSettingTitle:@"Decimal Place Value"]];
    //NSLog(@"Display of %g is %@", doubleNumber, rounded);
    return rounded;
}

+ (NSString *)displayOfValue:(NumberValue)number {
    if (number.error==Overflow) {
        return OVERFLOWERROR;
    }
    if (number.error==BlankInput) {
        return BLANKINPUTERROR;
    }
    if (number.error==DivideByZero) {
        return DIVIDEBYZEROERROR;
    }
    if (number.error==ComplexError) {
        return COMPLEXERROR;
    }
    if (number.error==DomainError) {
        return DOMAINERROR;
    }
    BOOL(^substantialDouble)(double) = ^(double value) {
        double minimum=-1*pow(10,-50);
        double maximum=pow(10, -50);
        BOOL big = !((minimum<value)&&(value<maximum));
        return big;
    };
    NSString *(^realimagDisplay)(double, double) = ^(double real, double imag) {
        if (substantialDouble(imag)) {
            BOOL imaginaryPartIsNegative = imag<0;
            if (imaginaryPartIsNegative) {
                imag*=-1;
            }
            NSString *imagDisplay=[NSString displayOfDouble:imag];
            if (imag==1) imagDisplay=@"";
            if (substantialDouble(real)) {
                NSString *realDisplay = [NSString displayOfDouble:real];
                if (imaginaryPartIsNegative) {
                    return [NSString stringWithFormat:@"%@-%@i", realDisplay, imagDisplay];
                } else {
                    return [NSString stringWithFormat:@"%@+%@i", realDisplay, imagDisplay];
                }
            } else {
                return [NSString stringWithFormat:@"%@i", imagDisplay];
            }
        } else {
            return [NSString displayOfDouble:real];
        } 
    };
    if (number.unit==Radian) {
        if ([Setting valueForSettingTitle:@"Radians"]) {
            return realimagDisplay(number.value, number.imaginaryPart);
        } else {
            return [NSString stringWithFormat:@"%@°", realimagDisplay((number.value*180/M_PI),(number.imaginaryPart*180/M_PI))];
        }
    } else if (number.unit==Degree) {
        if ([Setting valueForSettingTitle:@"Radians"]) {
            return realimagDisplay((number.value/180*M_PI),(number.imaginaryPart/180*M_PI));
        } else {
            return [NSString stringWithFormat:@"%@°", realimagDisplay(number.value, number.imaginaryPart)];
        }
    } else if (number.unit==Dollars) {
        return [NSString stringWithFormat:@"$%@", realimagDisplay(number.value,number.imaginaryPart)];
    }
    return realimagDisplay(number.value, number.imaginaryPart);
}

@end
