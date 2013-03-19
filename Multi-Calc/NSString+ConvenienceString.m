//
//  NSString+ConvenienceString.m
//  Multi-Calc
//
//  Created by Lee Danilek on 2/25/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "NSString+ConvenienceString.h"
#import "Setting.h"

@implementation NSString (ConvenienceString)

/*
- (NSString *)roundSigFigs:(NSUInteger)sigFigs {
    //self could be 3, 4, 39, 50, .0006
    if (sigFigs>=NSIntegerMax) {
        return [self copy];
    }
    NSMutableString *rounded = [NSMutableString string];
    NSInteger index = 0;
    while ([[rounded significantFigures] length]<sigFigs) {
        if (index>=self.length) {//append zeros
            if ([rounded containsString:@"."]) {
                [rounded appendString:@"0"];
            } else {
                [rounded appendString:@"."];
            }
        } else {
            [rounded appendString:[self substringWithRange:NSMakeRange(index, 1)]];
            index+=1;
        }
    }
    NSInteger necessaryCharacters = [self length];//minimum characters, for example 100 has 3 minimum characters
    NSRange rangeOfDecimal = [self rangeOfString:@"."];
    if (rangeOfDecimal.length==1) {//contains decimal
        necessaryCharacters = [self substringToIndex:rangeOfDecimal.location].length;
    }
    while ([rounded length]<necessaryCharacters) {
        [rounded appendString:@"0"];
    }
    if ([self hasSuffix:@"i"]) {
        [rounded appendString:@"i"];
    }
    return [rounded copy];
}*/

- (NSString *)significantFigures {
    NSString *justSigFigs = [[[self deleteSubstring:@"i"] deleteSubstring:@"-"] deleteSubstring:INFINITY_SYMBOL];
    if ([justSigFigs containsString:DECIMAL_POINT]) {//has decimal point
        //example: 5300.0 (5), 00.0520 (3)
        justSigFigs = [justSigFigs deleteFirst:DECIMAL_POINT];//doesn't matter where it is and will just get in the way
        while ([justSigFigs hasPrefix:@"0"]) {
            justSigFigs = [justSigFigs deleteRange:NSMakeRange(0, 1)];
        }
    } else {
        //examples: 535 (3), 502948 (6), 00004444 (4), 33330000 (4), 00055000 (2)
        while ([justSigFigs hasPrefix:@"0"]) {
            justSigFigs = [justSigFigs deleteRange:NSMakeRange(0, 1)];//delete first character
        }
        while ([justSigFigs hasSuffix:@"0"]) {
            justSigFigs = [justSigFigs deleteLastCharacter];
        }
    }
    return justSigFigs;
}

//round not precise
- (NSString *)roundDecimalPlaces:(NSInteger)decimalPlaces {
    return [self roundDecimalPlaces:decimalPlaces precise:NO];
}

- (NSString *)roundDecimalPlaces:(NSInteger)decimals precise:(BOOL)precise {
    NSMutableString *rounded = [NSMutableString stringWithString:self];
    BOOL negative = [self hasPrefix:@"-"];
    if (negative) {
        [rounded deleteCharactersInRange:NSMakeRange(0, 1)];//delete first character
    }
    BOOL imaginary = [self hasSuffix:@"i"];
    if (imaginary) {
        [rounded deleteCharactersInRange:NSMakeRange(rounded.length-1, 1)];//delete last character
    }
    
    NSRange decimalRange = [rounded rangeOfString:DECIMAL_POINT];
    NSInteger decimalIndex = decimalRange.location;
    if (decimalRange.length==1) {//decimal is in string
        [rounded deleteCharactersInRange:decimalRange];
    } else {
        decimalIndex=rounded.length;
    }
    
    NSInteger indexToRoundTo = decimalIndex+decimals;
    
    //now rounded is a string of digits
    if (indexToRoundTo<0) {//round to a negative index.
        if (indexToRoundTo==-1) {//result will either be 1000... or 0, DEPENDing on first digit
            unsigned short firstDigit = [[rounded firstCharacter] intValue];
            if (firstDigit<5) {
                //will be 0
                [rounded setString:@"0"];
            } else {
                //will be 10000000...
                [rounded setString:@"1"];
                while (rounded.length<decimalIndex+1) {
                    [rounded appendString:@"0"];
                }
            }
        } else {//rounding more than one decimal place
            //result must be 0
            [rounded setString:@"0"];
        }
        
    } else {//index to round to is non-negative
        
        //delete last digits, rounding up if necessary
        //check if rounding is necessary
        if (rounded.length>indexToRoundTo) {
            
            unsigned short mostSignificantDeletedDigit = [[rounded substringWithRange:NSMakeRange(indexToRoundTo, 1)] intValue];
            if (mostSignificantDeletedDigit>=5) {//round up
                //increase previous digit
                NSInteger indexToRoundUp = indexToRoundTo-1;
                unsigned short newDigit = [[rounded substringWithRange:NSMakeRange(indexToRoundUp, 1)] intValue]+1;//increase previous digit by 1
                while (newDigit==10) {
                    [rounded replaceCharactersInRange:NSMakeRange(indexToRoundUp, 1) withString:@"0"];//replace with 0.
                    indexToRoundUp--;
                    if (indexToRoundUp<0) {//ran off of number with 999, for example
                        return [self roundDecimalPlaces:-1*(rounded.length+1)];
                    }
                    newDigit = [[rounded substringWithRange:NSMakeRange(indexToRoundUp, 1)] intValue]+1;
                }
                [rounded setString:[rounded substringToIndex:indexToRoundTo]];
                
                //newdigit now holds the digit to go into indexToRoundUp. all digits afterwards should be 0
                [rounded replaceCharactersInRange:NSMakeRange(indexToRoundUp, 1) withString:[NSString stringWithFormat:@"%d", newDigit]];
                
            } else {//round down
                [rounded setString:[rounded substringToIndex:indexToRoundTo]];//lop off the end
            }
        }
        
        //delete trailing zeros
        while ([[rounded lastCharacter] isEqualToString:@"0"]) {
            [rounded deleteCharactersInRange:NSMakeRange(rounded.length-1, 1)];
        }
        
        //put zeros back in if needed.
        //If imprecise, keep size of number (500 not shortened to 5)
        //If precise, precision (50.0 not shortened to 50) or size (430 with 2 sig figs is not 4.3*10^2)
        while ((!precise&&rounded.length<decimalIndex) || (precise && rounded.length<indexToRoundTo)) {
            [rounded appendString:@"0"];
        }
        
        //(if precise and) if the last significant character is zero, make sure there is a decimal point to keep it significant
        BOOL lastCharacterIsZero = precise && [[rounded lastCharacter] isEqualToString:@"0"];
        
        //if precise and scientific notation is not needed, add zeros for size
        if (precise && !lastCharacterIsZero) {
            while (rounded.length<decimalIndex) {
                [rounded appendString:@"0"];
            }
        }
        
        //add in a decimal point if necessary
        if (rounded.length>decimalIndex) {//there should be a decimal point no matter what
            [rounded insertString:DECIMAL_POINT atIndex:decimalIndex];
            
        } else if (lastCharacterIsZero && rounded.length<decimalIndex) {
            //use scientific notation, like using sigfigs to display 3000 as 3.00×10^3
            //3000 rounded to -1 is now 300. should be 3.00×10^3
            //3000 rounded to -2 is now 30. should be 3.0×10^3
            int exponent = decimalIndex-1;
            [rounded appendFormat:@"×10^%d", exponent];
            [rounded insertString:DECIMAL_POINT atIndex:1];
            
        } else if (lastCharacterIsZero && rounded.length==decimalIndex) {//like rounding 3000 to 0 places. Should be "3000."
            [rounded appendString:DECIMAL_POINT];
        }
    }
    
    /*
    
    //delete trailing zeros and decimals
    if ([rounded containsString:@"."]) {
        while ([[rounded lastCharacter] equals:@"0"]) {
            rounded=[rounded substringToIndex:rounded.length-1];//delete trailing zeros
        }
        if ([[rounded lastCharacter] equals:@"."]) {
            rounded=[rounded substringToIndex:rounded.length-1];
        }
    }
    //now round
    if ([rounded containsString:@"."]) {
        NSRange rangeOfDecimal = [rounded rangeOfString:@"."];
        int locationOfDecimal = (int)rangeOfDecimal.location;
        int cutOff = locationOfDecimal+1+decimals;//index to cut
        if (cutOff<rounded.length) {//don't want to cut if don't have to (would crash)
            NSString *toRightOfDecimalAfterDelete = [rounded substringToIndex:cutOff];
            BOOL isAllZeros = [[[toRightOfDecimalAfterDelete deleteSubstring:@"0"] deleteSubstring:@"."] equals:@""];
            if (isAllZeros) {//scientific notation
                int indexOfDecimalPoint = locationOfDecimal+1;
                int placeValue=0;
                while ([[rounded letterAtIndex:indexOfDecimalPoint] equals:@"0"]) {
                    indexOfDecimalPoint++;
                    placeValue--;
                }
                rounded=[rounded substringFromIndex:indexOfDecimalPoint];
                indexOfDecimalPoint=1;
                placeValue--;
                rounded=[rounded stringByReplacingCharactersInRange:NSMakeRange(indexOfDecimalPoint, 0) withString:@"."];
                rounded = [rounded roundDecimalPlaces:decimals];
                rounded=[rounded stringByAppendingFormat:@"×10^%d", placeValue];
                
            } else {//cut
                if (cutOff+1<=rounded.length) {//bounds checking
                    NSString *digitAfterCutoff = [rounded substringWithRange:NSMakeRange(cutOff, 1)];
                    int intValue = [digitAfterCutoff intValue];
                    if (intValue>=5) {//round up
                        int lastDigitInt=10;
                        cutOff++;
                        double additionalPlaceValue=0;
                        BOOL roundingWholeNumbers = NO;
                        while (lastDigitInt==10) {//keep rounding up
                            cutOff--;
                            NSString *lastDigit = [rounded substringWithRange:NSMakeRange(cutOff-1, 1)];
                            if (![lastDigit isEqualToString:@"."]) {
                                lastDigitInt = [lastDigit intValue];
                                lastDigitInt++;
                            } else {
                                roundingWholeNumbers=YES;
                            }
                            if (roundingWholeNumbers&&[lastDigit equals:@"9"]) {
                                additionalPlaceValue++;
                            }
                            
                        }
                        
                        NSString *replacement = [NSString stringWithFormat:@"%d", lastDigitInt];
                        for (int n=0; n<additionalPlaceValue; n++) {
                            replacement=[replacement stringByAppendingString:@"0"];
                        }
                        rounded = [rounded stringByReplacingCharactersInRange:NSMakeRange(cutOff-1, 1) withString:replacement];
                        if (roundingWholeNumbers) {
                            cutOff=locationOfDecimal;
                        }
                    }
                }
                rounded=[rounded substringToIndex:cutOff];
            }
        }
        if (![rounded containsString:@"^"]) {
            if ([rounded containsString:@"."]) {
                //delete trailing zeros and decimals
                while ([[rounded lastCharacter] equals:@"0"]) {
                    rounded=[rounded substringToIndex:rounded.length-1];//delete trailing zeros
                }
                if ([[rounded lastCharacter] equals:@"."]) {
                    rounded=[rounded substringToIndex:rounded.length-1];
                }
            }
        }
    } else {//no decimal place
        //check if big number
        if (rounded.length>decimals+3) {//scientific notation
            int indexOfDecimalPoint=(int)rounded.length-1;//subtract to account for leading 0
            int placeValue=0;
            while (indexOfDecimalPoint>1) {
                indexOfDecimalPoint--;
                placeValue++;
            }
            rounded=[rounded stringByReplacingCharactersInRange:NSMakeRange(indexOfDecimalPoint+1, 0) withString:@"."];
            rounded=[rounded roundDecimalPlaces:decimals];
            rounded=[rounded stringByAppendingFormat:@"×10^%d", placeValue];
        }
    }
    if ([[rounded firstCharacter] isEqualToString:@"0"]) {
        rounded = [rounded stringByReplacingCharactersInRange:NSMakeRange(0, 1) withString:@""];
    }
     */
    if (imaginary) {
        [rounded appendString:@"i"];
    }
    if (negative) {
        [rounded insertString:@"-" atIndex:0];
    }
    return rounded;
}

+ (NSString *)stringRepresentationOfDouble:(double)value {//decimal numbers only
    NSMutableString *representation = [NSMutableString string];
    BOOL negative = value<0;
    double changingValue = value;
    if (negative) {
        changingValue*=-1;
    }
    
    int placeValue=0;//0 means 1s place
    while (pow(10, placeValue)<changingValue) {
        placeValue++;
    }
    while (pow(10, placeValue)>changingValue) {
        placeValue--;
    }
    if (placeValue<0) {
        [representation appendString:@"0."];
        int numberOfZeros = abs(placeValue)-1;
        for (int n=1; n<=numberOfZeros; n++) {
            [representation appendString:@"0"];
        }
    }
    while (placeValue>-40) {
        int firstDigit = floor(changingValue/pow(10, placeValue));
        if (firstDigit<0) {
            firstDigit=0;
        }
        double valueOfFistDigit = (double)firstDigit*pow(10, placeValue);
        changingValue-=valueOfFistDigit;
        NSString *digitString = [[NSNumber numberWithInt:firstDigit] description];
        [representation appendString:digitString];
        if (!placeValue) {
            [representation appendString:@"."];
        }
        placeValue--;
    }
    
    
    if (negative) {
        representation = [NSMutableString stringWithFormat:@"-%@", representation];
    }
    return [representation copy];
}

- (NSString *)letterAtIndex:(unsigned int)index {
    if (index>=self.length) {
        return nil;
    }
    return [self substringWithRange:NSMakeRange(index, 1)];
}

- (NSString *)insertString:(NSString *)string atIndex:(int)index {
    NSLog(@"Starting To Insert");
    NSString *before = [self substringToIndex:index];
    NSString *after = [self substringFromIndex:index];
    return [NSString stringWithFormat:@"%@%@%@", before, string, after];
}

+ (NSString *)letter:(int)letterindex {
    if ((letterindex>29)&&(letterindex<41)) {
        return [NSString stringWithFormat:@"%d", letterindex-30];
    } else if ((letterindex>49)) {
        switch (letterindex) {
            case 51:
                return @"A";
                break;
            case 52:
                return @"B";
                break;
            case 53:
                return @"C";
                break;
            case 54:
                return @"D";
                break;
            case 55:
                return @"E";
                break;
            case 56:
                return @"F";
                break;
            case 57:
                return @"G";
                break;
            case 58:
                return @"H";
                break;
            case 59:
                return @"I";
                break;
            case 60:
                return @"J";
                break;
            case 61:
                return @"K";
                break;
            case 62:
                return @"L";
                break;
            case 63:
                return @"M";
                break;
            case 64:
                return @"N";
                break;
            case 65:
                return @"O";
                break;
            case 66:
                return @"P";
                break;
            case 67:
                return @"Q";
                break;
            case 68:
                return @"R";
                break;
            case 69:
                return @"S";
                break;
            case 70:
                return @"T";
                break;
            case 71:
                return @"U";
                break;
            case 72:
                return @"V";
                break;
            case 73:
                return @"W";
                break;
            case 74:
                return @"X";
                break;
            case 75:
                return @"Y";
                break;
            case 76:
                return @"Z";
                break;
                
            default:
                return @"A";
                break;
        }
    }
    switch (letterindex) {
        case 1:
            return @"a";
            break;
        case 2:
            return @"b";
            break;
        case 3:
            return @"c";
            break;
        case 4:
            return @"d";
            break;
        case 5:
            return @"e";
            break;
        case 6:
            return @"f";
            break;
        case 7:
            return @"g";
            break;
        case 8:
            return @"h";
            break;
        case 9:
            return @"i";
            break;
        case 10:
            return @"j";
            break;
        case 11:
            return @"k";
            break;
        case 12:
            return @"l";
            break;
        case 13:
            return @"m";
            break;
        case 14:
            return @"n";
            break;
        case 15:
            return @"o";
            break;
        case 16:
            return @"p";
            break;
        case 17:
            return @"q";
            break;
        case 18:
            return @"r";
            break;
        case 19:
            return @"s";
            break;
        case 20:
            return @"t";
            break;
        case 21:
            return @"u";
            break;
        case 22:
            return @"v";
            break;
        case 23:
            return @"w";
            break;
        case 24:
            return @"x";
            break;
        case 25:
            return @"y";
            break;
        case 26:
            return @"z";
            break;
            
        default:
            return @"a";
            break;
    }
}

+ (NSString *)randomLetter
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
    int random = randomBetween(1,26);
    return [self letter:random];
}

+ (NSString *)randomString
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
    NSMutableString *random = [NSMutableString string];
    int letters = randomBetween(4,10);
    [random setString:@""];
    for (int n=0; n<=letters; n++) {
        [random appendString:[self randomLetter]];
    }
    NSString *randomString = [random copy];
    return randomString;
}

- (int)valueOfLetter
{
    for (int n=1; n<=26; n++) {
        if ([[self.class letter:n] equals:self]) {
            return n;
        }
    }
    for (int n=51; n<=76; n++) {
        if ([[self.class letter:n] equals:self]) {
            return n;
        }
    }
    return 0;
}

- (int)valueOfCharacter
{
    int valueOfLetter = [self valueOfLetter];
    if (!valueOfLetter) {
        if (([self intValue]||[self equals:@"0"])) {
            int number = [self intValue];
            return 30+number;
        }
    } 
    return valueOfLetter;
}

- (BOOL)endsInOneOfSuffixes:(NSArray *)suffixes {
    for (NSString *suffix in suffixes) {
        if ([self hasSuffix:suffix]) {
            return YES;
        }
    }
    return NO;
}

+ (NSString *)stringForDouble:(double)value {
    NSMutableString *string = [NSMutableString stringWithFormat:@"%g", value];
    if (![string containsString:@"e"]) return string;
    int elocation = (int)[string rangeOfString:@"e"].location;
    NSString *exponentString = [string substringFromIndex:elocation+ 1];
    int exponent = [[exponentString stringByReplacingOccurrencesOfString:@"+" withString:@""] intValue];
    [string setString:[string substringToIndex:[string rangeOfString:@"e"].location]];
    if (![string containsString:@"."]) [string appendString:@"."];
    int decimalPlace = (int)[string rangeOfString:@"."].location;
    int futureDecimalPlace = decimalPlace+exponent;
    if (futureDecimalPlace>0) {
        [string deleteCharactersInRange:[string rangeOfString:@"."]];
        while (string.length<futureDecimalPlace) {
            [string appendString:@"0"];
        }
    } else if (futureDecimalPlace==0) {
        return string;
    } else if (futureDecimalPlace<0) {
        double zeros = -1*futureDecimalPlace + 1;
        NSMutableString *zeroString = [NSMutableString string];
        for (int n=1; n<=zeros; n++) {
            [zeroString appendString:@"0"];
        }
        [zeroString appendString:string];
        [string setString:zeroString];
        [string deleteCharactersInRange:[string rangeOfString:@"."]];
        [string insertString:@"." atIndex:1];
    }
    return string;
}

- (unsigned int)occurancesOfString:(NSString *)substring {
    NSArray *array = [self componentsSeparatedByString:substring];
    int count = (int)array.count-1;
    return count;
}

- (BOOL)containsString:(NSString *)mayBeSubstring {
    return ([self rangeOfString:mayBeSubstring].length > 0);
}

- (NSString *)letterBefore:(NSString *)substring {
    NSRange rangeOfStuff = [self rangeOfString:substring];
    if (rangeOfStuff.length>0) {
        if (rangeOfStuff.location>0) {
            NSRange rangeOfLetter = NSMakeRange(rangeOfStuff.location-1, 1);
            return [self substringWithRange:rangeOfLetter];
        }
    }
    return @"";
}

+ (NSSet *)bad
{
    static NSSet *bad;
    if (!bad) {
        bad = [NSSet setWithObjects:@"BillGates", @"Gates", @"billgates", @"gates", @"microsoft", @"Microsoft", @"Windows", @"windows", @"cancer", @"Cancer", @"Pancreatic Cancer", @"pancreaticcancer", @"Android", @"android", @"Kindle", @"kindle", nil];
    }
    return bad;
}

+ (NSSet *)good
{
    static NSSet *good;
    if (!good) {
        good = [NSSet setWithObjects:@"Apple", @"Jobs", @"Steve", @"Myst", @"iPhone", @"Mac", @"iOS", @"iPad", @"iPod", @"Lion", @"Get Smart", @"Max", @"Smart", nil];
    }
    return good;
}

+ (NSSet *)swearBad
{
    static NSSet *swear;
    if (!swear) {
        swear = [NSSet setWithObjects:@"fuck", @"shit", @"bitch", @"sex", @"nigger", @"nuts", @"poo", @"bum", @"crap", @"hell", @"wtf", @"wth", @"shutup", @"btch", @"nerd", @"vagi", @"whore", @"jerk", @"idiot", @"id10t", @"fag", @"homo", @"honkey", @"hump", @"ass", @"arse", @"bastard", @"blow", @"butt", @"cock", @"dick", @"douche",  @"fat", @"shut", @"fudge", @"gay", @"damn", @"dammit", @"damit", @"hoe", @"cunt", @"dyke", @"les", @"balls", @"sack", @"penis", @"piss", @"slut", @"testicle", @"WTF", @"bugger", nil];
    }
    return swear;
}

+ (NSSet *)drugBad
{
    static NSSet *drug;
    if (!drug) {
        drug = [NSSet setWithObjects:@"meth", @"ecstacy", @"marijuana", @"cig", @"smoke", @"joint", @"heroin", @"opium", @"opiod", @"alcohol", @"booze", @"drink", @"binge", @"keg", @"rohypnol", @"ghb", @"GHB", @"inhalant", @"ketamine", @"dui", @"DUI", @"DWI", @"dwi", @"rave", nil];
    }
    return drug;
}

- (BOOL)isBad {
    return [[self.class bad] containsObject:self];
}

- (BOOL)containsDrug {
    NSString *lowerCase = [self lowercaseString];
    for (NSString *drug in [self.class drugBad]) {
        if ([lowerCase containsString:drug]) {
            return YES;
        }
    }
    return NO;
}

+ (NSArray *)numbersAndAlphabetValues
{
    static NSMutableArray *diction;
    if (!diction) {
        diction = [[NSMutableArray alloc] init];
        [diction addObject:@"0"];
        [diction addObject:@"1"];
        [diction addObject:@"2"];
        [diction addObject:@"3"];
        [diction addObject:@"4"];
        [diction addObject:@"5"];
        [diction addObject:@"6"];
        [diction addObject:@"7"];
        [diction addObject:@"8"];
        [diction addObject:@"9"];
        [diction addObject:@"a"];
        [diction addObject:@"b"];
        [diction addObject:@"c"];
        [diction addObject:@"d"];
        [diction addObject:@"e"];
        [diction addObject:@"f"];
        [diction addObject:@"g"];
        [diction addObject:@"h"];
        [diction addObject:@"i"];
        [diction addObject:@"j"];
        [diction addObject:@"k"];
        [diction addObject:@"l"];
        [diction addObject:@"m"];
        [diction addObject:@"n"];
        [diction addObject:@"o"];
        [diction addObject:@"p"];
        [diction addObject:@"q"];
        [diction addObject:@"r"];
        [diction addObject:@"s"];
        [diction addObject:@"t"];
        [diction addObject:@"u"];
        [diction addObject:@"v"];
        [diction addObject:@"w"];
        [diction addObject:@"x"];
        [diction addObject:@"y"];
        [diction addObject:@"z"];
    }
    
    return diction;
}

- (NSString *)lastCharacter {
    if (!self.length) {
        return self;
    }
    return [self substringWithRange:[self rangeOfLastCharacter]];
}

- (NSRange)rangeOfLastCharacter {
    return NSMakeRange(self.length-1, 1);
}

- (NSString *)deleteLastCharacter {
    if (!self.length) {
        return self;
    }
    return [self deleteRange:[self rangeOfLastCharacter]];
}

- (NSString *)firstCharacter {
    return [self substringToIndex:1];
}

- (NSString *)deleteFirst:(NSString *)substring {
    NSRange range = [self rangeOfString:substring];
    if (range.length) {
        return [self deleteRange:range];
    } else {
        return self;
    }
}

- (NSString *)deleteRange:(NSRange)range {
    return [self stringByReplacingCharactersInRange:range withString:@""];
}

- (NSString *)deleteSubstring:(NSString *)substring {
    NSString *deleted = self;
    if (substring) {
        deleted = [self stringByReplacingOccurrencesOfString:substring withString:[NSString string]];
    }
    return deleted;
}

- (BOOL)isGood {
    return [[self.class good] containsObject:self];
}

- (BOOL)containsSwear {
    NSString *lowerCase=[self lowercaseString];
    for (NSString *swear in [self.class swearBad]) {
        if ([lowerCase containsString:swear]) {
            return YES;
        }
    }
    return NO;
}

- (BOOL)equals:(NSString *)string {
    return [self isEqualToString:string];
}


@end
