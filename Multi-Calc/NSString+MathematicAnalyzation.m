//
//  NSString+MathematicAnalyzation.m
//  Multi-Calc
//
//  Created by Lee Danilek on 2/25/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "NSString+MathematicAnalyzation.h"
#import "Variables.h"
#import "Expression.h"
#import "DecimalNumber.h"

@implementation NSString (MathematicAnalyzation)

- (NSString *)replaceText:(NSString *)text withValue:(NSString *)value //replaces with (value)
{
    NSString *toReplace = [NSString stringWithFormat:@"(%@)", value];
    return [self stringByReplacingOccurrencesOfString:text withString:toReplace];
}

+ (NSSet *)operations {
    static NSSet *operations;
    if (!operations) {
        operations = [NSSet setWithObjects:@"+", @"-", @"*", @"/", @"^", nil];
    }
    return operations;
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
    if ([self containsSwear]) {
        return @"Stop it";
    } else if ([self containsDrug]) {
        return @"Forget it";
    } else if ([self isBad]) {
        return @"I hate U 2";
    } else if ([self isGood]) {
        return @"That's nice";
    }
    if ([self containsString:STORE]) {
        return [self pad];
    }
    NSString *preRendered = [self pad];
    
    for (NSString *variable in [Variables variables]) {
        if ([preRendered containsString:variable]) {
            NSString *value = [[Variables variable:variable] display];
            if ([self containsString:@"!"]) {
                preRendered=[preRendered stringByReplacingOccurrencesOfString:variable withString:value];
            }
            preRendered=[preRendered replaceText:variable withValue:value];
        }
    }
    preRendered=[preRendered replaceSymbols];//replace greek letters
    for (NSString *constant in [Variables constants]) {
        if ([preRendered containsString:constant]) {
            NSString *value = [[[Variables constants] objectForKey:constant] description];
            //replace constants
            if (![constant equals:@"e"]) {
                preRendered=[preRendered replaceText:constant withValue:value];
            } else if ([preRendered equals:@"e"]) {
                return value;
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
    int nestedParenthesis = 0;
    int startingNestedParenthesis=0;
    int endingNestedParenthesis=0;
    for (int indexOfLetter=0; indexOfLetter<self.length; indexOfLetter++) {
        NSRange rangeOfLetter = NSMakeRange(indexOfLetter, 1);
        NSString *letter = [self substringWithRange:rangeOfLetter];
        if ([letter equals:@"("]) {
            nestedParenthesis++;
        } else if ([letter equals:@")"]) {
            nestedParenthesis--;
            if (nestedParenthesis<0) {
                startingNestedParenthesis--;
            }
        }
    }
    endingNestedParenthesis=nestedParenthesis-startingNestedParenthesis;
    for (int n=0; n>startingNestedParenthesis; n--) {
        padded = [@"(" stringByAppendingString:padded];
    }
    for (int n=0; n<endingNestedParenthesis; n++) {
        padded=[padded stringByAppendingString:@")"];
    }
    while ([padded occurancesOfString:@"("]>[padded occurancesOfString:@")"]) {
        padded=[padded stringByAppendingString:@")"];
    }
    while ([padded occurancesOfString:@")"]>[padded occurancesOfString:@"("]) {
        padded=[@"(" stringByAppendingString:padded];
    }
    
    return padded;
}



#pragma mark Analyze Expression

#define PLUS @";;;;;"
#define MINUS @":::::"

- (NumberValue *)error {
    if ([self isEqualToString:ERROR_DIVIDEBYZERO]) {
        return [NumberValue error:ERROR_DIVIDEBYZERO];
    } else if ([self isEqualToString:ERROR_BLANKINPUT]) {
        return [NumberValue error:ERROR_BLANKINPUT];
    } else if ([self isEqualToString:ERROR_OVERFLOW]) {
        return [NumberValue error:ERROR_OVERFLOW];
    } else if ([self isEqualToString:ERROR_COMPLEX]) {
        return [NumberValue error:ERROR_COMPLEX];
    } else if ([self isEqualToString:ERROR_DOMAIN]) {
        return [NumberValue error:ERROR_DOMAIN];
    } else if ([self isEqualToString:ERROR_INVALIDINPUT]) {
        return [NumberValue error:ERROR_INVALIDINPUT];
    } else {
        return [NumberValue value:0];
    }
}

- (NumberValue *)maybeAnalyzeExpression {
    NumberValue *answer = [[Expression expressionForString:[self preRenderForCalculation]] numberValue];
    return answer;
}


- (DecimalNumber *)decimalNumberValue {
    return [DecimalNumber decimalNumberWithString:self];
}

- (NumberValue *)analyzeExpression {
    if (!self.length) {
        return [NumberValue error:ERROR_BLANKINPUT];
    }
    if ([self equals:ERROR_DIVIDEBYZERO]) {
        return [NumberValue error:ERROR_DIVIDEBYZERO];
    }
    if ([self equals:ERROR_COMPLEX]) {
        return [NumberValue error:ERROR_COMPLEX];
    }
    if ([self equals:ERROR_OVERFLOW]) {
        return [NumberValue error:ERROR_OVERFLOW];
    }
    if ([self equals:ERROR_BLANKINPUT]) {
        return [NumberValue error:ERROR_BLANKINPUT];
    }
    if ([self equals:ERROR_DOMAIN]) {
        return [NumberValue error:ERROR_DOMAIN];
    }
    if ([self equals:ERROR_INVALIDINPUT]) {
        return [NumberValue error:ERROR_INVALIDINPUT];
    }
    NumberValue *analyzed;
    NSString *toCutDown = [NSString stringWithString:self];
    if ([self hasPrefix:@"-"]) {
        toCutDown=[self deleteFirst:@"-"];
    }
    BOOL justNumber = [[[[[[[[[[[[toCutDown deleteSubstring:@"0"] deleteSubstring:@"1"] deleteSubstring:@"2"] deleteSubstring:@"3"] deleteSubstring:@"4"] deleteSubstring:@"5"] deleteSubstring:@"6"] deleteSubstring:@"7"] deleteSubstring:@"8"] deleteSubstring:@"9"] deleteSubstring:@"."] equals:@""];
    if (justNumber) {
        DecimalNumber *number = [self decimalNumberValue];
        NumberValue *value = [NumberValue value:0];
        value.real=number;
        return value;
    }
    if (![toCutDown equals:self]) {
        return [[NEGATIVE stringByAppendingString:toCutDown] analyzeExpression];
    }
    BOOL noOperations=(![self containsString:@"+"] && ([self occurancesOfString:@"-"]==[self occurancesOfString:@"e-"]) && ![self containsString:@"*"] && ![self containsString:@"/"] && ![self containsString:@"^"] && ![self containsString:@"²"] && ![self containsString:@")"] && ![self containsString:@"("] && ![self containsString:DEGREE]);
    if (self.length>2) {
        NSString *first3Letters = [self substringToIndex:3];
        if ([first3Letters isEqual:NEGATIVE] && noOperations) {
            NSString *positive = [self substringFromIndex:3];
            if ([positive isEqualToString:@""]) return [NumberValue value:-1];
            if ([positive hasSuffix:@"i"]) {
                NumberValue *number = [NumberValue value:0];
                double positiveImaginary = [positive doubleValue];
                if (!positiveImaginary) {
                    positiveImaginary=1;
                }
                number.imaginaryPart=-1*positiveImaginary;
                return number;
            } else {
                return [NumberValue value:-1*[positive doubleValue]];
            }
        }
    }
    if ([self containsString:PLUS]&&noOperations) {
        return [[self stringByReplacingOccurrencesOfString:PLUS withString:@"+"] analyzeExpression];
    } else if ([self containsString:MINUS]&&noOperations) {
        return [[self stringByReplacingOccurrencesOfString:MINUS withString:@"-"] analyzeExpression];
    }
    BOOL point = [self hasPrefix:@"("]&&[self hasSuffix:@")"]&&[self containsString:@","];
    if ([self containsString:@"→"]) {
        analyzed = [self analyzeVariableSetter];
    } else if ([self hasSuffix:DEGREE]) {
        analyzed = (NumberValue *)[self analyzeAngle];
    } else if ([self hasSuffix:@">"]&&[self hasPrefix:@"<"]&&[self containsString:@","]) {
        analyzed = (NumberValue *)[self analyzeVector];
    } else if (point) {
        analyzed = (NumberValue *)[self analyzePoint];
    } else {
        analyzed = [self maybeAnalyzeExpression];
    }
    return analyzed;
}

- (NSString *)variable {
    NSString *variable;
    for (NSString *possibleVariable in @[@"a", @"b", @"c", @"d", @"z", @"r", @"n", THETA, @"t", @"y", @"x"]) {
        if ([self containsString:possibleVariable]) {
            variable=possibleVariable;
        }
    }
    return variable;
}

- (NSMutableDictionary *)analyze {
    if ([self containsString:STORE]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:[self copy],ANALYZEEXPRESSION,[self copy],ANALYZESIMPLIFIED, [self analyzeVariableSetter], ANALYZEANSWER, nil];
    }
    if ([[self pad] hasSuffix:DEGREE]) {
        return [NSDictionary dictionaryWithObjectsAndKeys:[self copy],ANALYZEEXPRESSION,[self copy], ANALYZESIMPLIFIED, [self analyzeAngle], ANALYZEANSWER, nil];
    }
    NSMutableDictionary *analyzedData = [[NSMutableDictionary alloc] init];
    NSLog(@"Analyze:%@", self);
    Expression *expression = [Expression expressionForString:[self preRenderForCalculation]];
    [analyzedData setObject:expression forKey:ANALYZEEXPRESSION];
    NSLog(@"Expression:%@", [expression display]);
    
    NumberValue *answer = [expression numberValue];//find answer from expression
    [analyzedData setObject:answer forKey:ANALYZEANSWER];
    NSLog(@"Answer:%@", answer);
    
    NSOperationQueue *dispatchQueue = [[NSOperationQueue alloc] init];
    NSBlockOperation *simplify = [NSBlockOperation blockOperationWithBlock:^ {
        Expression *simplified;
        BOOL shouldSimplify = (BOOL)!answer.error;
        if ([answer.error isEqualToString:ERROR_INCONSTANT]) {
            shouldSimplify=YES;
        }
        if (!shouldSimplify) {
            simplified = [expression copy];
        } else {
            simplified = [expression simplified];
        }
        if (simplified)[analyzedData setObject:simplified forKey:ANALYZESIMPLIFIED];
        NSLog(@"Simplified:%@", simplified);
        
        //NSSet *variables=[expression variables];
        NSString *independentVariable=[expression independentVariable];
        NSString *dependentVariable=[expression dependentVariable];
        
        ExpressionType derivative;
        if (![answer.error isEqualToString:ERROR_INCONSTANT]) {
            derivative=[DecimalNumber zero];
        } else {
            derivative = [expression derivativeWithRespectTo:independentVariable];
        }
        if (derivative)[analyzedData setObject:derivative forKey:ANALYZEDERIVATIVE];
        NSLog(@"Derivative:%@", derivative);
        
        ExpressionType antiderivative;
        antiderivative = [expression antiderivativeWithRespectTo:independentVariable];
        if (antiderivative)[analyzedData setObject:antiderivative forKey:ANALYZEANTIDERIVATIVE];
        NSLog(@"Antiderivative:%@", antiderivative);
        
        Function2Inputs function = [expression functionWithVariables:independentVariable :dependentVariable];
        if (function)[analyzedData setObject:function forKey:ANALYZEFUNCTION];
        
        //Function2Inputs slope = [expression slope];
        //[analyzedData setObject:slope forKey:ANALYZESLOPE];
        
        ImplicitValue roots = [expression implicitValueWithInput:independentVariable andGuess:dependentVariable];
        if (roots)[analyzedData setObject:roots forKey:ANALYZEROOTS];
    }];
    [dispatchQueue addOperation:simplify];
    
    return analyzedData;
}

- (NSString *)display {
    return self;
}

- (NumberValue *)analyzeVariableSetter {
    if ([self containsString:@"→"]) {
        NSArray *array = [self componentsSeparatedByString:@"→"];
        NumberValue *variableValue = [[array objectAtIndex:0] analyzeExpression];
        [Variables setVariable:[array lastObject] toValue:variableValue];
        return variableValue;
    }
    return [self analyzeExpression];
}

#pragma mark Analyze Other Inputs

- (NumberCoordinate *)analyzePoint {
    if (!self.length) {
        return [NumberCoordinate blankCoordinate];
    }
    NSString *toAnalyze=[NSString stringWithString:self];
    NumberCoordinate * point = [[NumberCoordinate alloc] init];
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
        point.x=[NumberValue error:ERROR_BLANKINPUT];
    }
    if (partsInCoordinate>=2) {
        point.y=[[coordinateParts objectAtIndex:1] analyzeExpression];
    } else {
        point.y=[NumberValue error:ERROR_BLANKINPUT];
    }
    if (partsInCoordinate>=3) {
        point.z=[[coordinateParts objectAtIndex:2] analyzeExpression];
    } else {
        point.z=[NumberValue error:ERROR_BLANKINPUT];
    }
    return point;
}

- (NumberVector *)analyzeVector {
    NumberVector *(^emptyVector)() = ^ {
        return [NumberVector blankVector];
    };
    if (!self.length) {
        return emptyVector();
    }
    NSString *vectorString= [NSString stringWithString:self];
    vectorString=[vectorString deleteSubstring:@"<"];
    vectorString=[vectorString deleteSubstring:@">"];
    NumberCoordinate *pointFromVectorString=[vectorString analyzePoint];
    return [[NumberVector alloc] initWithX:pointFromVectorString.x y:pointFromVectorString.y z:pointFromVectorString.z];
}

- (NumberAngle *)analyzeAngle {
    if (!self.length) {
        return [NumberAngle error:ERROR_BLANKINPUT];
    }
    BOOL inDegrees = ![Setting valueForSettingTitle:@"Radians"];
    if ([self hasSuffix:@"degrees"]) inDegrees=YES;
    if ([self hasSuffix:DEGREE]) inDegrees=YES;
    NumberAngle *angle = [[NumberAngle alloc] initWithNumberValue:[NumberValue number:[DecimalNumber one]]];
    if (inDegrees) {
        NumberValue *angleInDegrees = [[self deleteSubstring:DEGREE] analyzeExpression];
        angle.numberValue=[[angleInDegrees divideBy:[NumberValue number:[DecimalNumber number:180]]] multiplyBy:[NumberValue number:[DecimalNumber pi]]];
    } else {
        angle.numberValue = [self analyzeExpression];
    }
    return angle;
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

#define MAX_DIGITS 20

//base must be a power of newbase
//for example, go from 434 hexadec to 10000110100 by expanding each digit
- (NSString *)expandFromBase:(int)base toBase:(int)newBase power:(int)power {
    NSMutableString *expanded = [NSMutableString string];
    BOOL first=YES;
    for (NSString *letter in [self characters]) {
        NSString *subPart = [letter convertBase:base toBase:newBase];
        if (!first) {
            subPart = [subPart rightJustifyWithDigits:power pad:@"0"];
        } else first=NO;
        [expanded appendString:subPart];
    }
    return [expanded copy];
}

//are decimal points allowed?
//newbase must be a power of base
//for example, go from 10000110100 to 434 by contracting each digit
- (NSString *)contractFromBase:(int)base toBase:(int)newBase power:(int)power {
    NSMutableString *contracted = [NSMutableString string];
    NSString *padded = [self rightJustifyWithDigits:ceil(((double)self.length)/power)*power pad:@"0"];
    
    for (int location=0; location<padded.length; location+=power) {
        NSString *digitsToContract = [padded substringWithRange:NSMakeRange(location, power)];
        [contracted appendString:[[digitsToContract convertBase:base toBase:newBase] rightJustifyWithDigits:1 pad:@"0"]];
    }
    return [contracted copy];
}


//convert between bases
- (NSString *)convertBase:(int)base toBase:(int)newBase
{
    if (newBase==1||newBase==0) return @"";
    
    if (self.length>1) {
        //if base is a power of newbase, do it differently
        //example: newbase=2, base=8
        int exponent = 1;
        int power = 0;
        while (exponent<base) {
            exponent*=newBase;
            power++;
        }
        if (exponent==base) {
            return [self expandFromBase:base toBase:newBase power:power];
        }
        
        //maybe contract
        exponent=1;
        power=0;
        while (exponent<newBase) {
            exponent*=base;
            power++;
        }
        if (exponent==newBase && self.length>power && ![self containsString:@"."]) {//for recursion, don't recurse if length<=power
            return [self contractFromBase:base toBase:newBase power:power];
        }
    }
    
    NSArray *values = [NSString numbersAndAlphabetValues];
    
    double inDecimal = 0;
    if (base==inDecimal) {
        inDecimal = [self doubleValue];
    } else {
        //convert to Decimal
        double startingPlaceValue = 1;
        NSString *mutatingSelf = [NSString stringWithString:self];
        if ([mutatingSelf containsString:@"."]) {
            int decimalPlaces = (int)[mutatingSelf substringFromIndex:(int)[mutatingSelf rangeOfString:@"."].location+1].length;
            startingPlaceValue = 1/pow(base, decimalPlaces);
            mutatingSelf = [mutatingSelf deleteSubstring:@"."];
        }
        double placeValue = startingPlaceValue;
        NSArray *values = [NSString numbersAndAlphabetValues];
        for (int n=(int)mutatingSelf.length-1; n>=0; n--) {
            NSString *letter = [mutatingSelf substringWithRange:NSMakeRange(n, 1)];
            if ([letter isEqual:@"-"]) {
                inDecimal*=-1;
            } else {
                int valueOfLetter = (int)[values indexOfObject:letter];
                inDecimal += valueOfLetter*placeValue;
                placeValue *= base;
            }
        }
    }
    
    //now inDecimal is good
    NSMutableString *stringAnswer = [[NSMutableString alloc] initWithString:@""];
    double thePlaceValue = pow(newBase, MAX_DIGITS);
    BOOL firstPlaceValueFound = NO;
    while (thePlaceValue>=1) {
        int fullTimesItGoesIntoDecimal = floor(inDecimal/thePlaceValue);
        if (fullTimesItGoesIntoDecimal) firstPlaceValueFound=YES;
        int times = fullTimesItGoesIntoDecimal;
        int toSubtract = times*thePlaceValue;
        inDecimal -= toSubtract;
        
        if (firstPlaceValueFound) [stringAnswer appendString:[values objectAtIndex:fullTimesItGoesIntoDecimal]];
        
        thePlaceValue /= newBase;
    }
    
    //!convert to New Base From Decimal
    NSString *answer = [stringAnswer copy];
    return answer;
}

+ (NSString *)displayOfDouble:(double)doubleNumber {
    if (doubleNumber==-1*0) {//get rid of -0?
        doubleNumber=0;
    } else if (isnan(doubleNumber)) {
        return @"Invalid";
    }
    NSString *display = [NSString stringRepresentationOfDouble:doubleNumber];
    NSString *rounded = [display roundDecimalPlaces:[Setting valueForSettingTitle:@"Decimal Place Value"]];
    //NSLog(@"Display of %g is %@", doubleNumber, rounded);
    return rounded;
}


@end
