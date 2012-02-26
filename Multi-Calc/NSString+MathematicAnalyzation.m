//
//  NSString+MathematicAnalyzation.m
//  Multi-Calc
//
//  Created by Lee Danilek on 2/25/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "NSString+MathematicAnalyzation.h"

@implementation NSString (MathematicAnalyzation)

#pragma mark Analyze Expression

- (NumberValue)analyzeExpressionDelegate:(id<ProgramBrainDelegateProtocol>)delegate {
    NSString *expression = [self deleteSubstring:@" "];
    NumberValue analyzedInput = value([expression doubleValue]);
    NSLog(@"Analyzing %@", expression);
    if ([expression isBad]) return error(InvalidInput);
    if ([expression isGood]) return value(42);
    if ([expression containsSwear]) abort();
    if ([expression containsDrug]) {
        dispatch_sync(dispatch_get_main_queue(), ^{
            [delegate messUpStuff];
            sleep(5);
            abort();
        });
    }
    if ([expression equals:@"rehab"]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [delegate setStarterVariables];
            [delegate resetAllSettings];
        });
        return value(42);
    }
    expression = [expression stringByReplacingOccurrencesOfString:@"√" withString:@"sqrt"];
    expression = [expression stringByReplacingOccurrencesOfString:@"×" withString:@"*"];
    expression = [expression stringByReplacingOccurrencesOfString:@"÷" withString:@"/"];
    expression = [expression stringByReplacingOccurrencesOfString:@"e-" withString:@"e@%!"];
    expression = [expression stringByReplacingOccurrencesOfString:@"π" withString:@"pi"];
    expression = [expression stringByReplacingOccurrencesOfString:@"Φ" withString:@"phi"];
    expression = [expression stringByReplacingOccurrencesOfString:@"²" withString:@"^2"];
    expression = [expression stringByReplacingOccurrencesOfString:@"sec" withString:@"QW"];
    
    BOOL should = [expression containsLetters];
    NSDictionary *variables = nil;
    NSDictionary *constants = nil;
    NSDictionary *hiddenConstants = nil;
    if ([delegate valueForSettingTitle:@"Variables Enabled"]&&should) variables = [delegate variables];
    if ([delegate valueForSettingTitle:@"Constants Enabled"]&&should) constants = [delegate constants];
    if ([delegate valueForSettingTitle:@"Secrets Enabled"]&&should) hiddenConstants = [delegate hiddenConstants];
    for (NSString *variable in variables) {
        if ([expression containsString:variable]) {
            NSString *value = [variables objectForKey:variable];
            if ([value isEqualToString:DIVIDEBYZEROERROR]) {
                return error(DivideByZero);
            } else if ([value isEqualToString:BLANKINPUTERROR]) {
                return error(BlankInput);
            } else if ([value isEqualToString:OVERFLOWERROR]) {
                return error(Overflow);
            } else if ([value isEqualToString:COMPLEXERROR]) {
                return error(ComplexError);
            } else if ([value isEqualToString:DOMAINERROR]) {
                return error(DomainError);
            } else if ([value isEqualToString:INVALIDINPUT]) {
                return error(InvalidInput);
            }
            NSString *toReplace = [NSString replacementForValue:[value maybeAnalyzeExpressionDelegate:delegate] delegate:delegate];
            NSString *replacement = [NSString stringWithFormat:@"(%@)", toReplace];
            expression = [expression stringByReplacingOccurrencesOfString:variable withString:replacement];
        }
    }
    
    for (NSString *hiddenConstant in hiddenConstants) {
        if ([expression containsString:hiddenConstant]) {
            NSString *replacement = [NSString stringWithFormat:@"(%@)", [NSString stringForDouble:[[hiddenConstants objectForKey:hiddenConstant] doubleValue]]];
            expression = [expression stringByReplacingOccurrencesOfString:hiddenConstant withString:replacement];
        }
    }
    
    for (NSString *constant in constants) {
        if ([expression containsString:constant]&&![constant equals:@"e"]) {
            NSString *replacement = [NSString stringWithFormat:@"(%@)", [NSString stringForDouble:[[constants objectForKey:constant] doubleValue]]];
            expression = [expression stringByReplacingOccurrencesOfString:constant withString:replacement];
        }
    }
    
    if ([expression containsString:@"e"]) {
        expression = [expression stringByReplacingOccurrencesOfString:@"e" withString:[NSString stringWithFormat:@"(%g)", [[constants objectForKey:@"e"] doubleValue]]];
    }
    
    expression = [expression stringByReplacingOccurrencesOfString:@"*-" withString:@"*@%!"];
    expression = [expression stringByReplacingOccurrencesOfString:@"+-" withString:@"+@%!"];
    expression = [expression stringByReplacingOccurrencesOfString:@"--" withString:@"-@%!"];
    expression = [expression stringByReplacingOccurrencesOfString:@"/-" withString:@"/@%!"];
    expression = [expression stringByReplacingOccurrencesOfString:@"^-" withString:@"^@%!"];
    expression = [expression stringByReplacingOccurrencesOfString:@"(-" withString:@"(@%!"];
    expression = [expression stringByReplacingOccurrencesOfString:@"QW" withString:@"sec"];
    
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
    int totalHowMany = [expression occurancesOfString:@"("]+1;
    [[NSNotificationCenter defaultCenter] postNotificationName:ANALYZEINPUTPROGRESS object:delegate userInfo:[NSDictionary dictionaryWithObjectsAndKeys:[NSNumber numberWithInt:totalHowMany], TOTAL, TOTAL, PROGRESSPROPERTY, nil]];
    for (int n=1; n<=howManyTimes; n++) {//10 times
        [[NSNotificationCenter defaultCenter] postNotificationName:ANALYZEINPUTPROGRESS object:delegate userInfo:[NSDictionary dictionaryWithObjectsAndKeys:[NSNumber numberWithInt:1], PROGRESSION, STARTINGNEXT, PROGRESSPROPERTY, nil]];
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
                    expression = [expression insertString:@"*" atIndex:rangeOfFirstParenthesisToDoPhantom.location];
                }
                
                NSUInteger endLocation = [expression rangeOfString:@")"].location;
                NSUInteger startLocation = [expression rangeOfString:@"("].location+1;
                NSRange letterSearch = NSMakeRange(startLocation, 1);
                int nestedParenthesis = 1;
                while ((letterSearch.location+1)<=input.length) {
                    NSString *letterToCheck = [input substringWithRange:letterSearch];
                    if ([letterToCheck isEqualToString:@")"]) {
                        nestedParenthesis--;
                        if (!nestedParenthesis) {
                            endLocation=letterSearch.location;
                            nestedParenthesis=-100;
                        }
                    } else if ([letterToCheck isEqualToString:@"("]) {
                        nestedParenthesis++;
                    }
                    
                    NSUInteger nextLetter = letterSearch.location + 1;
                    letterSearch = NSMakeRange(nextLetter, 1);
                }
                if (endLocation>100) endLocation = input.length;
                NSRange rangeOfParenthesis = NSMakeRange(startLocation, (endLocation-startLocation));
                NSString *inParenthesis = [input substringWithRange:rangeOfParenthesis];
                
                NumberValue numberInParenthesis=[ProgramBrain maybeAnalyzeInput:inParenthesis delegate:delegate];
                if (!GoodValue(numberInParenthesis)) return error(numberInParenthesis.error);
                
                BOOL specialBeginning = NO;
                
                if (startLocation>=5 && !specialBeginning) {
                    NSRange range4before = NSMakeRange((startLocation-5), 4);
                    NSString *beforeParenthesis4 = [input substringWithRange:range4before];
                    
                    
                    if ([beforeParenthesis4 isEqualToString:@"sqrt"]) {
                        specialBeginning=YES;
                        if (numberInParenthesis.imaginaryPart) {
                            return error(ComplexError);
                        }
                        numberInParenthesis=SquareRoot(numberInParenthesis);/*
                                                                             if (numberInParenthesis.value<0) {
                                                                             numberInParenthesis.imaginaryPart = sqrt(-1*numberInParenthesis.value);
                                                                             numberInParenthesis.value = 0;
                                                                             } else {
                                                                             numberInParenthesis.value = sqrt(numberInParenthesis.value);
                                                                             }*/
                        input = [input stringByReplacingCharactersInRange:range4before withString:@""];
                        rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-4), rangeOfParenthesis.length);
                    } else if ([beforeParenthesis4 isEqualToString:@"atan"]) {//input ratio output radian or degree, depending on setting
                        specialBeginning=YES;
                        if (numberInParenthesis.imaginaryPart) {
                            return error(ComplexError);
                        }
                        numberInParenthesis.value = atan(numberInParenthesis.value);//radians
                        BOOL inDegrees = ![delegate valueForSettingTitle:@"Radians"];
                        numberInParenthesis.unit=Radian;
                        if (inDegrees) {
                            numberInParenthesis = Multiply(numberInParenthesis,value(180/M_PI));
                            numberInParenthesis.unit=Degree;
                        }
                        input = [input stringByReplacingCharactersInRange:range4before withString:@""];
                        rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-4), rangeOfParenthesis.length);
                    } else if ([beforeParenthesis4 isEqualToString:@"acot"]) {
                        specialBeginning=YES;
                        if (numberInParenthesis.imaginaryPart) {
                            return error(ComplexError);
                        }
                        numberInParenthesis.value = atan(Divide(value(1),numberInParenthesis).value);//radians
                        BOOL inDegrees = ![delegate valueForSettingTitle:@"Radians"];
                        numberInParenthesis.unit=Radian;
                        if (inDegrees) {
                            numberInParenthesis = Multiply(numberInParenthesis,value(180/M_PI));
                            numberInParenthesis.unit=Degree;
                        }
                        input = [input stringByReplacingCharactersInRange:range4before withString:@""];
                        rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-4), rangeOfParenthesis.length);
                    } else if ([beforeParenthesis4 isEqualToString:@"asin"]) {
                        specialBeginning=YES;
                        if ((numberInParenthesis.value<-1)||(numberInParenthesis.value>1))return error(DomainError);
                        if (numberInParenthesis.imaginaryPart) {
                            return error(ComplexError);
                        }
                        numberInParenthesis.value = asin(numberInParenthesis.value);//radians
                        numberInParenthesis.unit=Radian;
                        BOOL inDegrees = ![delegate valueForSettingTitle:@"Radians"];
                        //numberInParenthesis.unit=Radian;
                        if (inDegrees) {
                            numberInParenthesis = Multiply(numberInParenthesis,value(180/M_PI));
                            numberInParenthesis.unit=Degree;
                        }
                        input = [input stringByReplacingCharactersInRange:range4before withString:@""];
                        rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-4), rangeOfParenthesis.length);
                    } else if ([beforeParenthesis4 isEqualToString:@"acsc"]) {
                        specialBeginning=YES;
                        if ((numberInParenthesis.value>-1)&&(numberInParenthesis.value<1))return error(DomainError);
                        if (numberInParenthesis.imaginaryPart) {
                            return error(ComplexError);
                        }
                        numberInParenthesis.value = asin(Divide(value(1),numberInParenthesis).value);//radians
                        numberInParenthesis.unit=Radian;
                        BOOL inDegrees = ![delegate valueForSettingTitle:@"Radians"];
                        numberInParenthesis.unit=Radian;
                        if (inDegrees) {
                            numberInParenthesis = Multiply(numberInParenthesis,value(180/M_PI));
                            numberInParenthesis.unit=Degree;
                        }
                        input = [input stringByReplacingCharactersInRange:range4before withString:@""];
                        rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-4), rangeOfParenthesis.length);
                    } else if ([beforeParenthesis4 isEqualToString:@"acos"]) {
                        specialBeginning=YES;
                        if ((numberInParenthesis.value<-1)||(numberInParenthesis.value>1))return error(DomainError);
                        if (numberInParenthesis.imaginaryPart) {
                            return error(ComplexError);
                        }
                        numberInParenthesis.value = acos(numberInParenthesis.value);//radians
                        numberInParenthesis.unit=Radian;
                        BOOL inDegrees = ![delegate valueForSettingTitle:@"Radians"];
                        numberInParenthesis.unit=Radian;
                        if (inDegrees) {
                            numberInParenthesis = Multiply(numberInParenthesis,value(180/M_PI));
                            numberInParenthesis.unit=Degree;
                        }
                        input = [input stringByReplacingCharactersInRange:range4before withString:@""];
                        rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-4), rangeOfParenthesis.length);
                    } else if ([beforeParenthesis4 isEqualToString:@"asec"]) {
                        specialBeginning=YES;
                        if ((numberInParenthesis.value>-1)&&(numberInParenthesis.value<1))return error(DomainError);
                        if (numberInParenthesis.imaginaryPart) {
                            return error(ComplexError);
                        }
                        numberInParenthesis.value = acos(Divide(value(1),numberInParenthesis).value);//radians
                        numberInParenthesis.unit=Radian;
                        BOOL inDegrees = ![delegate valueForSettingTitle:@"Radians"];
                        numberInParenthesis.unit=Radian;
                        if (inDegrees) {
                            numberInParenthesis = Multiply(numberInParenthesis,value(180/M_PI));
                            numberInParenthesis.unit=Degree;
                        }
                        input = [input stringByReplacingCharactersInRange:range4before withString:@""];
                        rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-4), rangeOfParenthesis.length);
                    }
                    if (specialBeginning) {
                        if (![[input letterBefore:beforeParenthesis4] isOperation]){
                            input = [input stringByReplacingOccurrencesOfString:beforeParenthesis4 withString:[@"*" stringByAppendingString:beforeParenthesis4]];
                            range4before=NSMakeRange(range4before.location+1, range4before.length);
                            rangeOfParenthesis=NSMakeRange(rangeOfParenthesis.location+1, rangeOfParenthesis.length);
                        }
                    }
                }
                if (startLocation>=4 && !specialBeginning) {
                    NSRange range3before = NSMakeRange((startLocation-4), 3);
                    NSString *beforeParenthesis3 = [input substringWithRange:range3before];
                    
                    if ([beforeParenthesis3 isEqualToString:@"log"]) {
                        specialBeginning=YES;
                        if (numberInParenthesis.imaginaryPart) {
                            return error(ComplexError);
                        }
                        if (numberInParenthesis.value>0) numberInParenthesis.value = log10(numberInParenthesis.value);
                        else return error(DomainError);
                        input = [input stringByReplacingCharactersInRange:range3before withString:@""];
                        rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-3), rangeOfParenthesis.length);
                    } else if ([beforeParenthesis3 isEqualToString:@"sin"]) {
                        specialBeginning=YES;
                        if (numberInParenthesis.imaginaryPart) {
                            return error(ComplexError);
                        }
                        NSString *string = [self displayForValue:numberInParenthesis delegate:delegate];
                        numberInParenthesis.value = sin([ProgramBrain analyzeAngle:string outputDefault:NO delegate:delegate].value);
                        input = [input stringByReplacingCharactersInRange:range3before withString:@""];
                        rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-3), rangeOfParenthesis.length);
                    } else if ([beforeParenthesis3 isEqualToString:@"csc"]) {
                        specialBeginning=YES;
                        NSString *string = [self displayForValue:numberInParenthesis delegate:delegate];
                        numberInParenthesis.value = 1/sin([ProgramBrain analyzeAngle:string outputDefault:NO delegate:delegate].value);
                        input = [input stringByReplacingCharactersInRange:range3before withString:@""];
                        rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-3), rangeOfParenthesis.length);
                    } else if ([beforeParenthesis3 isEqualToString:@"cos"]) {
                        specialBeginning=YES;
                        NSString *angle = [self displayForValue:numberInParenthesis delegate:delegate];
                        numberInParenthesis.value = cos([ProgramBrain analyzeAngle:angle outputDefault:NO delegate:delegate].value);
                        input = [input stringByReplacingCharactersInRange:range3before withString:@""];
                        rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-3), rangeOfParenthesis.length);
                    } else if ([beforeParenthesis3 isEqualToString:@"sec"]) {
                        specialBeginning=YES;
                        NSString *angle = [self displayForValue:numberInParenthesis delegate:delegate];
                        numberInParenthesis.value = 1/cos([ProgramBrain analyzeAngle:angle outputDefault:NO delegate:delegate].value);
                        input = [input stringByReplacingCharactersInRange:range3before withString:@""];
                        rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-3), rangeOfParenthesis.length);
                    } else if ([beforeParenthesis3 isEqualToString:@"tan"]) {
                        specialBeginning=YES;
                        NSString *angle = [self displayForValue:numberInParenthesis delegate:delegate];
                        numberInParenthesis.value = tan([ProgramBrain analyzeAngle:angle outputDefault:NO delegate:delegate].value);
                        input = [input stringByReplacingCharactersInRange:range3before withString:@""];
                        rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-3), rangeOfParenthesis.length);
                    } else if ([beforeParenthesis3 isEqualToString:@"cot"]) {
                        specialBeginning=YES;
                        NSString *angle = [self displayForValue:numberInParenthesis delegate:delegate];
                        numberInParenthesis.value = 1/tan([ProgramBrain analyzeAngle:angle outputDefault:NO delegate:delegate].value);
                        input = [input stringByReplacingCharactersInRange:range3before withString:@""];
                        rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-3), rangeOfParenthesis.length);
                    } else if ([beforeParenthesis3 isEqualToString:@"abs"]) {
                        specialBeginning=YES;
                        numberInParenthesis = [ProgramBrain numberAbsoluteValue:numberInParenthesis];
                        input = [input stringByReplacingCharactersInRange:range3before withString:@""];
                        rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-3), rangeOfParenthesis.length);
                    } else if ([beforeParenthesis3 isEqualToString:@"int"]) {
                        if (numberInParenthesis.imaginaryPart) {
                            return error(ComplexError);
                        }
                        specialBeginning=YES;
                        double old = numberInParenthesis.value;
                        numberInParenthesis.value = [ProgramBrain leastInteger:numberInParenthesis.value];
                        double difference = old-numberInParenthesis.value;
                        if (difference>=.92) return error(DomainError);
                        input = [input stringByReplacingCharactersInRange:range3before withString:@""];
                        rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-3), rangeOfParenthesis.length);
                    } else if ([beforeParenthesis3 isEqualToString:@"@%!"]) {
                        specialBeginning=YES;
                        numberInParenthesis = Multiply(value(-1), numberInParenthesis);
                        input = [input stringByReplacingCharactersInRange:range3before withString:@""];
                        rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-3), rangeOfParenthesis.length);
                    }
                    if (specialBeginning) {
                        if (![[input letterBefore:beforeParenthesis3] isOperation]){
                            input = [input stringByReplacingOccurrencesOfString:beforeParenthesis3 withString:[@"*" stringByAppendingString:beforeParenthesis3]];
                            range3before=NSMakeRange(range3before.location+1, range3before.length);
                            rangeOfParenthesis=NSMakeRange(rangeOfParenthesis.location+1, rangeOfParenthesis.length);
                        }
                    }
                }
                if (startLocation>=3 && !specialBeginning) {
                    NSRange range2before = NSMakeRange((startLocation-3), 2);
                    NSString *beforeParenthesis2 = [input substringWithRange:range2before];
                    
                    if ([beforeParenthesis2 isEqualToString:@"ln"]) {
                        specialBeginning=YES;
                        if (numberInParenthesis.imaginaryPart) {
                            return error(ComplexError);
                        }
                        if (numberInParenthesis.value>0) numberInParenthesis.value = log(numberInParenthesis.value);
                        else return error(DomainError);
                        input = [input stringByReplacingCharactersInRange:range2before withString:@""];
                        rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-2), rangeOfParenthesis.length);
                    }
                    if (specialBeginning) {
                        if (specialBeginning) {
                            if ([input letterBeforeIsntOperation:beforeParenthesis2]){
                                input = [input stringByReplacingOccurrencesOfString:beforeParenthesis2 withString:[@"*" stringByAppendingString:beforeParenthesis2]];
                                range2before=NSMakeRange(range2before.location+1, range2before.length);
                                rangeOfParenthesis=NSMakeRange(rangeOfParenthesis.location+1, rangeOfParenthesis.length);
                            }
                        }
                    }
                }
                NSString *toReplace = [ProgramBrain replacementForValue:numberInParenthesis delegate:delegate];
                if (numberInParenthesis.value<0) toReplace = [@"@%!" stringByAppendingString:[toReplace deleteSubstring:@"-"]];
                
                BOOL onlyParenthesis=NO;
                if ([[input deleteSubstring:inParenthesis] equals:@"()"]) onlyParenthesis=YES;
                
                input = [input stringByReplacingCharactersInRange:rangeOfParenthesis withString:toReplace];
                
                if ([input letterBeforeIsntOperation:@"("]){
                    input = [input stringByReplacingOccurrencesOfString:@"(" withString:@"*("];
                }
                if ([input rangeOfString:@"("].length) {
                    input = [input deleteFirst:@"("];
                }
                
                if ([input rangeOfString:@")"].length) {
                    input = [input deleteFirst:@")"];
                }
                
                
                if (onlyParenthesis) {
                    return numberInParenthesis;
                }
            } else if ([ProgramBrain string:input containsString:@"+"]/* && ![ProgramBrain string:input containsString:@"e+"]*/) {
                
                NSArray *partsToAdd = [input componentsSeparatedByString:@"+"];
                
                NumberValue sum = value(0);
                
                for (NSString *partToAdd in partsToAdd) {//for every string
                    NumberValue nextPart = [ProgramBrain maybeAnalyzeInput:partToAdd delegate:delegate];
                    if (GoodValue(nextPart)) sum = Add(sum, nextPart);
                    else return error(nextPart.error);
                }
                input = [self displayForValue:sum delegate:delegate];
                return sum;
            } else if ([ProgramBrain string:input containsString:@"-"]) {
                NSArray *partsToSubtract = [input componentsSeparatedByString:@"-"];
                NumberValue start = [ProgramBrain maybeAnalyzeInput:[partsToSubtract objectAtIndex:0] delegate:delegate];
                NumberValue difference = value(0);
                for (NSString *part in partsToSubtract) {//for every string
                    NumberValue nextPart = [ProgramBrain maybeAnalyzeInput:part delegate:delegate];
                    if (GoodValue(nextPart)) difference = Subtract(difference,nextPart);
                    else return error(nextPart.error);
                }
                difference=Add(Add(difference, start), start);
                return difference;
            } else if ([ProgramBrain string:input containsString:@"*"]) {
                NSArray *partsToMultiply = [input componentsSeparatedByString:@"*"];
                NumberValue product = value(1);
                for (int n=0; n<partsToMultiply.count; n++) {//for every string
                    NumberValue nextPart = [ProgramBrain maybeAnalyzeInput:[partsToMultiply objectAtIndex:n] delegate:delegate];
                    if (GoodValue(nextPart)) product = Multiply(product, nextPart);
                    else return error(nextPart.error);
                }
                return product;
            } else if ([ProgramBrain string:input containsString:@"/"]) {
                NSArray *partsToDivide = [input componentsSeparatedByString:@"/"];
                NumberValue quotient = [ProgramBrain maybeAnalyzeInput:[partsToDivide objectAtIndex:0] delegate:delegate];
                for (int n=1; n<partsToDivide.count; n++) {//for every string
                    NumberValue divisor = [ProgramBrain maybeAnalyzeInput:[partsToDivide objectAtIndex:n] delegate:delegate];
                    if (![ProgramBrain numberAbsoluteValue:divisor].value) return error(DivideByZero);
                    if (([ProgramBrain numberAbsoluteValue:divisor].value<.007) && ([ProgramBrain numberAbsoluteValue:divisor].value>-.007)) {
                        return error(DivideByZero);
                    }
                    quotient = Divide(quotient, divisor);
                }
                return quotient;
            } else if ([ProgramBrain string:input containsString:@"e"]) {
                NSArray *partsToScientificNotate = [input componentsSeparatedByString:@"e"];
                NumberValue decimalLonghand = [ProgramBrain maybeAnalyzeInput:[partsToScientificNotate objectAtIndex:0] delegate:delegate];
                decimalLonghand = Multiply(decimalLonghand, value(pow(10, [self maybeAnalyzeInput:[[[partsToScientificNotate objectAtIndex:1] stringByReplacingOccurrencesOfString:@"+" withString:@""] stringByReplacingOccurrencesOfString:@"-" withString:@""] delegate:delegate].value)));
                return decimalLonghand;
                
                //analyzedInput=[input doubleValue];
            } else if ([ProgramBrain string:input containsString:@"^"]) {
                NSArray *partsToExponent = [input componentsSeparatedByString:@"^"];
                NumberValue decimalLonghand = [ProgramBrain maybeAnalyzeInput:[partsToExponent objectAtIndex:0] delegate:delegate];
                NumberValue initialDecimal = decimalLonghand;
                for (int n=1; n<partsToExponent.count; n++) {
                    NumberValue exponent = [ProgramBrain maybeAnalyzeInput:[partsToExponent objectAtIndex:n] delegate:delegate];
                    if (exponent.imaginaryPart) {
                        return error(ComplexError);
                    }
                    if (exponent.value==floor(exponent.value)) {
                        if (exponent.value<0) {
                            exponent.value*=-1;
                            decimalLonghand=Divide(value(1),decimalLonghand);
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
            } else {
                if ([input hasSuffix:@"%"]) {
                    NSString *allbutPercent=[input substringToIndex:input.length-1];
                    analyzedInput=[ProgramBrain maybeAnalyzeInput:allbutPercent delegate:delegate];
                    analyzedInput=Divide(analyzedInput, value(100));
                    return analyzedInput;
                } else if ([input hasSuffix:@"!"]) {
                    NSString *allbutExclamation=[input substringToIndex:input.length-1];
                    int factorialNumber =floor([ProgramBrain maybeAnalyzeInput:allbutExclamation delegate:delegate].value);
                    if (abs(factorialNumber)>20) {
                        return error(Overflow);
                    }
                    int fact=factorial(factorialNumber);
                    analyzedInput.value=fact;
                    analyzedInput.unit=Int;
                    if (!analyzedInput.value) return error(Overflow);
                    return analyzedInput;
                } else if ([input hasSuffix:@"i"]) {//imaginary!
                    NSString *allbutI=[input substringToIndex:input.length-1];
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
        [ProgramBrain sendMessage:ANALYZEINPUTPROGRESS withObject:delegate andUserInfo:[NSDictionary dictionaryWithObjectsAndKeys:[NSNumber numberWithInt:1], PROGRESSION, ENDINGNEXT, PROGRESSPROPERTY, nil]];
    }
    NSLog(@"Evaluated %g", analyzedInput);
    return analyzedInput;
}

#pragma mark Analyze Function

- (double)analyzeFunctionRadians:(BOOL)radians {
    NSString *functionString=[NSString stringWithString:self];
    if (self.length>=3) {
        NSRange rangeOfBetweenParenthesis = NSMakeRange(1, self.length-2);
        NSString *between = [self substringWithRange:rangeOfBetweenParenthesis];
        NSString *left = [self deleteSubstring:between];
        if ([left equals:@"()"]) {
            double betweendoublevalue = [between doubleValue];
            NSString *betweenStringFromDouble=[NSString stringWithFormat:@"%g", betweendoublevalue];
            if ([between isEqualToString:betweenStringFromDouble]) {
                return betweendoublevalue;
            }
        }
    }
    
    int howManyTimes = 1;
    int nested = 0;
    for (int indexForNested=0; indexForNested<self.length; indexForNested++) {
        NSRange rangeForSearch = NSMakeRange(indexForNested, 1);
        NSString *theLetter = [self substringWithRange:rangeForSearch];
        if ([theLetter isEqualToString:@"("]) {
            if (nested==0) {
                howManyTimes++;
            }
            nested ++;
        } else if ([theLetter isEqualToString:@")"]) {
            nested--;
        }
    }
    
    for (int iterations=1; iterations<=howManyTimes; iterations++) {//many times
        ///PEMDAS!
        if ([self containsString:@"("]) {
            NSRange rangeOfEnd = [self rangeOfString:@")"];
            int rangeOfEndLocation = rangeOfEnd.location+1;
            if (self.length>rangeOfEndLocation) {
                NSRange rangeOfAfter = NSMakeRange(rangeOfEndLocation, 1);
                NSString *after = [self substringWithRange:rangeOfAfter];
                if (![after isOperation]&&![after isEqualToString:@")"]&&![after isEqualToString:@"%"]&&![after isEqualToString:@"!"]) {
                    functionString = [self stringByReplacingCharactersInRange:rangeOfEnd withString:@")*"];
                }
            }
            int locationOfFirstParenthesis = [functionString rangeOfString:@"("].location;
            NSString *beforeParenthesis = [functionString substringToIndex:locationOfFirstParenthesis];
            if ([functionString letterBeforeIsntOperation:@"("]&& ![beforeParenthesis hasSuffix:@"sqrt"] && ![beforeParenthesis hasSuffix:@"sin"] && ![beforeParenthesis hasSuffix:@"csc"] && ![beforeParenthesis hasSuffix:@"cos"] && ![beforeParenthesis hasSuffix:@"sec"] && ![beforeParenthesis hasSuffix:@"tan"] && ![beforeParenthesis hasSuffix:@"cot"] && ![beforeParenthesis hasSuffix:@"abs"] && ![beforeParenthesis hasSuffix:@"log"] && ![beforeParenthesis hasSuffix:@"int"] && ![beforeParenthesis hasSuffix:@"ln"] && ![beforeParenthesis hasSuffix:NEGATIVE]) {//no asin because it has prefix sin already
                functionString = [functionString insertString:@"*" atIndex:locationOfFirstParenthesis];
                locationOfFirstParenthesis++;
            }
            
            NSUInteger endLocation = [functionString rangeOfString:@")"].location;
            NSUInteger startLocation = locationOfFirstParenthesis+1;
            NSRange letterSearch = NSMakeRange(startLocation, 1);
            int nestedParenthesis = 1;
            while (letterSearch.location<functionString.length) {
                if (nestedParenthesis>-2) {
                    NSString *letterToCheck = [functionString substringWithRange:letterSearch];
                    if ([letterToCheck isEqualToString:@")"]) {
                        nestedParenthesis--;
                        if (!nestedParenthesis) {
                            endLocation=letterSearch.location;
                            nestedParenthesis=-100;
                        }
                    } else if ([letterToCheck isEqualToString:@"("]) {
                        nestedParenthesis++;
                    }
                }
                int nextLetter = letterSearch.location + 1;
                letterSearch = NSMakeRange(nextLetter, 1);
            }
            if (endLocation>100) endLocation = functionString.length;
            NSRange rangeOfParenthesis = NSMakeRange(startLocation, (endLocation-startLocation));
            NSString *inParenthesis = [functionString substringWithRange:rangeOfParenthesis];
            
            double numberInParenthesis=[inParenthesis maybeAnalyzeFunctionRadians:radians];
            if (numberInParenthesis==NIL_VALUE) return NIL_VALUE;
            
            BOOL specialBeginning = NO;
            
            if (startLocation>=5) {
                NSRange range4before = NSMakeRange((startLocation-5), 4);
                NSString *beforeParenthesis4 = [functionString substringWithRange:range4before];
                
                if ([beforeParenthesis4 equals:@"sqrt"]) {
                    specialBeginning=YES;
                    if (numberInParenthesis<0) return NIL_VALUE;
                    numberInParenthesis = sqrt(numberInParenthesis);
                } else if ([beforeParenthesis4 equals:@"atan"]) {
                    specialBeginning=YES;
                    numberInParenthesis = atan(numberInParenthesis);//radians
                    if (!radians) numberInParenthesis*=180/M_PI;
                } else if ([beforeParenthesis4 equals:@"acot"]) {
                    specialBeginning=YES;
                    numberInParenthesis = atan(1/numberInParenthesis);//radians
                    if (!radians) numberInParenthesis*=180/M_PI;
                } else if ([beforeParenthesis4 equals:@"asin"]) {
                    specialBeginning=YES;
                    if ((numberInParenthesis<-1)||(numberInParenthesis>1))return NIL_VALUE;
                    numberInParenthesis = asin(numberInParenthesis);//radians
                    if (!radians) numberInParenthesis*=180/M_PI;
                } else if ([beforeParenthesis4 equals:@"acsc"]) {
                    specialBeginning=YES;
                    if ((numberInParenthesis>-1)&&(numberInParenthesis<1))return NIL_VALUE;
                    numberInParenthesis = asin(1/numberInParenthesis);//radians
                    if (!radians) numberInParenthesis*=180/M_PI;
                } else if ([beforeParenthesis4 equals:@"acos"]) {
                    specialBeginning=YES;
                    if ((numberInParenthesis<-1)||(numberInParenthesis>1))return NIL_VALUE;
                    numberInParenthesis = acos(numberInParenthesis);//radians
                    if (!radians) numberInParenthesis*=180/M_PI;
                } else if ([beforeParenthesis4 equals:@"asec"]) {
                    specialBeginning=YES;
                    if ((numberInParenthesis>-1)&&(numberInParenthesis<1))return NIL_VALUE;
                    numberInParenthesis = acos(1/numberInParenthesis);//radians
                    if (!radians) numberInParenthesis*=180/M_PI;
                }
                if (specialBeginning) {
                    functionString = [functionString deleteRange:range4before];
                    rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-4), rangeOfParenthesis.length);
                    if ([functionString letterBeforeIsntOperation:beforeParenthesis4]){
                        functionString = [functionString insertString:@"*" atIndex:range4before.location];
                        rangeOfParenthesis.location++;
                    }
                }
            }
            if (startLocation>=4 && !specialBeginning) {
                NSRange range3before = NSMakeRange((startLocation-4), 3);
                NSString *beforeParenthesis3 = [functionString substringWithRange:range3before];
                
                if ([beforeParenthesis3 equals:@"log"]) {
                    specialBeginning=YES;
                    if (numberInParenthesis>0) numberInParenthesis = log10(numberInParenthesis);
                    else return NIL_VALUE;
                } else if ([beforeParenthesis3 equals:@"sin"]) {
                    specialBeginning=YES;
                    if (!radians) numberInParenthesis*=M_PI/180;
                    numberInParenthesis = sin(numberInParenthesis);//input must be radians
                } else if ([beforeParenthesis3 equals:@"csc"]) {
                    specialBeginning=YES;
                    if (!radians) numberInParenthesis*=M_PI/180;
                    numberInParenthesis = 1/sin(numberInParenthesis);
                } else if ([beforeParenthesis3 equals:@"cos"]) {
                    specialBeginning=YES;
                    if (!radians) numberInParenthesis*=M_PI/180;
                    numberInParenthesis = cos(numberInParenthesis);
                } else if ([beforeParenthesis3 equals:@"sec"]) {
                    specialBeginning=YES;
                    if (!radians) numberInParenthesis*=M_PI/180;
                    numberInParenthesis = 1/cos(numberInParenthesis);
                } else if ([beforeParenthesis3 equals:@"tan"]) {
                    specialBeginning=YES;
                    if (!radians) numberInParenthesis*=M_PI/180;
                    numberInParenthesis = tan(numberInParenthesis);
                } else if ([beforeParenthesis3 equals:@"cot"]) {
                    specialBeginning=YES;
                    if (!radians) numberInParenthesis*=M_PI/180;
                    numberInParenthesis = 1/tan(numberInParenthesis);
                } else if ([beforeParenthesis3 equals:@"abs"]) {
                    specialBeginning=YES;
                    if (numberInParenthesis<0) numberInParenthesis*=-1;
                } else if ([beforeParenthesis3 equals:@"int"]) {
                    specialBeginning=YES;
                    double old = numberInParenthesis;
                    numberInParenthesis = floor(numberInParenthesis);
                    double difference = old-numberInParenthesis;
                    if (difference>=.92) return NIL_VALUE;//to achieve step graph
                } else if ([beforeParenthesis3 equals:NEGATIVE]) {
                    specialBeginning=YES;
                    numberInParenthesis*=-1;
                }
                if (specialBeginning) {
                    functionString = [functionString deleteRange:range3before];
                    rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-3), rangeOfParenthesis.length);
                    if ([functionString letterBeforeIsntOperation:beforeParenthesis3]){
                        functionString=[functionString insertString:@"*" atIndex:range3before.location];
                        rangeOfParenthesis.location++;
                    }
                }
            }
            if (startLocation>=3 && !specialBeginning) {
                NSRange range2before = NSMakeRange((startLocation-3), 2);
                NSString *beforeParenthesis2 = [functionString substringWithRange:range2before];
                
                if ([beforeParenthesis2 isEqualToString:@"ln"]) {
                    specialBeginning=YES;
                    if (numberInParenthesis>0) numberInParenthesis = log(numberInParenthesis);
                    else return NIL_VALUE;
                }
                if (specialBeginning) {
                    functionString = [functionString deleteRange:range2before];
                    rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-2), rangeOfParenthesis.length);
                    if ([functionString letterBeforeIsntOperation:beforeParenthesis2]){
                        functionString = [functionString insertString:@"*" atIndex:range2before.location];
                        rangeOfParenthesis.location++;
                    }
                }
            }
            NSString *toReplace = [NSString stringForDouble:numberInParenthesis];
            if (numberInParenthesis<0) toReplace = [@"@%!" stringByAppendingString:[toReplace deleteSubstring:@"-"]];
            
            if ([[functionString deleteSubstring:inParenthesis] isEqual:@"()"]){
                return numberInParenthesis;
            }
            
            functionString = [functionString stringByReplacingCharactersInRange:rangeOfParenthesis withString:toReplace];
            
            if ([functionString letterBeforeIsntOperation:@"("]){
                NSRange rangeOfFirstParenthesis=[functionString rangeOfString:@"("];
                functionString = [functionString insertString:@"*" atIndex:rangeOfFirstParenthesis.location];//all of them?
            }
            functionString = [functionString deleteFirst:@"("];
            functionString = [functionString deleteFirst:@"("];
            
            
        } else if ([functionString containsString:@"+"]) {
            
            NSArray *partsToAdd = [functionString componentsSeparatedByString:@"+"];
            double sum = 0;
            for (NSString *partToAdd in partsToAdd) {
                double nextPart = [partToAdd maybeAnalyzeFunctionRadians:radians];
                if (nextPart!=NIL_VALUE) sum += nextPart;
                else return NIL_VALUE;
            }
            return sum;
        } else if ([functionString containsString:@"-"]) {
            NSArray *partsToSubtract = [functionString componentsSeparatedByString:@"-"];
            BOOL isFirst=YES;
            double difference=0;
            for (NSString *part in partsToSubtract) {
                double nextPart = [part maybeAnalyzeFunctionRadians:radians];
                if (nextPart==NIL_VALUE) {
                    return NIL_VALUE;
                } else {
                    if (isFirst) {
                        difference=nextPart;
                        isFirst=NO;
                    } else {
                        difference-=nextPart;
                    }
                }
            }
            return difference;
        } else if ([functionString containsString:@"*"]) {
            NSArray *partsToMultiply = [functionString componentsSeparatedByString:@"*"];
            double product = 1;
            for (NSString *multiply in partsToMultiply) {//for every string
                double nextPart = [multiply maybeAnalyzeFunctionRadians:radians];
                if (nextPart!=NIL_VALUE) product *= nextPart;
                else return NIL_VALUE;
            }
            return product;
        } else if ([functionString containsString:@"/"]) {
            NSArray *partsToDivide = [functionString componentsSeparatedByString:@"/"];
            double quotient;
            BOOL n=NO;
            for (NSString *divisorString in partsToDivide) {//for every string
                double divisor = [divisorString maybeAnalyzeFunctionRadians:radians];
                if (n) {
                    if ((divisor<.07) && (divisor>-.07)) {
                        return NIL_VALUE;
                    }
                    quotient /= divisor;
                } else {
                    quotient=divisor;
                }
                n=YES;
            }
            return quotient;
        } else if ([functionString containsString:@"^"]) {
            NSArray *partsToExponent = [functionString componentsSeparatedByString:@"^"];
            double decimalLonghand;
            BOOL n=NO;
            for (NSString *exponentPart in partsToExponent) {
                double exponent = [exponentPart maybeAnalyzeFunctionRadians:radians];
                if (n) {//not the first one
                    double test = pow(decimalLonghand, exponent);
                    if (decimalLonghand<0) {
                        if (![[NSString stringWithFormat:@"%g", test] doubleValue]) {
                            return NIL_VALUE;
                        }
                    }
                    decimalLonghand = test;
                } else {
                    decimalLonghand = exponent;
                    n=YES;
                }
            }
            return decimalLonghand;
        } else {
            if ([functionString hasSuffix:@"%"]) {
                double times100=[functionString doubleValue];
                return times100/100;
            } else if ([functionString hasSuffix:@"!"]) {
                double(^factorial)(int) = ^(int tofactorial) {
                    if (tofactorial<=1) {
                        return (double)1;
                    }
                    return tofactorial*factorial(tofactorial-1);
                };
                int factorialNumber =floor([functionString doubleValue]);
                double factorialed=factorial(factorialNumber);
                if (!factorialed) return NIL_VALUE;
                return factorialed;
            }
        }
    }
    return [functionString doubleValue];
}

- (double)analyzeFunctionWithVariable:(NSString *)variable ofValue:(double)value radians:(BOOL)radians
{
    NSString *valueString = [NSString stringWithFormat:@"(%g)", value];
    if (!variable) {
        variable=@"x";
    }
    NSString *function=[self stringByReplacingOccurrencesOfString:variable withString:valueString];
    return [function analyzeFunctionRadians:radians];
}

- (double)maybeAnalyzeFunctionRadians:(BOOL)radians {
    double originalInputDoubleValue = [self doubleValue];
    NSString *stringMayBeDouble = [NSString stringWithFormat:@"%g",originalInputDoubleValue];
    if ([stringMayBeDouble isEqualToString:self]) {
        return originalInputDoubleValue;//2 for @"2" input or @"2-1" input
    }
    if (self.length>=4) {
        NSString *first3Letters = [self substringToIndex:3];
        if ([first3Letters isEqual:NEGATIVE]) {
            NSString *positive = [self substringFromIndex:3];
            double positiveDoubleValue = [positive doubleValue];
            NSString *stringFromPositiveDoubleValue = [NSString stringWithFormat:@"%g", positiveDoubleValue];
            if ([stringFromPositiveDoubleValue isEqualToString:positive]) {
                return -1*positiveDoubleValue;
            }
        }
    }
    if ([self isEqualToString:NEGATIVE]) {
        return -1;
    }
    return [self analyzeFunctionRadians:radians];
}

#pragma mark Analyze Other Inputs

- (ThreeD)analyzePointDelegate:(id<ProgramBrainDelegateProtocol>)delegate {
    NSString *toAnalyze=[NSString stringWithString:self];
    ThreeD point;
    if ([[toAnalyze firstCharacter] equals:@"("]) {
        toAnalyze = [toAnalyze deleteRange:NSMakeRange(0, 1)];
    }
    if ([[toAnalyze lastCharacter] equals:@")"]) {
        toAnalyze = [toAnalyze deleteRange:NSMakeRange(toAnalyze.length, 1)];
    }
    int partsInCoordinate = [self occurancesOfString:@","]+1;
    NSArray *coordinateParts = [toAnalyze componentsSeparatedByString:@","];
    if (partsInCoordinate>=1) {
        point.x = [[coordinateParts objectAtIndex:0] maybeAnalyzeExpressionDelegate:delegate];
    } else {
        point.x=error(BlankInput);
    }
    if (partsInCoordinate>=2) {
        point.y=[[coordinateParts objectAtIndex:1] maybeAnalyzeExpressionDelegate:delegate];
    } else {
        point.y=error(BlankInput);
    }
    if (partsInCoordinate>=3) {
        point.z=[[coordinateParts objectAtIndex:2] maybeAnalyzeExpressionDelegate:delegate];
    } else {
        point.z=error(BlankInput);
    }
    return point;
}

- (Vector)analyzeVectorDelegate:(id <ProgramBrainDelegateProtocol>)delegate {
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
    ThreeD pointFromVectorString=[vectorString analyzePointDelegate:delegate];
    return VectorWithComponents(pointFromVectorString.x, pointFromVectorString.y, pointFromVectorString.z);
}

- (NumberValue)analyzeAngleOutputDefault:(BOOL)outputShouldBeDefault delegate:(id<ProgramBrainDelegateProtocol>)delegate {
    if (!self.length) {
        return error(BlankInput);
    }
    NumberValue angleInDegrees = value(0);
    NumberValue angleInRadians = value(0);
    BOOL inDegrees = ![delegate valueForSettingTitle:@"Radians"];
    if ([self hasSuffix:@"degrees"]) inDegrees=YES;
    if ([self hasSuffix:@"°"]) inDegrees=YES;
    if (inDegrees) {
        angleInDegrees = [self maybeAnalyzeExpressionDelegate:delegate];
        angleInRadians=Multiply(angleInDegrees, value(M_PI / 180));
    } else {
        angleInRadians = [self maybeAnalyzeExpressionDelegate:delegate];
    }
    BOOL outputDegree = (outputShouldBeDefault&&inDegrees);
    if (outputDegree) return angleInDegrees;
    else return angleInRadians;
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

#define PLUS @";;;;;"
#define MINUS @":::::"

+ (NSString *)displayOfVector:(Vector)vector delegate:(id<ProgramBrainDelegateProtocol>)delegate
{
    if (GoodVector(vector)) {
        return [NSString stringWithFormat:@"<%@, %@, %@>", [self displayOfValue:vector.deltaX delegate:delegate], [self displayOfValue:vector.deltaY delegate:delegate], [self displayOfValue:vector.deltaZ delegate:delegate]];
    }
    else {
        return @"Bad Vector";
    }
}

+ (NSString *)replacementForValue:(NumberValue)number delegate:(id <ProgramBrainDelegateProtocol>)delegate {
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
        if ([delegate valueForSettingTitle:@"Radians"]) {
            return realimagDisplay(number.value, number.imaginaryPart);
        } else {
            return [NSString stringWithFormat:@"%@°", realimagDisplay((number.value*180/M_PI),(number.imaginaryPart*180/M_PI))];
        }
    } else if (number.unit==Degree) {
        if ([delegate valueForSettingTitle:@"Radians"]) {
            return realimagDisplay((number.value/180*M_PI),(number.imaginaryPart/180*M_PI));
        } else {
            return [NSString stringWithFormat:@"%@°", realimagDisplay(number.value, number.imaginaryPart)];
        }
    }
    return realimagDisplay(number.value, number.imaginaryPart);
}

+ (NSString *)displayOfValue:(NumberValue)number delegate:(id<ProgramBrainDelegateProtocol>)delegate {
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
    NSString *(^realimagDisplay)(double, double) = ^(double real, double imag) {
        double minimum=-1*pow(10,-50);
        double maximum=pow(10, -50);
        if (!((minimum<imag)&&(imag<maximum))) {
            NSString *imagDisplay=[NSString stringWithFormat:@"%g", imag];
            if (imag==1) {
                imagDisplay=@"";
            } else if (imag==-1) {
                imagDisplay=@"-";
            }
            if (!((minimum<real)&&(real<maximum))) {
                return [NSString stringWithFormat:@"%g+%@i", real, imagDisplay];
            } else {
                return [NSString stringWithFormat:@"%@i", imagDisplay];
            }
        }
        else {
            if (real==-1*0) {//get rid of -0?
                real=0;
            }
            return [NSString stringWithFormat:@"%g",real];
        } 
    };
    if (number.unit==Radian) {
        if ([delegate valueForSettingTitle:@"Radians"]) {
            return realimagDisplay(number.value, number.imaginaryPart);
        } else {
            return [NSString stringWithFormat:@"%@°", realimagDisplay((number.value*180/M_PI),(number.imaginaryPart*180/M_PI))];
        }
    } else if (number.unit==Degree) {
        if ([delegate valueForSettingTitle:@"Radians"]) {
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
