//
//  ProgramBrain.m
//  Programs
//
//  Created by Lee Danilek on 8/6/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "ProgramBrain.h"
#import "MultiCalcAppDelegate.h"

@implementation ProgramBrain

#pragma mark - Methods to use in subclasses

#define IPAD_Y_INITIAL 15
#define IPAD_Y_INCREMENT 65
#define IPHONE_Y_INITIAL 5
#define IPHONE_Y_INCREMENT 34
#define IPAD_HEIGHT 45
#define IPHONE_HEIGHT 31

#define INPUT_TITLE_X 10
#define INPUT_OFFSET 5

#define IPHONE_CONVERT_PORTRAIT_INPUTTITLE_WIDTH 117
#define IPHONE_CONVERT_LANDSCAPE_INPUTTITLE_WIDTH 180
#define IPHONE_CONVERT_PORTRAIT_INPUT_WIDTH 130
#define IPHONE_CONVERT_LANDSCAPE_INPUT_WIDTH 200

#define IPAD_CONVERT_PORTRAIT_INPUTTITLE_WIDTH 350
#define IPAD_CONVERT_LANDSCAPE_INPUTTITLE_WIDTH 400
#define IPAD_CONVERT_PORTRAIT_INPUT_WIDTH 300
#define IPAD_CONVERT_LANDSCAPE_INPUT_WIDTH 450

#define IPHONE_PORTRAIT_INPUTTITLE_WIDTH 42
#define IPHONE_LANDSCAPE_INPUTTITLE_WIDTH 50
#define IPHONE_PORTRAIT_INPUT_WIDTH 100
#define IPHONE_LANDSCAPE_INPUT_WIDTH 150

#define IPHONE_PORTRAIT_OUTPUTTITLE_OFFSET 7
#define IPHONE_LANDSCAPE_OUTPUTTITLE_OFFSET 10

#define IPAD_PORTRAIT_OUTPUTTITLE_OFFSET 10
#define IPAD_LANDSCAPE_OUTPUTTITLE_OFFSET 12

#define IPAD_PORTRAIT_OUTPUTTITLE_WIDTH 50
#define IPAD_LANDSCAPE_OUTPUTTITLE_WIDTH 60

#define IPHONE_PORTRAIT_OUTPUTTITLE_WIDTH 40
#define IPHONE_LANDSCAPE_OUTPUTTITLE_WIDTH 40

#define IPAD_PORTRAIT_INPUTTITLE_WIDTH 100
#define IPAD_LANDSCAPE_INPUTTITLE_WIDTH 180
#define IPAD_PORTRAIT_INPUT_WIDTH 300
#define IPAD_LANDSCAPE_INPUT_WIDTH 300

#define IPHONE_PORTRAIT_OUTPUT_WIDTH 100
#define IPHONE_LANDSCAPE_OUTPUT_WIDTH 150

#define IPAD_PORTRAIT_OUTPUT_WIDTH 250
#define IPAD_LANDSCAPE_OUTPUT_WIDTH 300


//evenly spaced vertically
//fixed height
- (CGRect)outsideOfBoundsRect {
    return CGRectMake(40000, 40000, 10, 10);
}
- (CGRect)fullScreenRect {
    return [[UIScreen mainScreen] bounds];
}
- (CGRect)frameForType:(ProgramViewType)type 
                 index:(unsigned int)index 
                  iPad:(BOOL)iPad //bigger
   orientationPortrait:(BOOL)portrait //not stretched
               convert:(BOOL)convert{//centered
    CGRect final=[self outsideOfBoundsRect];
    
    if (iPad) {
        final.origin.y=IPAD_Y_INITIAL + IPAD_Y_INCREMENT*index;
        final.size.height = IPAD_HEIGHT;
    } else {//iPhone
        final.origin.y=IPHONE_Y_INITIAL + IPHONE_Y_INCREMENT*index;
        final.size.height=IPHONE_HEIGHT;
    }
    
    int screenWidth = [self fullScreenRect].size.width;
    if (!portrait) screenWidth = [self fullScreenRect].size.height;
    
    switch (type) {
        case inputTitle:
            final.origin.x = INPUT_TITLE_X;
            if (convert) {
                if (iPad) {
                    if (portrait) {
                        final.size.width = IPAD_CONVERT_PORTRAIT_INPUTTITLE_WIDTH;
                    } else {
                        final.size.width = IPAD_CONVERT_LANDSCAPE_INPUTTITLE_WIDTH;
                    }
                } else {
                    if (portrait) {
                        final.size.width = IPHONE_CONVERT_PORTRAIT_INPUTTITLE_WIDTH;
                    } else {
                        final.size.width = IPHONE_CONVERT_LANDSCAPE_INPUTTITLE_WIDTH;
                    }
                }
            } else {
                if (iPad) {
                    if (portrait) {
                        final.size.width = IPAD_PORTRAIT_INPUTTITLE_WIDTH;
                    } else {
                        final.size.width = IPAD_LANDSCAPE_INPUTTITLE_WIDTH;
                    }
                } else {
                    if (portrait) {
                        final.size.width = IPHONE_PORTRAIT_INPUTTITLE_WIDTH;
                    } else {
                        final.size.width = IPHONE_LANDSCAPE_INPUTTITLE_WIDTH;
                    }
                }
            }
            break;
            
        case input:
            if (convert) {
                if (iPad) {
                    if (portrait) {
                        final.origin.x = IPAD_CONVERT_PORTRAIT_INPUTTITLE_WIDTH + INPUT_TITLE_X + INPUT_OFFSET;
                        final.size.width = IPAD_CONVERT_PORTRAIT_INPUT_WIDTH;
                    } else {
                        final.origin.x = IPAD_CONVERT_LANDSCAPE_INPUTTITLE_WIDTH + INPUT_TITLE_X + INPUT_OFFSET;
                        final.size.width = IPAD_CONVERT_LANDSCAPE_INPUT_WIDTH;
                    }
                } else {
                    if (portrait) {
                        final.origin.x = IPHONE_CONVERT_PORTRAIT_INPUTTITLE_WIDTH + INPUT_TITLE_X + INPUT_OFFSET;
                        final.size.width = IPHONE_CONVERT_PORTRAIT_INPUT_WIDTH;
                    } else {
                        final.origin.x = IPHONE_CONVERT_LANDSCAPE_INPUTTITLE_WIDTH + INPUT_TITLE_X + INPUT_OFFSET;
                        final.size.width = IPHONE_CONVERT_LANDSCAPE_INPUT_WIDTH;
                    }
                }
            } else {
                if (iPad) {
                    if (portrait) {
                        final.origin.x = IPAD_PORTRAIT_INPUTTITLE_WIDTH + INPUT_TITLE_X + INPUT_OFFSET;
                        final.size.width = IPAD_PORTRAIT_INPUT_WIDTH;
                    } else {
                        final.origin.x = IPAD_LANDSCAPE_INPUTTITLE_WIDTH + INPUT_TITLE_X + INPUT_OFFSET;
                        final.size.width = IPAD_LANDSCAPE_INPUT_WIDTH;
                    }
                } else {
                    if (portrait) {
                        final.origin.x = IPHONE_PORTRAIT_INPUTTITLE_WIDTH + INPUT_TITLE_X + INPUT_OFFSET;
                        final.size.width = IPHONE_PORTRAIT_INPUT_WIDTH;
                    } else {
                        final.origin.x = IPHONE_LANDSCAPE_INPUTTITLE_WIDTH + INPUT_TITLE_X + INPUT_OFFSET;
                        final.size.width = IPHONE_LANDSCAPE_INPUT_WIDTH;
                    }
                }
            }
            break;
            
        case outputTitle:
            if (convert) {//won't appear
                return [self outsideOfBoundsRect];
            } else {
                if (iPad) {
                    if (portrait) {
                        final.origin.x= screenWidth-IPAD_PORTRAIT_OUTPUT_WIDTH - IPAD_PORTRAIT_OUTPUTTITLE_OFFSET - IPAD_PORTRAIT_OUTPUTTITLE_WIDTH;
                        final.size.width=IPAD_PORTRAIT_OUTPUTTITLE_WIDTH;
                    } else {
                        final.origin.x = screenWidth-IPAD_LANDSCAPE_OUTPUT_WIDTH - IPAD_LANDSCAPE_OUTPUTTITLE_OFFSET - IPAD_LANDSCAPE_OUTPUTTITLE_WIDTH;
                        final.size.width=IPAD_LANDSCAPE_OUTPUTTITLE_WIDTH;
                    }
                } else {
                    if (portrait) {
                        final.origin.x= screenWidth-IPHONE_PORTRAIT_OUTPUT_WIDTH - IPHONE_PORTRAIT_OUTPUTTITLE_OFFSET - IPHONE_PORTRAIT_OUTPUTTITLE_WIDTH;
                        final.size.width=IPHONE_PORTRAIT_OUTPUTTITLE_WIDTH;
                    } else {
                        final.origin.x = screenWidth-IPHONE_LANDSCAPE_OUTPUT_WIDTH -IPHONE_LANDSCAPE_OUTPUTTITLE_OFFSET - IPHONE_LANDSCAPE_OUTPUTTITLE_WIDTH;
                        final.size.width=IPHONE_LANDSCAPE_OUTPUTTITLE_WIDTH;
                    }
                }
            }
            break;
            
        case output:
            if (convert) {
                return [self outsideOfBoundsRect];
            } else {
                if (iPad) {
                    if (portrait) {
                        final.origin.x= screenWidth-IPAD_PORTRAIT_OUTPUT_WIDTH;
                        final.size.width=IPAD_PORTRAIT_OUTPUT_WIDTH;
                    } else {
                        final.origin.x = screenWidth-IPAD_LANDSCAPE_OUTPUT_WIDTH;
                        final.size.width=IPAD_LANDSCAPE_OUTPUT_WIDTH;
                    }
                } else {
                    if (portrait) {
                        final.origin.x= screenWidth-IPHONE_PORTRAIT_OUTPUT_WIDTH;
                        final.size.width=IPHONE_PORTRAIT_OUTPUT_WIDTH;
                    } else {
                        final.origin.x = screenWidth-IPHONE_LANDSCAPE_OUTPUT_WIDTH;
                        final.size.width=IPHONE_LANDSCAPE_OUTPUT_WIDTH;
                    }
                }
            }
            break;
            
        default:
            return [self outsideOfBoundsRect];
            break;
    }
    NSLog(@"Item at %@", NSStringFromCGRect(final));
    return final;
}

@synthesize delegate=_delegate;

#pragma mark - Computation methods

+ (NSString *)letter:(int)letterindex
{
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
    int random = [ProgramBrain randomBetweenMin:1 andMax:26];
    return [ProgramBrain letter:random];
}

+ (NSString *)randomString
{
    NSMutableString *random = [NSMutableString string];
    int letters = [ProgramBrain randomBetweenMin:4 andMax:10];
    [random setString:@""];
    for (int n=0; n<=letters; n++) {
        [random appendString:[ProgramBrain randomLetter]];
    }
    NSString *randomString = [random copy];
    return randomString;
}

+ (int)valueOfLetter:(NSString *)letter
{
    for (int n=1; n<=26; n++) {
        if ([[ProgramBrain letter:n] isEqualToString:letter]) {
            return n;
        }
    }
    for (int n=51; n<=76; n++) {
        if ([[ProgramBrain letter:n] isEqualToString:letter]) {
            return n;
        }
    }
    return 0;
}

+ (int)valueOfCharacter:(NSString *)character
{
    int valueOfLetter = [ProgramBrain valueOfLetter:character];
    if (!valueOfLetter) {
        if (([character intValue]||[character isEqualToString:@"0"])) {
            int number = [character intValue];
            return 30+number;
        }
    } 
    return valueOfLetter;
}

+ (NSString *)baseCode:(NSString *)clearText withVariation:(int)variation
{
    //NSString *adaptedclear = clearText;
    NSString *hazyText = [clearText stringByReplacingOccurrencesOfString:@" " withString:@"*"];
    double probabilityPerDigit = 26/variation;
    NSMutableArray *digitProbabilities = [[NSMutableArray alloc] init];
    for (int n=0; n<variation; n++) {
        [digitProbabilities addObject:[NSNumber numberWithDouble:(n*probabilityPerDigit)]];
    }
    [digitProbabilities addObject:[NSNumber numberWithDouble:26]];
    
    for (int n=0; n<clearText.length; n++) {
        NSString *letter = [clearText substringWithRange:NSMakeRange(n, 1)];
        int decimalValue = [ProgramBrain valueOfCharacter:letter];
        if (decimalValue) {
            NSString *letterValue = [NSString stringWithFormat:@"%d", decimalValue];
            NSString *baseLetter = [NSString stringWithFormat:@"%@ ", [ProgramBrain value:letterValue convertBase:10 toBase:variation]];
            
            NSString *adaptedBaseReplacement = baseLetter;
            for (int n=0; n<baseLetter.length-1; n++) {
                NSString *digitString = [baseLetter substringWithRange:NSMakeRange(n, 1)];
                int digit = [digitString intValue];
                double maxProbability = [[digitProbabilities objectAtIndex:digit+1] doubleValue];
                double minProbability = [[digitProbabilities objectAtIndex:digit] doubleValue];
                int random = [ProgramBrain randomBetweenMin:minProbability+1 andMax:maxProbability];
                NSString *randomLetter = [ProgramBrain letter:random];
                adaptedBaseReplacement = [NSString stringWithFormat:@"%@%@%@", [adaptedBaseReplacement substringToIndex:n], randomLetter, [adaptedBaseReplacement substringFromIndex:n+1]];
            }
            NSLog(@"Base Coded Letter %@ to %@", letter, adaptedBaseReplacement);
            int distanceFromEnd = clearText.length-n;
            int indexForLetterNow = hazyText.length-distanceFromEnd;
            NSString *afterLetter = [hazyText substringFromIndex:indexForLetterNow+1];
            NSString *beforeLetter = [hazyText substringToIndex:indexForLetterNow];
            hazyText = [NSString stringWithFormat:@"%@%@%@", beforeLetter, adaptedBaseReplacement, afterLetter];
        }
    }
    NSLog(@"Coded %@ into %@", clearText, hazyText);
    return hazyText;
}

+ (NSString *)baseDecode:(NSString *)code withVariation:(int)variation {
    NSString *clearText = code;
    clearText = [clearText stringByReplacingOccurrencesOfString:@"*" withString:@"* "];
    double probabilityPerDigit = 26/variation;
    NSMutableArray *digitProbabilities = [[NSMutableArray alloc] init];
    for (int n=0; n<variation; n++) {
        [digitProbabilities addObject:[NSNumber numberWithDouble:(n*probabilityPerDigit)]];
    }
    [digitProbabilities addObject:[NSNumber numberWithDouble:26]];
    for (int n=0; n<code.length; n++) {
        NSString *letter = [code substringWithRange:NSMakeRange(n, 1)];
        int indexCodedLetter = [ProgramBrain valueOfLetter:letter];
        if (indexCodedLetter) {
            int digitBase = 0;
            for (int i = 0; i<digitProbabilities.count-1; i++) {
                double maxProbability = [[digitProbabilities objectAtIndex:i+1] doubleValue];
                double minProbability = [[digitProbabilities objectAtIndex:i] doubleValue];
                if ((indexCodedLetter>minProbability)&&(indexCodedLetter<=maxProbability)) {
                    digitBase=i;
                }
            }
            clearText = [clearText stringByReplacingOccurrencesOfString:letter withString:[NSString stringWithFormat:@"%d", digitBase]];
        }
    }
    NSArray *letters = [clearText componentsSeparatedByString:@" "];
    //NSString *baseLetters = clearText;
    clearText = [@" " stringByAppendingString:clearText];
    for (int n=0; n<letters.count; n++) {
        NSString *letter = [letters objectAtIndex:n];
        NSString *decodedLetter = letter;
        if (![ProgramBrain string:letter containsString:@"*"]) {
            if ([ProgramBrain string:clearText containsString:letter]) {
                int index = [[ProgramBrain value:letter convertBase:variation toBase:10] intValue];
                decodedLetter = [ProgramBrain letter:index];
                
                int indexOfLetter = [clearText rangeOfString:letter].location;
                NSString *before = [clearText substringToIndex:indexOfLetter];
                NSString *after = [clearText substringFromIndex:indexOfLetter+letter.length];
                int spacesBefore = [ProgramBrain occurancesOfString:@" " inString:before];
                while ((spacesBefore<n)) {
                    indexOfLetter = [after rangeOfString:letter].location+indexOfLetter+1;
                    before = [clearText substringToIndex:indexOfLetter];
                    after = [clearText substringFromIndex:indexOfLetter+letter.length];
                    spacesBefore = [ProgramBrain occurancesOfString:@" " inString:before];
                }
                
                //int endOfLetter = indexOfLetter+letter.length;
                
                //NSString *upToThatPoint = [clearText substringToIndex:indexOfLetter];
                //NSString *afterLetter = [clearText substring
                clearText = [NSString stringWithFormat:@"%@%@%@", before, decodedLetter, after];
                //clearText = [clearText stringByReplacingOccurrencesOfString:[NSString stringWithFormat:@" %@ ", letter] withString:[NSString stringWithFormat:@"%@ ", decodedLetter]];
                NSLog(@"Base %@ = Letter %@", letter, decodedLetter);
            }
        }
    }
    clearText = [clearText stringByReplacingOccurrencesOfString:@" " withString:@""];
    clearText = [clearText stringByReplacingOccurrencesOfString:@"*" withString:@" "];
    NSLog(@"Decoded %@ to %@", code, clearText);
    return clearText;
}

#warning INCOMPLETE_CODES


+ (NSString *)codeClearText:(NSString *)clearText withCodeType:(CodeType)type variation:(int)variation
{
    if (type==BaseSwitch) {
        return [ProgramBrain baseCode:(NSString *)clearText withVariation:(int)variation];
    } else {
        return @"";
    }
}

+ (NSString *)decodeCode:(NSString *)code withCodeType:(CodeType)type variation:(int)variation
{
    if (type==BaseSwitch) {
        return [ProgramBrain baseDecode:(NSString *)code withVariation:(int)variation];
    } else {
        return @"";
    }
}

+ (Cartesian)cartesianCoordinateFromPolarCoordinate:(Polar)polar
{
    Cartesian cartesianCoordinate;
    cartesianCoordinate.x = 0;
    cartesianCoordinate.y = 0;
    //double pretheta = [ProgramBrain analyzeCoordinateX:coordinate];
    //double theta = [ProgramBrain analyzeAngle:[NSString stringWithFormat:@"%g", pretheta] outputDefault:NO];
    //double radius = [ProgramBrain analyzeCoordinateY:coordinate];
    double sineTheta = sin(polar.theta);
    double cosineTheta = cos(polar.theta);
    //sine(theta)= y/r cosine(theta)=x/r
    cartesianCoordinate.y=sineTheta*polar.r;
    cartesianCoordinate.x=cosineTheta*polar.r;
    
    return cartesianCoordinate;
}

+ (BOOL)containLetters:(NSString *)input
{
    NSArray *allLetters = [NSArray arrayWithObjects:@"a", @"b", @"c", @"d", @"e", @"f", @"g", @"h", @"i", @"j", @"k", @"l", @"m", @"n", @"o", @"p", @"q", @"r", @"s", @"t", @"u", @"v", @"w", @"x", @"y", @"z", nil];
    BOOL does = NO;
    NSString *inputLowerCase = [input lowercaseString];
    for (NSString *letter in allLetters) {
        if ([ProgramBrain string:inputLowerCase containsString:letter]) {
            does=YES;
        }
    }
    return does;
}

+ (NSArray *)numbersAndAlphabetValues
{
    NSMutableArray *diction = [[NSMutableArray alloc] init];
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
    return diction;
}

+ (NSString *)value:(NSString *)value convertBase:(int)base toBase:(int)newBase
{
    if (newBase==1) return @"";
    double inDecimal = 0;
    //!convert to Decimal
    double startingPlaceValue = 1;
    if ([ProgramBrain string:value containsString:@"."]) {
        int decimalPlaces = [value substringFromIndex:[value rangeOfString:@"."].location+1].length;
        startingPlaceValue = 1/pow(base, decimalPlaces);
        value = [value stringByReplacingOccurrencesOfString:@"." withString:@""];
    }
    double placeValue = startingPlaceValue;
    NSArray *values = [ProgramBrain numbersAndAlphabetValues];
    for (int n=value.length-1; n>=0; n--) {
        NSString *letter = [value substringWithRange:NSMakeRange(n, 1)];
        if ([letter isEqual:@"-"]) {
            inDecimal*=-1;
        } else {
        int valueOfLetter = [values indexOfObject:letter];
        inDecimal += valueOfLetter*placeValue;
        placeValue *= base;
        }
    }
    inDecimal=inDecimal;
    NSMutableString *stringAnswer = [[NSMutableString alloc] initWithString:@""];
    double thePlaceValue = pow(newBase, 10);
    BOOL firstPlaceValueFound = NO;
    while (thePlaceValue>=1) {
        int fullTimesItGoesIntoDecimal = floor(inDecimal/thePlaceValue);
        if (fullTimesItGoesIntoDecimal) firstPlaceValueFound=YES;
        int times = floor(inDecimal/thePlaceValue);
        int toSubtract = times*thePlaceValue;
        inDecimal = inDecimal-toSubtract;
        
        if (firstPlaceValueFound) [stringAnswer appendString:[values objectAtIndex:fullTimesItGoesIntoDecimal]];
        //}
        thePlaceValue /= newBase;
    }
    
    //!convert to New Base From Decimal
    NSString *answer = [stringAnswer copy];
    return answer;
}

+ (BOOL)justDouble:(NSString *)string
{
    double beginningOrEntireDouble = [string doubleValue];//2 for @"2" input or @"2-1" input
    NSString *beginningOrEntireString = [NSString stringWithFormat:@"%g", beginningOrEntireDouble];
    return [string isEqualToString:beginningOrEntireString];//if contains other than double
}

+ (NSArray *)operations
{
    return [NSArray arrayWithObjects:@"+", @"-", @"*", @"/", @"^", nil];
}


+ (BOOL)isInt:(double)mightBeInt
{
    return (floor(mightBeInt)==mightBeInt);
}

+ (BOOL)isOdd:(double)integer
{
    double divided = integer/2;
    return ![ProgramBrain isInt:divided];
}

+ (double)analyzeFunction:(NSString *)function withVariable:(NSString *)variable ofValue:(double)value radians:(BOOL)radians
{
    NSString *valueString = [NSString stringWithFormat:@"(%g)", value];
    if (!variable) {
        variable=@"x";
    }
    function = [function stringByReplacingOccurrencesOfString:variable withString:valueString];
    return [ProgramBrain analyzeFunction:function radians:radians];
}

+ (BOOL)isPoint:(CGPoint)unknownPoint withinRadius:(double)radius ofPoint:(CGPoint)center//useful for games?
{
    double rise = abs(unknownPoint.y-center.y);
    double run = abs(unknownPoint.x-center.x);
    double distance = sqrt(rise*rise+run*run);
    if (distance<=radius) {
        return YES;
    } else {
        return NO;
    }
}

+ (BOOL)isNil:(id)toDetermine
{
    BOOL isNil=NO;
    if ([toDetermine isEqual:nil]) {
        isNil=YES;
    }
    if ([toDetermine isEqual:@""]) {
        isNil=YES;
    }
    if ([toDetermine isEqual:[NSNumber numberWithInt:0]]) {
        isNil=YES;
    }
    return isNil;
}

+ (NSString *)enumerateThroughAlphabetWithBlock:(BOOL (^)(NSString *letter))block
{
    NSString * toReturn = nil;
    NSArray *alphabet = [NSArray arrayWithObjects:@"a", @"b", @"c", @"d", @"e", @"f", @"g", @"h", @"i", @"j", @"k", @"l", @"m", @"n", @"o", @"p", @"q", @"r", @"s", @"t", @"u", @"v", @"w", @"x", @"y", @"z", nil];
    for (NSString *letter in alphabet) {
        if (block(letter)){
            toReturn = letter;
        }
    }
    return toReturn;
}

+ (double)round:(double)toRound toDecimals:(int)decimalPlaces//!Does work with Scientific Notation! Not with imaginary!
{
    NSString *string = [NSString stringWithFormat:@"%g", toRound];
    if ([ProgramBrain string:string containsString:@"e"]) {//scientific notation
        return toRound;
    }
    if ([ProgramBrain string:string containsString:@"."]) {
        int index = [string rangeOfString:@"."].location+1;
        int indexOfEnd = index+decimalPlaces;
        if (indexOfEnd>string.length) indexOfEnd=string.length;
        string = [string substringToIndex:indexOfEnd];
    }
    return [string doubleValue];
    
    /*
    NSNumberFormatter *numRounder = [[NSNumberFormatter alloc] init];
    numRounder.maximumFractionDigits=decimalPlaces;
    numRounder.roundingMode=NSNumberFormatterRoundHalfUp;
    NSString *string = [numRounder stringFromNumber:[NSNumber numberWithDouble:toRound]];
    [numRounder release];
    return [string doubleValue];
    */
    /*
    NSString *string = [NSString stringWithFormat:@"%g", toRound];
    int index = [string rangeOfString:@"."].location+1;
    int indexOfEnd = index+decimalPlaces;
    if (indexOfEnd>string.length) indexOfEnd=string.length;
    if (![ProgramBrain string:string containsString:@"e"]) {
        string = [string substringToIndex:indexOfEnd];
    }
    return [string doubleValue];
     */
}

+ (NSString *)analyzeOutput:(double)output
{
    NSString *toReturn = nil;
    if (!output&&(output!=0)) {//complex
        toReturn=@"Not Possible";
    } else if (output==NIL_VALUE) {
        toReturn=@"0";
    } else {
        toReturn=[NSString stringWithFormat:@"%g", output];
    }
    return toReturn;
}

+ (NumberValue)inverseCosine:(NumberValue)ratio {
    NumberValue angle = value(acos(ratio.value));
    angle.unit=Radian;
    return angle;
}

+ (NumberValue)angleBetweenVector1:(Vector)vector1 andVector:(Vector)vector2 {
    NumberValue numerator = DotProduct(vector1, vector2);
    NumberValue magnitude1= [self magnitudeOfVector:vector1];
    NumberValue magnitude2= [self magnitudeOfVector:vector2];
    NumberValue denominator= Multiply(magnitude1, magnitude2);
    NumberValue cosinetheta=Divide(numerator, denominator);
    return [self inverseCosine:cosinetheta];
}

+ (int)occurancesOfString:(NSString *)subString inString:(NSString *)superString
{
    NSArray *array = [superString componentsSeparatedByString:subString];
    int count = array.count-1;
    return count;
}

+ (Vector)sumOfVector1:(Vector)vector1 andVector2:(Vector)vector2 {
    return VectorWithComponents(Add(vector1.deltaX, vector2.deltaX), Add(vector1.deltaY, vector2.deltaY), Add(vector1.deltaZ, vector2.deltaZ));
}

#define PLUS @";;;;;"
#define MINUS @":::::"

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
            NSString *imagDisplay=[self replacementFor:imag];
            NSString *plusOrMinus=PLUS;
            if (imag==1) {
                imagDisplay=@"1";
            } else if (imag<0) {
                plusOrMinus=MINUS;
                imagDisplay=[imagDisplay stringByReplacingOccurrencesOfString:@"-" withString:@""];
            }
            if (!((minimum<real)&&(real<maximum))) {
                return [NSString stringWithFormat:@"%@%@%@i", [self replacementFor:real], plusOrMinus, imagDisplay];
            } else {
                return [NSString stringWithFormat:@"%@i", imagDisplay];
            }
        }
        else {
            if (real==-1*0) {//get rid of -0?
                real=0;
            }
            return [self replacementFor:real];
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

+ (NSString *)displayForValue:(NumberValue)number delegate:(id <ProgramBrainDelegateProtocol>)delegate {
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

+ (NSString *)displayOfVector:(Vector)vector delegate:(id <ProgramBrainDelegateProtocol>)delegate {
    if (GoodVector(vector)) {
        return [NSString stringWithFormat:@"<%@, %@, %@>", [self displayForValue:vector.deltaX delegate:delegate], [self displayForValue:vector.deltaY delegate:delegate], [self displayForValue:vector.deltaZ delegate:delegate]];
    }
    else {
        return @"";
    }
}

+ (NumberValue)magnitudeOfVector:(Vector)vector {
    NumberValue(^square)(NumberValue) = ^(NumberValue tosquare) {
        return Multiply(tosquare,tosquare);
    };
    NumberValue(^squareroot)(NumberValue) = ^(NumberValue squared) {
        NumberValue number;
        number.error=squared.error;
        if (squared.imaginaryPart) {
            number.error=Overflow;
        }
        number.unit=squared.unit;
        if (squared.value<0) {
            number.value=0;
            number.imaginaryPart=squared.value;
        } else {
            number.value=sqrt(squared.value);
        }
        return number;
    };
    NumberValue(^distance)(NumberValue, NumberValue, NumberValue) = ^(NumberValue one, NumberValue two, NumberValue three) {
        NumberValue thevalue= squareroot(Add(Add(square(one),square(two)),square(three)));
        return thevalue;
    };
    return distance(vector.deltaX, vector.deltaY, vector.deltaZ);
}

+ (NumberValue)directionOfVector:(Vector)vector {
    double inversetan=atan(vector.deltaY.value/vector.deltaX.value);
    NumberValue direction= value(inversetan);
    if (vector.deltaY.imaginaryPart||vector.deltaX.imaginaryPart) {
        direction.error=ComplexError;
    }
    direction.unit=Radian;
    return direction;
}

+ (ThreeD)analyzeCoordinate:(NSString *)coordinate delegate:(id <ProgramBrainDelegateProtocol>)delegate {
    ThreeD(^emptyCoordinate)() = ^ {
        NumberValue x=value(NIL_VALUE);
        x.error=BlankInput;
        NumberValue y=value(NIL_VALUE);
        y.error=BlankInput;
        NumberValue z=value(NIL_VALUE);
        z.error=BlankInput;
        return ThreeDCoordinate(x, y, z);
    };
    if (!coordinate.length) {
        return emptyCoordinate();
    }
    return ThreeDCoordinate([self analyzeCoordinateX:coordinate delegate:delegate], [self analyzeCoordinateY:coordinate delegate:delegate], [self analyzeCoordinateZ:coordinate delegate:delegate]);
}

+ (Vector)analyzeVector:(NSString *)vector delegate:(id <ProgramBrainDelegateProtocol>)delegate {
    Vector(^emptyVector)() = ^ {
        NumberValue x=value(NIL_VALUE);
        x.error=BlankInput;
        NumberValue y=value(NIL_VALUE);
        y.error=BlankInput;
        NumberValue z=value(NIL_VALUE);
        z.error=BlankInput;
        return VectorWithComponents(x, y, z);
    };
    if (!vector.length) {
        return emptyVector();
    }
    vector=[vector stringByReplacingOccurrencesOfString:@"<" withString:@""];
    vector=[vector stringByReplacingOccurrencesOfString:@">" withString:@""];
    return VectorWithComponents([ProgramBrain analyzeCoordinateX:vector delegate:delegate], [ProgramBrain analyzeCoordinateY:vector delegate:delegate], [ProgramBrain analyzeCoordinateZ:vector delegate:delegate]);
}

+ (NumberValue)analyzeCoordinateX:(NSString *)coordinate delegate:(id <ProgramBrainDelegateProtocol>)delegate
{
    NSString *toAnalyze = @"";
    if (![coordinate isEqualToString:@""]) {
        //coordinate = [coordinate stringByReplacingOccurrencesOfString:@"(" withString:@""];
        //coordinate= [coordinate stringByReplacingOccurrencesOfString:@")" withString:@""];
        if ([[coordinate substringToIndex:1] isEqualToString:@"("]) {
            coordinate = [coordinate stringByReplacingCharactersInRange:NSMakeRange(0, 1) withString:@""];
        }
        if ([[coordinate substringFromIndex:coordinate.length] isEqualToString:@")"]) {
            coordinate = [coordinate stringByReplacingCharactersInRange:NSMakeRange(coordinate.length, 1) withString:@""];
        }
        int partsInCoordinate = [self occurancesOfString:@"," inString:coordinate]+1;
        if (partsInCoordinate>=1) {
            NSArray *coordinateParts = [coordinate componentsSeparatedByString:@","];
            toAnalyze = [coordinateParts objectAtIndex:0];
        }
        
    }
    return [ProgramBrain maybeAnalyzeInput:toAnalyze delegate:delegate];
}

+ (NumberValue)analyzeCoordinateY:(NSString *)coordinate delegate:(id <ProgramBrainDelegateProtocol>)delegate
{
    NSString *toAnalyze = @"";
    if (![coordinate isEqualToString:@""]) {
        if ([[coordinate substringToIndex:1] isEqualToString:@"("]) {
            coordinate = [coordinate stringByReplacingCharactersInRange:NSMakeRange(0, 1) withString:@""];
        }
        if ([[coordinate substringFromIndex:coordinate.length] isEqualToString:@")"]) {
            coordinate = [coordinate stringByReplacingCharactersInRange:NSMakeRange(coordinate.length, 1) withString:@""];
        }
        int partsInCoordinate = [self occurancesOfString:@"," inString:coordinate]+1;
        if (partsInCoordinate>=2) {
            NSArray *coordinateParts = [coordinate componentsSeparatedByString:@","];
            toAnalyze = [coordinateParts objectAtIndex:1];
        }
    }
    
    return [ProgramBrain maybeAnalyzeInput:toAnalyze delegate:delegate];
}

+ (NumberValue)analyzeCoordinateZ:(NSString *)coordinate delegate:(id <ProgramBrainDelegateProtocol>)delegate
{
    NSString *toAnalyze = @"";
    if (![coordinate isEqualToString:@""]) {
        if ([[coordinate substringToIndex:1] isEqualToString:@"("]) {
            coordinate = [coordinate stringByReplacingCharactersInRange:NSMakeRange(0, 1) withString:@""];
        }
        if ([[coordinate substringFromIndex:coordinate.length] isEqualToString:@")"]) {
            coordinate = [coordinate stringByReplacingCharactersInRange:NSMakeRange(coordinate.length, 1) withString:@""];
        }
        int partsInCoordinate = [self occurancesOfString:@"," inString:coordinate]+1;
        if (partsInCoordinate>=3) {
            NSArray *coordinateParts = [coordinate componentsSeparatedByString:@","];
            toAnalyze = [coordinateParts objectAtIndex:2];
        }
    }
    
    return [ProgramBrain maybeAnalyzeInput:toAnalyze delegate:delegate];
}



+ (NumberValue)analyzeConvert:(NSString *)convertString delegate:(id <ProgramBrainDelegateProtocol>)delegate
{
    NumberValue toReturn;
    if ([convertString isEqualToString:@""]) {
        toReturn=error(BlankInput);
    } else {
        toReturn=[ProgramBrain maybeAnalyzeInput:convertString delegate:delegate];
    }
    return toReturn;
}

+ (NSMutableArray *)commonFactorsOf:(int)one andOf:(int)two
{
    NSMutableArray *factorsOf1 = [ProgramBrain factor:one];
    NSMutableArray *factorsOf2 = [ProgramBrain factor:two];
    NSMutableArray *factorsOfBoth = [[NSMutableArray alloc] init];
    unsigned int n=0;
    while (n<factorsOf1.count) {
        unsigned int m=0;
        while (m<factorsOf2.count) {
            if ([[factorsOf1 objectAtIndex:n] isEqual:[factorsOf2 objectAtIndex:m]]) {
                [factorsOfBoth addObject:[factorsOf1 objectAtIndex:n]];
            }
            m++;
        }
        n++;
    }
    return factorsOfBoth;
}

+ (int)randomBetweenMin:(int)min andMax:(int)max
{
    int range = max-min+1;
    int randomNumber = 0;
    if (range>0) {
        randomNumber = rand()%range+min;
    } else {
        randomNumber = min;
    }
    return randomNumber;
}

+ (NSMutableArray *)factor:(int)multiple//NSMutableArray of NSNumbers
{
    NSMutableArray *factors = [[NSMutableArray alloc] init];

    double n=1;
    double theMultiple = multiple;
    BOOL negative = NO;
    if (theMultiple<0) negative = YES;
    
    if (negative) n*=-1;
    int s = n;
    n=multiple;
    while (abs(n)>=1) {
        
        int theInt = theMultiple/n;
        double theDouble = theMultiple/n;
        if (theInt==theDouble) {
            [factors addObject:[NSNumber numberWithInt:n]];
        }
        n -= s;
    }
    return factors;
}

+ (NumberValue)analyzeAngle:(NSString *)angleString outputDefault:(BOOL)outputShouldBeDefault delegate:(id <ProgramBrainDelegateProtocol>)delegate//if not default, output radian
{
    if (!angleString.length) {
        return error(BlankInput);
    }
    NumberValue angleInDegrees = value(0);
    NumberValue angleInRadians = value(0);
    BOOL inDegrees = ![delegate valueForSettingTitle:@"Radians"];
    if ([angleString hasSuffix:@"degrees"]) inDegrees=YES;
    if ([angleString hasSuffix:@"°"]) inDegrees=YES;
    if (inDegrees) {
        angleInDegrees = [ProgramBrain maybeAnalyzeInput:angleString delegate:delegate];
        angleInRadians=Multiply(angleInDegrees, value(M_PI / 180));
    } else {
        angleInRadians = [ProgramBrain maybeAnalyzeInput:angleString delegate:delegate];
    }
    BOOL outputDegree = (outputShouldBeDefault&&inDegrees);
    if (outputDegree) return angleInDegrees;
    else return angleInRadians;
}

+ (double)analyzeFunctionAngle:(double)angle radians:(BOOL)radians
{
    if (!radians) angle = angle*M_PI/180;
    return angle;
}

+ (NSString *)letterBefore:(NSString *)sub inString:(NSString *)superString
{
    NSRange rangeOfStuff = [superString rangeOfString:sub];
    if (rangeOfStuff.length>0) {
        if (rangeOfStuff.location>0) {
            NSRange rangeOfLetter = NSMakeRange(rangeOfStuff.location-1, 1);
            return [superString substringWithRange:rangeOfLetter];
        }
    }
    return nil;
}

+ (void)sendMessage:(NSString *)message withObject:(id)object andUserInfo:(NSDictionary *)info
{
    dispatch_async(dispatch_get_main_queue(), ^{
        [[NSNotificationCenter defaultCenter] postNotificationName:message object:object userInfo:info];
    });
}

+ (BOOL)stringIsntOperation:(NSString *)string
{
    if ([string isEqualToString:@"^"]) return NO;
    if ([string isEqualToString:@"*"]) return NO;
    if ([string isEqualToString:@"/"]) return NO;
    if ([string isEqualToString:@"+"]) return NO;
    if ([string isEqualToString:@"-"]) return NO;
    if (!string)return NO;
    return YES;
}

+ (NSArray *)bad
{
    return [NSArray arrayWithObjects:@"BillGates", @"Gates", @"billgates", @"gates", @"microsoft", @"Microsoft", @"Windows", @"windows", @"cancer", @"Cancer", @"Pancreatic Cancer", @"pancreaticcancer", @"Android", @"android", @"Kindle", @"kindle", nil];
}

+ (NSArray *)good
{
    return [NSArray arrayWithObjects:@"Apple", @"Jobs", @"Steve", @"Myst", @"iPhone", @"Mac", @"iOS", @"iPad", @"iPod", @"Lion", @"Get Smart", @"Max", @"Smart", nil];
}

+ (NSArray *)swearBad
{
    if (YES) {
        return [NSArray arrayWithObjects:@"fuck", @"shit", @"bitch", @"sex", @"nigger", @"nuts", @"poo", @"bum", @"crap", @"hell", @"wtf", @"wth", @"shutup", @"btch", @"nerd", @"vagi", @"whore", @"jerk", @"idiot", @"id10t", @"fag", @"homo", @"honkey", @"hump", @"ass", @"arse", @"bastard", @"blow", @"butt", @"cock", @"dick", @"douche",  @"fat", @"shut", @"fudge", @"gay", @"damn", @"dammit", @"damit", @"hoe", @"cunt", @"dyke", @"les", @"balls", @"sack", @"penis", @"piss", @"slut", @"testicle", @"WTF", @"bugger", nil];
    }
}

+ (NSArray *)drugBad
{
    if (YES) {
        return [NSArray arrayWithObjects:@"meth", @"ecstacy", @"marijuana", @"cig", @"smoke", @"joint", @"heroin", @"opium", @"opiod", @"alcohol", @"booze", @"drink", @"binge", @"keg", @"rohypnol", @"ghb", @"GHB", @"inhalant", @"ketamine", @"dui", @"DUI", @"DWI", @"dwi", @"rave", nil];
    }
}


+ (double)maybeAnalyzeFunction:(NSString *)input radians:(BOOL)radians{//saves lots of time
    double originalInputDoubleValue = [input doubleValue];
    NSString *stringMayBeDouble = [NSString stringWithFormat:@"%g",originalInputDoubleValue];
    if ([stringMayBeDouble isEqualToString:input]) {
        return originalInputDoubleValue;//2 for @"2" input or @"2-1" input
    }
    if (input.length>=4) {
        NSString *first3Letters = [input substringToIndex:3];
        if ([first3Letters isEqual:NEGATIVE]) {
            NSString *positive = [input substringFromIndex:3];
            double positiveDoubleValue = [positive doubleValue];
            NSString *stringFromPositiveDoubleValue = [NSString stringWithFormat:@"%g", positiveDoubleValue];
            if ([stringFromPositiveDoubleValue isEqualToString:positive]) {
                return -1*positiveDoubleValue;
            }
        }
    }
    if ([input isEqualToString:NEGATIVE]) {
        return -1;
    }
    return [ProgramBrain analyzeFunction:input radians:radians];
}

+ (NSString *)replacementFor:(double)toReplace
{
    NSMutableString *string = [NSMutableString stringWithFormat:@"%g", toReplace];
    if (![ProgramBrain string:string containsString:@"e"]) return string;
    int elocation = [string rangeOfString:@"e"].location;
    NSString *exponentString = [string substringFromIndex:elocation+ 1];
    int exponent = [[exponentString stringByReplacingOccurrencesOfString:@"+" withString:@""] intValue];
    [string setString:[string substringToIndex:[string rangeOfString:@"e"].location]];
    if (![ProgramBrain string:string containsString:@"."]) [string appendString:@"."];
    int decimalPlace = [string rangeOfString:@"."].location;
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


+ (double)analyzeFunction:(NSString *)input radians:(BOOL)radians{//called directly from function variable for value
    
    double analyzedInput;
    
    if (input.length>=3) {
        NSRange rangeOfBetweenParenthesis = NSMakeRange(1, input.length-2);
        NSString *between = [input substringWithRange:rangeOfBetweenParenthesis];
        NSString *left = [input stringByReplacingOccurrencesOfString:between withString:@""];
        if ([left isEqualToString:@"()"]) {
            double betweendoublevalue = [between doubleValue];
            NSString *betweenStringFromDouble=[NSString stringWithFormat:@"%g", betweendoublevalue];
            if ([between isEqualToString:betweenStringFromDouble]) {
                return betweendoublevalue;
            }
        }
    }
    
    int howManyTimes = 1;
    int nested = 0;
    for (int indexForNested=0; indexForNested<input.length; indexForNested++) {
        NSRange rangeForSearch = NSMakeRange(indexForNested, 1);
        NSString *theLetter = [input substringWithRange:rangeForSearch];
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
        analyzedInput = [input doubleValue];
        ///PEMDAS!
        if ([ProgramBrain string:input containsString:@"("]) {
            NSRange rangeOfEnd = [input rangeOfString:@")"];
            int rangeOfEndLocation = rangeOfEnd.location+1;
            if (input.length>rangeOfEndLocation) {
                NSRange rangeOfAfter = NSMakeRange(rangeOfEndLocation, 1);
                NSString *after = [input substringWithRange:rangeOfAfter];
                if ([ProgramBrain stringIsntOperation:after]&&![after isEqualToString:@")"]&&![after isEqualToString:@"%"]&&![after isEqualToString:@"!"]) {
                    input = [input stringByReplacingCharactersInRange:rangeOfEnd withString:@")*"];
                }
            }
            int locationOfFirstParenthesis = [input rangeOfString:@"("].location;
            NSString *beforeParenthesis = [input substringToIndex:locationOfFirstParenthesis];
            if ([ProgramBrain stringIsntOperation:[ProgramBrain letterBefore:@"(" inString:input]]&& ![beforeParenthesis hasSuffix:@"sqrt"] && ![beforeParenthesis hasSuffix:@"sin"] && ![beforeParenthesis hasSuffix:@"csc"] && ![beforeParenthesis hasSuffix:@"cos"] && ![beforeParenthesis hasSuffix:@"sec"] && ![beforeParenthesis hasSuffix:@"tan"] && ![beforeParenthesis hasSuffix:@"cot"] && ![beforeParenthesis hasSuffix:@"abs"] && ![beforeParenthesis hasSuffix:@"log"] && ![beforeParenthesis hasSuffix:@"int"] && ![beforeParenthesis hasSuffix:@"ln"] && ![beforeParenthesis hasSuffix:NEGATIVE]) {//no asin because it has prefix sin already
                input = [NSString stringWithFormat:@"%@*%@", [input substringToIndex:locationOfFirstParenthesis], [input substringFromIndex:locationOfFirstParenthesis]];
                locationOfFirstParenthesis++;
            }
            
            NSUInteger endLocation = [input rangeOfString:@")"].location;
            NSUInteger startLocation = locationOfFirstParenthesis+1;
            NSRange letterSearch = NSMakeRange(startLocation, 1);
            int nestedParenthesis = 1;
            while ((letterSearch.location+1)<=input.length) {
                if (nestedParenthesis>-2) {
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
                    
                }
                NSUInteger nextLetter = letterSearch.location + 1;
                letterSearch = NSMakeRange(nextLetter, 1);
            }
            
            
            
            if (!startLocation) startLocation = locationOfFirstParenthesis+1;
            if (endLocation>100) endLocation = input.length;
            NSRange rangeOfParenthesis = NSMakeRange(startLocation, (endLocation-startLocation));
            NSString *inParenthesis = [input substringWithRange:rangeOfParenthesis];
            
            double numberInParenthesis=[ProgramBrain maybeAnalyzeFunction:inParenthesis radians:radians];
            if (numberInParenthesis==NIL_VALUE) return NIL_VALUE;
            
            BOOL specialBeginning = NO;
            int rangeOfParenthesisLocation = rangeOfParenthesis.location;
            
            if (startLocation>=5 && !specialBeginning) {
                NSRange range4before = NSMakeRange((startLocation-5), 4);
                NSString *beforeParenthesis4 = [input substringWithRange:range4before];
                
                
                if ([beforeParenthesis4 isEqualToString:@"sqrt"]) {
                    
                    specialBeginning=YES;
                    if (numberInParenthesis<0) return NIL_VALUE;
                    numberInParenthesis = sqrt(numberInParenthesis);
                    input = [input stringByReplacingCharactersInRange:range4before withString:@""];
                    rangeOfParenthesis = NSMakeRange((rangeOfParenthesisLocation-4), rangeOfParenthesis.length);
                } else if ([beforeParenthesis4 isEqualToString:@"atan"]) {
                    specialBeginning=YES;
                    numberInParenthesis = atan(numberInParenthesis);//radians
                    if (!radians) numberInParenthesis = numberInParenthesis*180/M_PI;
                    input = [input stringByReplacingCharactersInRange:range4before withString:@""];
                    rangeOfParenthesis = NSMakeRange((rangeOfParenthesisLocation-4), rangeOfParenthesis.length);
                } else if ([beforeParenthesis4 isEqualToString:@"acot"]) {
                    specialBeginning=YES;
                    numberInParenthesis = atan(1/numberInParenthesis);//radians
                    if (!radians) numberInParenthesis = numberInParenthesis*180/M_PI;
                    input = [input stringByReplacingCharactersInRange:range4before withString:@""];
                    rangeOfParenthesis = NSMakeRange((rangeOfParenthesisLocation-4), rangeOfParenthesis.length);
                } else if ([beforeParenthesis4 isEqualToString:@"asin"]) {
                    specialBeginning=YES;
                    if ((numberInParenthesis<-1)||(numberInParenthesis>1))return NIL_VALUE;
                    numberInParenthesis = asin(numberInParenthesis);//radians
                    if (!radians) numberInParenthesis = numberInParenthesis*180/M_PI;
                    input = [input stringByReplacingCharactersInRange:range4before withString:@""];
                    rangeOfParenthesis = NSMakeRange((rangeOfParenthesisLocation-4), rangeOfParenthesis.length);
                } else if ([beforeParenthesis4 isEqualToString:@"acsc"]) {
                    specialBeginning=YES;
                    if ((numberInParenthesis>-1)&&(numberInParenthesis<1))return NIL_VALUE;
                    numberInParenthesis = asin(1/numberInParenthesis);//radians
                    if (!radians) numberInParenthesis = numberInParenthesis*180/M_PI;
                    input = [input stringByReplacingCharactersInRange:range4before withString:@""];
                    rangeOfParenthesis = NSMakeRange((rangeOfParenthesisLocation-4), rangeOfParenthesis.length);
                } else if ([beforeParenthesis4 isEqualToString:@"acos"]) {
                    specialBeginning=YES;
                    if ((numberInParenthesis<-1)||(numberInParenthesis>1))return NIL_VALUE;
                    numberInParenthesis = acos(numberInParenthesis);//radians
                    if (!radians) numberInParenthesis = numberInParenthesis*180/M_PI;
                    input = [input stringByReplacingCharactersInRange:range4before withString:@""];
                    rangeOfParenthesis = NSMakeRange((rangeOfParenthesisLocation-4), rangeOfParenthesis.length);
                } else if ([beforeParenthesis4 isEqualToString:@"asec"]) {
                    specialBeginning=YES;
                    if ((numberInParenthesis>-1)&&(numberInParenthesis<1))return NIL_VALUE;
                    numberInParenthesis = acos(1/numberInParenthesis);//radians
                    if (!radians) numberInParenthesis = numberInParenthesis*180/M_PI;
                    input = [input stringByReplacingCharactersInRange:range4before withString:@""];
                    rangeOfParenthesis = NSMakeRange((rangeOfParenthesisLocation-4), rangeOfParenthesis.length);
                }
                if (specialBeginning) {
                    if ([ProgramBrain stringIsntOperation:[ProgramBrain letterBefore:beforeParenthesis4 inString:input]]){
                        input = [input stringByReplacingOccurrencesOfString:beforeParenthesis4 withString:[@"*" stringByAppendingString:beforeParenthesis4]];
                        range4before=NSMakeRange(range4before.location+1, range4before.length);
                        rangeOfParenthesis=NSMakeRange(rangeOfParenthesisLocation+1, rangeOfParenthesis.length);
                    }
                }
            }
            if (startLocation>=4 && !specialBeginning) {
                NSRange range3before = NSMakeRange((startLocation-4), 3);
                NSString *beforeParenthesis3 = [input substringWithRange:range3before];
                
                if ([beforeParenthesis3 isEqualToString:@"log"]) {
                    specialBeginning=YES;
                    if (numberInParenthesis>0) numberInParenthesis = log10(numberInParenthesis);
                    else return NIL_VALUE;
                    input = [input stringByReplacingCharactersInRange:range3before withString:@""];
                    rangeOfParenthesis = NSMakeRange((rangeOfParenthesisLocation-3), rangeOfParenthesis.length);
                } else if ([beforeParenthesis3 isEqualToString:@"sin"]) {
                    specialBeginning=YES;
                    numberInParenthesis = sin([ProgramBrain analyzeFunctionAngle:numberInParenthesis radians:radians]);
                    input = [input stringByReplacingCharactersInRange:range3before withString:@""];
                    rangeOfParenthesis = NSMakeRange((rangeOfParenthesisLocation-3), rangeOfParenthesis.length);
                } else if ([beforeParenthesis3 isEqualToString:@"csc"]) {
                    specialBeginning=YES;
                    numberInParenthesis = 1/sin([ProgramBrain analyzeFunctionAngle:numberInParenthesis radians:radians]);
                    input = [input stringByReplacingCharactersInRange:range3before withString:@""];
                    rangeOfParenthesis = NSMakeRange((rangeOfParenthesisLocation-3), rangeOfParenthesis.length);
                } else if ([beforeParenthesis3 isEqualToString:@"cos"]) {
                    specialBeginning=YES;
                    numberInParenthesis = cos([ProgramBrain analyzeFunctionAngle:numberInParenthesis radians:radians]);
                    input = [input stringByReplacingCharactersInRange:range3before withString:@""];
                    rangeOfParenthesis = NSMakeRange((rangeOfParenthesisLocation-3), rangeOfParenthesis.length);
                } else if ([beforeParenthesis3 isEqualToString:@"sec"]) {
                    specialBeginning=YES;
                    numberInParenthesis = 1/cos([ProgramBrain analyzeFunctionAngle:numberInParenthesis radians:radians]);
                    input = [input stringByReplacingCharactersInRange:range3before withString:@""];
                    rangeOfParenthesis = NSMakeRange((rangeOfParenthesisLocation-3), rangeOfParenthesis.length);
                } else if ([beforeParenthesis3 isEqualToString:@"tan"]) {
                    specialBeginning=YES;
                    numberInParenthesis = tan([ProgramBrain analyzeFunctionAngle:numberInParenthesis radians:radians]);
                    input = [input stringByReplacingCharactersInRange:range3before withString:@""];
                    rangeOfParenthesis = NSMakeRange((rangeOfParenthesisLocation-3), rangeOfParenthesis.length);
                } else if ([beforeParenthesis3 isEqualToString:@"cot"]) {
                    specialBeginning=YES;
                    numberInParenthesis = 1/tan([ProgramBrain analyzeFunctionAngle:numberInParenthesis radians:radians]);
                    input = [input stringByReplacingCharactersInRange:range3before withString:@""];
                    rangeOfParenthesis = NSMakeRange((rangeOfParenthesisLocation-3), rangeOfParenthesis.length);
                } else if ([beforeParenthesis3 isEqualToString:@"abs"]) {
                    specialBeginning=YES;
                    numberInParenthesis = [ProgramBrain absoluteValue:numberInParenthesis];
                    input = [input stringByReplacingCharactersInRange:range3before withString:@""];
                    rangeOfParenthesis = NSMakeRange((rangeOfParenthesisLocation-3), rangeOfParenthesis.length);
                } else if ([beforeParenthesis3 isEqualToString:@"int"]) {
                    specialBeginning=YES;
                    double old = numberInParenthesis;
                    numberInParenthesis = [ProgramBrain leastInteger:numberInParenthesis];
                    double difference = old-numberInParenthesis;
                    if (difference>=.92) return NIL_VALUE;
                    input = [input stringByReplacingCharactersInRange:range3before withString:@""];
                    rangeOfParenthesis = NSMakeRange((rangeOfParenthesisLocation-3), rangeOfParenthesis.length);
                } else if ([beforeParenthesis3 isEqualToString:NEGATIVE]) {
                    specialBeginning=YES;
                    numberInParenthesis = -1*numberInParenthesis;
                    input = [input stringByReplacingCharactersInRange:range3before withString:@""];
                    rangeOfParenthesis = NSMakeRange((rangeOfParenthesisLocation-3), rangeOfParenthesis.length);
                }
                if (specialBeginning) {
                    if ([ProgramBrain stringIsntOperation:[ProgramBrain letterBefore:beforeParenthesis3 inString:input]]){
                        input = [input stringByReplacingOccurrencesOfString:beforeParenthesis3 withString:[@"*" stringByAppendingString:beforeParenthesis3]];
                        //range3before=NSMakeRange(range3before.location+1, range3before.length);
                        rangeOfParenthesis=NSMakeRange(rangeOfParenthesisLocation+1, rangeOfParenthesis.length);
                    }
                }
            }
            if (startLocation>=3 && !specialBeginning) {
                NSRange range2before = NSMakeRange((startLocation-3), 2);
                NSString *beforeParenthesis2 = [input substringWithRange:range2before];
                
                if ([beforeParenthesis2 isEqualToString:@"ln"]) {
                    specialBeginning=YES;
                    if (numberInParenthesis>0) numberInParenthesis = log(numberInParenthesis);
                    else return NIL_VALUE;
                    input = [input stringByReplacingCharactersInRange:range2before withString:@""];
                    rangeOfParenthesis = NSMakeRange((rangeOfParenthesisLocation-2), rangeOfParenthesis.length);
                }
                if (specialBeginning) {
                    if ([ProgramBrain stringIsntOperation:[ProgramBrain letterBefore:beforeParenthesis2 inString:input]]){
                        input = [input stringByReplacingOccurrencesOfString:beforeParenthesis2 withString:[@"*" stringByAppendingString:beforeParenthesis2]];
                        //range2before=NSMakeRange(range2before.location+1, range2before.length);
                        rangeOfParenthesis=NSMakeRange(rangeOfParenthesisLocation+1, rangeOfParenthesis.length);
                    }
                }
            }
            NSString *toReplace = [ProgramBrain replacementFor:numberInParenthesis];
            if (numberInParenthesis<0) toReplace = [@"@%!" stringByAppendingString:[toReplace stringByReplacingOccurrencesOfString:@"-" withString:@""]];
            
            BOOL onlyParenthesis=([[input stringByReplacingOccurrencesOfString:inParenthesis withString:@""] isEqual:@"()"]);
            
            input = [input stringByReplacingCharactersInRange:rangeOfParenthesis withString:toReplace];
            
            if ([ProgramBrain stringIsntOperation:[ProgramBrain letterBefore:@"(" inString:input]]){
                input = [input stringByReplacingOccurrencesOfString:@"(" withString:@"*("];
            }
            if ([input rangeOfString:@"("].length) {
                input = [input stringByReplacingCharactersInRange:[input rangeOfString:@"("] withString:@""];
            }
            
            if ([input rangeOfString:@")"].length) {
                input = [input stringByReplacingCharactersInRange:[input rangeOfString:@")"] withString:@""];
            }
            
            if (onlyParenthesis) {
                return numberInParenthesis;
            }
        } else if ([ProgramBrain string:input containsString:@"+"]) {
            
            NSArray *partsToAdd = [input componentsSeparatedByString:@"+"];
            
            double sum = 0;
            
            for (NSString *partToAdd in partsToAdd) {
                double nextPart = [ProgramBrain maybeAnalyzeFunction:partToAdd radians:radians];
                if (nextPart!=NIL_VALUE) sum += nextPart;
                else return NIL_VALUE;
                
            }
            return sum;
        } else if ([ProgramBrain string:input containsString:@"-"]) {
            NSArray *partsToSubtract = [input componentsSeparatedByString:@"-"];
            double start = [ProgramBrain maybeAnalyzeFunction:[partsToSubtract objectAtIndex:0] radians:radians];
            double difference = 2*start;//will subtract start in enumeration
            for (NSString *part in partsToSubtract) {
                double nextPart = [ProgramBrain maybeAnalyzeFunction:part radians:radians];
                if (nextPart!=NIL_VALUE) difference -= nextPart;
                else return NIL_VALUE;
            }
            return difference;
        } else if ([ProgramBrain string:input containsString:@"*"]) {
            NSArray *partsToMultiply = [input componentsSeparatedByString:@"*"];
            double product = 1;
            for (int n=0; n<partsToMultiply.count; n++) {//for every string
                double nextPart = [ProgramBrain maybeAnalyzeFunction:[partsToMultiply objectAtIndex:n] radians:radians];
                if (nextPart!=NIL_VALUE) product *= nextPart;
                else return NIL_VALUE;
            }
            return product;
        } else if ([ProgramBrain string:input containsString:@"/"]) {
            NSArray *partsToDivide = [input componentsSeparatedByString:@"/"];
            double quotient = [ProgramBrain maybeAnalyzeFunction:[partsToDivide objectAtIndex:0] radians:radians];
            BOOL n=NO;
            for (NSString *divisorString in partsToDivide) {//for every string
                if (n) {
                    double divisor = [ProgramBrain maybeAnalyzeFunction:divisorString radians:radians];
                    if ((divisor<.07) && (divisor>-.07)) {
                        return NIL_VALUE;
                    }
                    quotient /= divisor;
                }
                n=YES;
            }
            return quotient;
        } else if ([ProgramBrain string:input containsString:@"^"]) {
            NSArray *partsToExponent = [input componentsSeparatedByString:@"^"];
            double decimalLonghand = [ProgramBrain maybeAnalyzeFunction:[partsToExponent objectAtIndex:0] radians:radians];
            BOOL n=NO;
            for (NSString *exponentPart in partsToExponent) {
                if (n) {//not the first one
                    double exponent = [ProgramBrain maybeAnalyzeFunction:exponentPart radians:radians];
                    double test = pow(decimalLonghand, exponent);
                    if (decimalLonghand<0) {
                        if (![[NSString stringWithFormat:@"%g", test] doubleValue]) {
                            return NIL_VALUE;
                        }
                    }
                    decimalLonghand = test;
                }
                n=YES;
            }
            return decimalLonghand;
        } else {
            if ([input hasSuffix:@"%"]) {
                analyzedInput=[input doubleValue];
                analyzedInput/=100;
                input=[NSString stringWithFormat:@"%g", analyzedInput];
            } else if ([input hasSuffix:@"!"]) {
                int factorialNumber =floor([input doubleValue]);
                analyzedInput=factorial(factorialNumber);
                if (!analyzedInput) return NIL_VALUE;
                return analyzedInput;
            }
        }
    }
    return analyzedInput;
}

+ (NumberValue)analyzeInput:(NSString *)input delegate:(id <ProgramBrainDelegateProtocol>)delegate
{
    input = [input stringByReplacingOccurrencesOfString:@" " withString:@""];
    NumberValue analyzedInput = value([input doubleValue]);
    NSLog(@"Analyzing %@", input);
    if ([[ProgramBrain bad] containsObject:input]) return error(InvalidInput);
    if ([[ProgramBrain good] containsObject:input]) return value(42);
    for (NSString *swear in [ProgramBrain swearBad]) {
        if ([ProgramBrain string:[input lowercaseString] containsString:swear]) abort();
    }
    for (NSString *drug in [ProgramBrain drugBad]) {
        if ([ProgramBrain string:[input lowercaseString] containsString:drug]) {
            dispatch_sync(dispatch_get_main_queue(), ^{
                [delegate messUpStuff];
                sleep(5);
                abort();
            });
        }
    }
    if ([ProgramBrain string:input containsString:@"rehab"]) {
        [delegate setStarterVariables];
        [delegate resetAllSettings];
        return value(42);
    }
    input = [input stringByReplacingOccurrencesOfString:@"√" withString:@"sqrt"];
    input = [input stringByReplacingOccurrencesOfString:@"×" withString:@"*"];
    input = [input stringByReplacingOccurrencesOfString:@"÷" withString:@"/"];
    input = [input stringByReplacingOccurrencesOfString:@"e-" withString:@"e@%!"];
    input = [input stringByReplacingOccurrencesOfString:@"π" withString:@"pi"];
    input = [input stringByReplacingOccurrencesOfString:@"Φ" withString:@"phi"];
    input = [input stringByReplacingOccurrencesOfString:@"²" withString:@"^2"];
    input = [input stringByReplacingOccurrencesOfString:@"sec" withString:@"QW"];
    input = [input stringByReplacingOccurrencesOfString:@"asec" withString:@"[WQ"];
    
    BOOL should = [ProgramBrain containLetters:input];
    NSDictionary *variables = nil;
    NSDictionary *constants = nil;
    NSDictionary *hiddenConstants = nil;
    if ([delegate valueForSettingTitle:@"Variables Enabled"]&&should) variables = [delegate variables];
    if ([delegate valueForSettingTitle:@"Constants Enabled"]&&should) constants = [delegate constants];
    if ([delegate valueForSettingTitle:@"Secrets Enabled"]&&should) hiddenConstants = [delegate hiddenConstants];
    for (NSString *variable in variables) {
        if ([ProgramBrain string:input containsString:variable]) {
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
            NSString *toReplace = [self replacementForValue:[self maybeAnalyzeInput:value delegate:delegate] delegate:delegate];
            NSString *replacement = [NSString stringWithFormat:@"(%@)", toReplace];
            input = [input stringByReplacingOccurrencesOfString:variable withString:replacement];
        }
    }
    
    for (NSString *hiddenConstant in hiddenConstants) {
        if ([ProgramBrain string:input containsString:hiddenConstant]) {
            NSString *replacement = [NSString stringWithFormat:@"(%@)", [ProgramBrain replacementFor:[[hiddenConstants objectForKey:hiddenConstant] doubleValue]]];
            input = [input stringByReplacingOccurrencesOfString:hiddenConstant withString:replacement];
        }
    }
    
    for (NSString *constant in constants) {
        if ([ProgramBrain string:input containsString:constant]&&![constant isEqual:@"e"]) {
            NSString *replacement = [NSString stringWithFormat:@"(%@)", [ProgramBrain replacementFor:[[constants objectForKey:constant] doubleValue]]];
            input = [input stringByReplacingOccurrencesOfString:constant withString:replacement];
        }
    }
    
    if ([ProgramBrain string:input containsString:@"e"]) {
        input = [input stringByReplacingOccurrencesOfString:@"e" withString:[NSString stringWithFormat:@"(%g)", [[constants objectForKey:@"e"] doubleValue]]];
    }
    
    input = [input stringByReplacingOccurrencesOfString:@"*-" withString:@"*@%!"];
    input = [input stringByReplacingOccurrencesOfString:@"+-" withString:@"+@%!"];
    input = [input stringByReplacingOccurrencesOfString:@"--" withString:@"-@%!"];
    input = [input stringByReplacingOccurrencesOfString:@"/-" withString:@"/@%!"];
    input = [input stringByReplacingOccurrencesOfString:@"^-" withString:@"^@%!"];
    input = [input stringByReplacingOccurrencesOfString:@"(-" withString:@"(@%!"];
    input = [input stringByReplacingOccurrencesOfString:@"QW" withString:@"sec"];
    input = [input stringByReplacingOccurrencesOfString:@"[WQ" withString:@"asec"];
    
    int howManyTimes = 1;
    int nested = 0;
    for (int indexForNested=0; indexForNested<input.length; indexForNested++) {
        NSRange rangeForSearch = NSMakeRange(indexForNested, 1);
        NSString *theLetter = [input substringWithRange:rangeForSearch];
        if ([theLetter isEqualToString:@"("]) {
            if (nested==0) {
                howManyTimes++;
            }
            nested ++;
        } else if ([theLetter isEqualToString:@")"]) {
            nested--;
        }
    }
    int totalHowMany = [ProgramBrain occurancesOfString:@"(" inString:input]+1;
    [ProgramBrain sendMessage:ANALYZEINPUTPROGRESS withObject:delegate andUserInfo:[NSDictionary dictionaryWithObjectsAndKeys:[NSNumber numberWithInt:totalHowMany], TOTAL, TOTAL, PROGRESSPROPERTY, nil]];
    for (int n=1; n<=howManyTimes; n++) {//10 times
        [ProgramBrain sendMessage:ANALYZEINPUTPROGRESS withObject:delegate andUserInfo:[NSDictionary dictionaryWithObjectsAndKeys:[NSNumber numberWithInt:1], PROGRESSION, STARTINGNEXT, PROGRESSPROPERTY, nil]];
        if ([ProgramBrain string:input containsString:@")"]) {
            NSRange rangeOfEnd = [input rangeOfString:@")"];
            if (input.length>rangeOfEnd.location+1) {
                NSRange rangeOfAfter = NSMakeRange(rangeOfEnd.location+1, 1);
                NSString *after = [input substringWithRange:rangeOfAfter];
                if ([ProgramBrain stringIsntOperation:after]&&![after isEqualToString:@")"]&&![after isEqualToString:@"%"]&&![after isEqualToString:@"!"]) {
                    input = [input stringByReplacingCharactersInRange:rangeOfEnd withString:@")*"];
                }
            }
        }
        if (![input isEqualToString:@""]) {//if something is in the string
             analyzedInput = value([input doubleValue]);
             
             //PEMDAS!
             if ([ProgramBrain string:input containsString:@"("]) {
                 NSString *beforeParenthesis = [input substringToIndex:[input rangeOfString:@"("].location];
                 if ([ProgramBrain stringIsntOperation:[ProgramBrain letterBefore:@"(" inString:input]]&& ![beforeParenthesis hasSuffix:@"sqrt"] && ![beforeParenthesis hasSuffix:@"sin"] && ![beforeParenthesis hasSuffix:@"csc"] && ![beforeParenthesis hasSuffix:@"cos"] && ![beforeParenthesis hasSuffix:@"sec"] && ![beforeParenthesis hasSuffix:@"tan"] && ![beforeParenthesis hasSuffix:@"cot"] && ![beforeParenthesis hasSuffix:@"abs"] && ![beforeParenthesis hasSuffix:@"log"] && ![beforeParenthesis hasSuffix:@"int"] && ![beforeParenthesis hasSuffix:@"sin"] && ![beforeParenthesis hasSuffix:@"ln"] && ![beforeParenthesis hasSuffix:@"@%!"]) {
                     NSRange rangeOfFirstParenthesisToDoPhantom = [input rangeOfString:@"("];
                     input = [NSString stringWithFormat:@"%@*%@", [input substringToIndex:rangeOfFirstParenthesisToDoPhantom.location], [input substringFromIndex:rangeOfFirstParenthesisToDoPhantom.location]];
                     //lengthOfInput=input.length;
                 }
                 
                 NSUInteger endLocation = [input rangeOfString:@")"].location;
                 NSUInteger startLocation = [input rangeOfString:@"("].location+1;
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
                 
                 
                 
                 if (!startLocation) startLocation = [input rangeOfString:@"("].location+1;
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
                         if ([ProgramBrain stringIsntOperation:[ProgramBrain letterBefore:beforeParenthesis4 inString:input]]){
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
                         if ([ProgramBrain stringIsntOperation:[ProgramBrain letterBefore:beforeParenthesis3 inString:input]]){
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
                             if ([ProgramBrain stringIsntOperation:[ProgramBrain letterBefore:beforeParenthesis2 inString:input]]){
                                 input = [input stringByReplacingOccurrencesOfString:beforeParenthesis2 withString:[@"*" stringByAppendingString:beforeParenthesis2]];
                                 range2before=NSMakeRange(range2before.location+1, range2before.length);
                                 rangeOfParenthesis=NSMakeRange(rangeOfParenthesis.location+1, rangeOfParenthesis.length);
                             }
                         }
                     }
                 }/*
                 if (startLocation>=2 && !specialBeginning) {
                     NSRange range1before = NSMakeRange((startLocation-2), 1);
                     NSString *beforeParenthesis1 = [input substringWithRange:range1before];
                     
                     if ([beforeParenthesis1 isEqualToString:@"2"]) {
                         specialBeginning=YES;
                         numberInParenthesis = 2*(numberInParenthesis);
                         input = [input stringByReplacingCharactersInRange:range1before withString:@""];
                         rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-1), rangeOfParenthesis.length);
                     }
                     if (specialBeginning) {
                         if ([ProgramBrain stringIsntOperation:[ProgramBrain letterBefore:beforeParenthesis1 inString:input]]){
                             input = [input stringByReplacingOccurrencesOfString:beforeParenthesis1 withString:[@"*" stringByAppendingString:beforeParenthesis1]];
                             range1before=NSMakeRange(range1before.location+1, range1before.length);
                             rangeOfParenthesis=NSMakeRange(rangeOfParenthesis.location+1, rangeOfParenthesis.length);
                         }
                     }
                 }*/
                 NSString *toReplace = [ProgramBrain replacementForValue:numberInParenthesis delegate:delegate];
                 if (numberInParenthesis.value<0) toReplace = [@"@%!" stringByAppendingString:[toReplace stringByReplacingOccurrencesOfString:@"-" withString:@""]];
                 
                 BOOL onlyParenthesis=NO;
                 if ([[input stringByReplacingOccurrencesOfString:inParenthesis withString:@""] isEqual:@"()"]) onlyParenthesis=YES;
                 
                 input = [input stringByReplacingCharactersInRange:rangeOfParenthesis withString:toReplace];
                 
                 if ([ProgramBrain stringIsntOperation:[ProgramBrain letterBefore:@"(" inString:input]]){
                     input = [input stringByReplacingOccurrencesOfString:@"(" withString:@"*("];
                 }
                 if ([input rangeOfString:@"("].length) {
                     input = [input stringByReplacingCharactersInRange:[input rangeOfString:@"("] withString:@""];
                 }
                 
                 if ([input rangeOfString:@")"].length) {
                     input = [input stringByReplacingCharactersInRange:[input rangeOfString:@")"] withString:@""];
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
            
            /*if ([ProgramBrain string:input containsString:@""]) {
             input = [input stringByReplacingOccurrencesOfString:@"<#replace#>" withString:@"<#with#>"];
             }*/
        } else {
            return error(BlankInput);
        }
        [ProgramBrain sendMessage:ANALYZEINPUTPROGRESS withObject:delegate andUserInfo:[NSDictionary dictionaryWithObjectsAndKeys:[NSNumber numberWithInt:1], PROGRESSION, ENDINGNEXT, PROGRESSPROPERTY, nil]];
    }
    NSLog(@"Evaluated %g", analyzedInput);
    return analyzedInput;
}

+ (int)factorial:(int)factorial
{
    int number = 1;
    double positive = [ProgramBrain absoluteValue:factorial];
    int plusOrMinus = factorial/positive;
    for (int n=1; n<=positive; n++) {
        number*=n;
    }
    factorial=number*plusOrMinus;
    return factorial;
}

+ (BOOL)string:(NSString *)string endsWithSuffix:(NSString *)suffix
{
    BOOL toReturn = NO;
    if (suffix.length<=string.length) {
        NSString *suffixOfString = [string substringFromIndex:(string.length-suffix.length)];
        if ([suffixOfString isEqualToString:suffix]) {
            toReturn=YES;
        }
        
    }
    return toReturn;
}

+ (BOOL)string:(NSString *)string endsWithAnyOfStringsIn:(NSArray *)array
{
    BOOL toReturn = NO;
    for (NSString *possibleSuffix in array) {
        if (possibleSuffix.length<=string.length) {
            toReturn = [ProgramBrain string:string endsWithSuffix:possibleSuffix];
            string = [string stringByReplacingOccurrencesOfString:possibleSuffix withString:@""];
        }
    }
    return toReturn;
}
+ (NumberValue)analyzeVariableSetter:(NSString *)setter delegate:(id <ProgramBrainDelegateProtocol>)delegate
{
    setter = [setter stringByReplacingOccurrencesOfString:@" " withString:@""];
    NSArray *array = [setter componentsSeparatedByString:@"→"];
    
    NumberValue variableValue = [ProgramBrain maybeAnalyzeInput:[array objectAtIndex:0] delegate:delegate];
    [delegate setVariable:[array objectAtIndex:1] toValue:variableValue];
    return variableValue;
}

+ (NumberValue)maybeAnalyzeInput:(NSString *)input  delegate:(id <ProgramBrainDelegateProtocol>)delegate{//saves lots of time
    if (!input.length) return error(BlankInput);
    NumberValue analyzed = value(0);
    double beginningOrEntireDouble = [input doubleValue];//2 for @"2" input or @"2-1" input
    NSString *beginningString=[NSString stringWithFormat:@"%g", beginningOrEntireDouble];
    if ([beginningString isEqualToString:input]) {
        return value(beginningOrEntireDouble);
    }
    //BOOL negative = NO;
    BOOL noOperations=(![ProgramBrain string:input containsString:@"+"] && ([ProgramBrain occurancesOfString:@"-" inString:input]==[ProgramBrain occurancesOfString:@"e-" inString:input]) && ![ProgramBrain string:input containsString:@"*"] && ![ProgramBrain string:input containsString:@"/"] && ![ProgramBrain string:input containsString:@"^"] && ![ProgramBrain string:input containsString:@"²"] && ![ProgramBrain string:input containsString:@")"] && ![ProgramBrain string:input containsString:@"("]);
    if (input.length>2) {
        NSString *first3Letters = [input substringToIndex:3];
        if ([first3Letters isEqual:@"@%!"] && noOperations) {
            NSString *positive = [input substringFromIndex:3];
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
    if ([ProgramBrain string:input containsString:PLUS]&&noOperations) {
        return [ProgramBrain maybeAnalyzeInput:[input stringByReplacingOccurrencesOfString:PLUS withString:@"+"] delegate:delegate];
    } else if ([ProgramBrain string:input containsString:MINUS]&&noOperations) {
        return [ProgramBrain maybeAnalyzeInput:[input stringByReplacingOccurrencesOfString:MINUS withString:@"-"] delegate:delegate];
    }
    if ([ProgramBrain string:input containsString:@"→"]) {
        analyzed = [ProgramBrain analyzeVariableSetter:input delegate:delegate];
    } else {
        analyzed = [ProgramBrain analyzeInput:input delegate:delegate];
    }
    return analyzed;
}

+ (double)analyzeUnit:(NSString *)unit withValue:(NSString *)value ouput:(NSString *)output delegate:(id <ProgramBrainDelegateProtocol>)delegate
{
    double inBaseUnits=0;
    double inOutputUnits=0;
    if ([unit isEqualToString:@"speed"]) {//units/minute
        if ([ProgramBrain string:value endsWithAnyOfStringsIn:[NSArray arrayWithObjects:@"/h", @"/hour", @"/hr", nil]]) {
            inBaseUnits=[ProgramBrain maybeAnalyzeInput:value delegate:delegate].value/60;
        } else if ([ProgramBrain string:value endsWithAnyOfStringsIn:[NSArray arrayWithObjects:@"/s", @"/seconds", @"/second", nil]]) {
            inBaseUnits=[ProgramBrain maybeAnalyzeInput:value delegate:delegate].value*60;
        } else if ([ProgramBrain string:value endsWithAnyOfStringsIn:[NSArray arrayWithObjects:@"/day", @"days", @"d", nil]]) {
            inBaseUnits=[ProgramBrain maybeAnalyzeInput:value delegate:delegate].value/24/60;
        } else if ([ProgramBrain string:value endsWithAnyOfStringsIn:[NSArray arrayWithObjects:@"/week", @"/w", nil]]) {
            inBaseUnits=[ProgramBrain maybeAnalyzeInput:value delegate:delegate].value/7/24/60;
        } else if ([ProgramBrain string:value endsWithAnyOfStringsIn:[NSArray arrayWithObjects:@"/month", @"/mon", nil]]) {
            inBaseUnits=[ProgramBrain maybeAnalyzeInput:value delegate:delegate].value/30/24/60;
        } else if ([ProgramBrain string:value endsWithAnyOfStringsIn:[NSArray arrayWithObjects:@"/year", @"/y", nil]]) {
            inBaseUnits=[ProgramBrain maybeAnalyzeInput:value delegate:delegate].value/365.25/24/60;
        } else {
            inBaseUnits=[ProgramBrain maybeAnalyzeInput:value delegate:delegate].value;
        }
        
        if ([output isEqualToString:@"/m"]) {
            inOutputUnits=inBaseUnits;
        }
    }
    
    return inOutputUnits;
}

+ (NSString *)phantomMultiplicationOf:(NSString *)subString inString:(NSString *)superString
{
    NSString *answer = superString;
    if ([ProgramBrain string:superString containsString:subString]) {
        NSRange rangeOfSubstring = [superString rangeOfString:subString];
        if (rangeOfSubstring.location>0) {//if not beginning of string
            answer = [superString stringByReplacingOccurrencesOfString:subString withString:[@"*" stringByAppendingString:subString]];
        }
    }
    return answer;
}

+ (double)absoluteValue:(double)number
{
    if (number<0) {
        return -1*number;
    } else {
        return number;
    }
}

+ (NumberValue)numberAbsoluteValue:(NumberValue)number {
    return value(sqrt(number.imaginaryPart*number.imaginaryPart+number.value*number.value));
}

+ (BOOL)string:(NSString *)superString containsString:(NSString *)subString
{
    return [superString rangeOfString:subString].length > 0;
}

+ (double)leastInteger:(double)number
{
    return floor(number);
}



@end

/*
 + (NSString *)string:(int)before charactersBefore:(NSString *)subString inString:(NSString *)superString//not checked
 {
 int location = 0;
 if (before>=0) {
 location =[superString rangeOfString:subString].location-before;
 } else {
 location = [superString rangeOfString:subString].location + [superString rangeOfString:subString].length + before + 1;
 }
 NSRange range = NSMakeRange(location, abs(before));
 NSString *toReturn = nil;
 if (location>=0) {
 toReturn = [superString substringWithRange:range];
 }
 
 return toReturn;
 }
 
 + (NSString *)findVariableInString:(NSString *)first orString:(NSString *)second
 {
 NSString *variable = @"x";
 if ([ProgramBrain string:first containsString:@"x"]||[ProgramBrain string:second containsString:@"x"]) {
 variable=@"x";
 } else if ([ProgramBrain string:first containsString:@"y"]||[ProgramBrain string:second containsString:@"y"]) {
 variable=@"y";
 } else if ([ProgramBrain string:first containsString:@"z"]||[ProgramBrain string:second containsString:@"z"]) {
 variable=@"z";
 } else if ([ProgramBrain string:first containsString:@"n"]||[ProgramBrain string:second containsString:@"n"]) {
 variable=@"n";
 } else if ([ProgramBrain string:first containsString:@"m"]||[ProgramBrain string:second containsString:@"m"]) {
 variable=@"m";
 } else if ([ProgramBrain string:first containsString:@"a"]||[ProgramBrain string:second containsString:@"a"]) {
 variable=@"a";
 } else if ([ProgramBrain string:first containsString:@"b"]||[ProgramBrain string:second containsString:@"b"]) {
 variable=@"b";
 } else if ([ProgramBrain string:first containsString:@"c"]||[ProgramBrain string:second containsString:@"c"]) {
 variable=@"c";
 } else if ([ProgramBrain string:first containsString:@"d"]||[ProgramBrain string:second containsString:@"d"]) {
 variable=@"d";
 }
 
 else if ([ProgramBrain string:first containsString:@"<#variable#>"]||[ProgramBrain string:second containsString:@"<#variable#>"]) {
 variable=@"<#variable#>";
 }
 
 return variable;
 }
 
 + (NSArray *)analyzeExpression:(NSString *)expression withVariable:(NSString *)variable;
 {
 NSArray *dividedExpression = nil;
 
 if ([ProgramBrain string:expression containsString:@"("]) {
 NSUInteger endLocation = 0;
 NSUInteger startLocation = [expression rangeOfString:@"("].location+1;
 NSRange letterSearch = NSMakeRange(startLocation, 1);
 int nestedParenthesis = 0;
 while ((letterSearch.location+1)<=[expression length]) {
 NSString *letterToCheck = [expression substringWithRange:letterSearch];
 if ([letterToCheck isEqualToString:@")"]) {
 if (!nestedParenthesis) {
 endLocation=letterSearch.location;
 } else {
 nestedParenthesis--;
 }
 } else if ([letterToCheck isEqualToString:@"("]) {
 nestedParenthesis++;
 }
 
 NSUInteger nextLetter = letterSearch.location + 1;
 letterSearch = NSMakeRange(nextLetter, 1);
 }
 
 
 
 if (!startLocation) startLocation = [expression rangeOfString:@"("].location+1;
 if (endLocation>100) endLocation = expression.length;
 NSRange rangeOfParenthesis = NSMakeRange(startLocation, (endLocation-startLocation));
 NSString *inParenthesis = [expression substringWithRange:rangeOfParenthesis];
 
 if (![ProgramBrain string:inParenthesis containsString:variable]) {//if Variable not contains parenthesis
 double numberInParenthesis=[ProgramBrain analyzeInput:inParenthesis];
 
 BOOL specialBeginning = NO;
 
 if (startLocation>=5 && !specialBeginning) {
 NSRange range4before = NSMakeRange((startLocation-5), 4);
 NSString *beforeParenthesis4 = [expression substringWithRange:range4before];
 
 if ([beforeParenthesis4 isEqualToString:@"sqrt"]) {
 specialBeginning=YES;
 numberInParenthesis = sqrt(numberInParenthesis);
 expression = [expression stringByReplacingCharactersInRange:range4before withString:@""];
 rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-4), rangeOfParenthesis.length);
 }
 }
 if (startLocation>=4 && !specialBeginning) {
 NSRange range3before = NSMakeRange((startLocation-4), 3);
 NSString *beforeParenthesis3 = [expression substringWithRange:range3before];
 
 if ([beforeParenthesis3 isEqualToString:@"log"]) {
 specialBeginning=YES;
 numberInParenthesis = log10(numberInParenthesis);
 expression = [expression stringByReplacingCharactersInRange:range3before withString:@""];
 rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-3), rangeOfParenthesis.length);
 }
 }
 if (startLocation>=3 && !specialBeginning) {
 NSRange range2before = NSMakeRange((startLocation-3), 2);
 NSString *beforeParenthesis2 = [expression substringWithRange:range2before];
 
 if ([beforeParenthesis2 isEqualToString:@"ln"]) {
 specialBeginning=YES;
 numberInParenthesis = log(numberInParenthesis);
 expression = [expression stringByReplacingCharactersInRange:range2before withString:@""];
 rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-2), rangeOfParenthesis.length);
 }
 }
 if (startLocation>=2 && !specialBeginning) {
 NSRange range1before = NSMakeRange((startLocation-2), 1);
 NSString *beforeParenthesis1 = [expression substringWithRange:range1before];
 
 if ([beforeParenthesis1 isEqualToString:@"2"]) {
 //specialBeginning=YES;
 numberInParenthesis = 2*(numberInParenthesis);
 expression = [expression stringByReplacingCharactersInRange:range1before withString:@""];
 rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-1), rangeOfParenthesis.length);
 }
 }
 
 
 expression = [expression stringByReplacingCharactersInRange:rangeOfParenthesis withString:[NSString stringWithFormat:@"%g", numberInParenthesis]];
 expression = [expression stringByReplacingCharactersInRange:[expression rangeOfString:@")"] withString:@""];
 expression = [expression stringByReplacingCharactersInRange:[expression rangeOfString:@"("] withString:@""];
 }
 
 }
 
 NSArray *dividedBySum=[expression componentsSeparatedByString:@"+"];
 for (NSString *toAdd in dividedBySum) {
 if (![ProgramBrain string:toAdd containsString:variable]) {
 expression = [expression stringByReplacingOccurrencesOfString:toAdd withString:[NSString stringWithFormat:@"%g", [ProgramBrain analyzeInput:toAdd]]];
 }
 }
 NSArray *dividedByDifference=[expression componentsSeparatedByString:@"-"];
 for (NSString *toSubtract in dividedByDifference) {
 if (![ProgramBrain string:toSubtract containsString:variable]) {
 expression = [expression stringByReplacingOccurrencesOfString:toSubtract withString:[NSString stringWithFormat:@"%g", [ProgramBrain analyzeInput:toSubtract]]];
 }
 }
 NSArray *dividedByMultiplication=[expression componentsSeparatedByString:@"*"];
 for (NSString *toMultiply in dividedByMultiplication) {
 if (![ProgramBrain string:toMultiply containsString:variable]) {
 expression = [expression stringByReplacingOccurrencesOfString:toMultiply withString:[NSString stringWithFormat:@"%g", [ProgramBrain analyzeInput:toMultiply]]];
 }
 }
 NSArray *dividedByDivision=[expression componentsSeparatedByString:@"/"];
 for (NSString *toDivide in dividedByDivision) {
 if (![ProgramBrain string:toDivide containsString:variable]) {
 expression = [expression stringByReplacingOccurrencesOfString:toDivide withString:[NSString stringWithFormat:@"%g", [ProgramBrain analyzeInput:toDivide]]];
 }
 }
 //dividedExpression will be in order of operations
 //figure out how to make it start at variable and work outwards
 for (int n=0; n<=100; n++) {
 if ([ProgramBrain string:expression containsString:@"("]) {
 NSUInteger endLocation = 0;
 NSUInteger startLocation = [expression rangeOfString:@"("].location+1;
 NSRange letterSearch = NSMakeRange(startLocation, 1);
 int nestedParenthesis = 0;
 while ((letterSearch.location+1)<=[expression length]) {
 NSString *letterToCheck = [expression substringWithRange:letterSearch];
 if ([letterToCheck isEqualToString:@")"]) {
 if (!nestedParenthesis) {
 endLocation=letterSearch.location;
 } else {
 nestedParenthesis--;
 }
 } else if ([letterToCheck isEqualToString:@"("]) {
 nestedParenthesis++;
 }
 
 NSUInteger nextLetter = letterSearch.location + 1;
 letterSearch = NSMakeRange(nextLetter, 1);
 }
 
 
 
 if (!startLocation) startLocation = [expression rangeOfString:@"("].location+1;
 if (endLocation>100) endLocation = expression.length;
 NSRange rangeOfParenthesis = NSMakeRange(startLocation, (endLocation-startLocation));
 NSString *inParenthesis = [expression substringWithRange:rangeOfParenthesis];
 
 if (![ProgramBrain string:inParenthesis containsString:@"("]) {
 dividedBySum=[inParenthesis componentsSeparatedByString:@"+"];
 for (NSString *toAdd in dividedBySum) {
 dividedByDifference=[toAdd componentsSeparatedByString:@"-"];
 for (NSString *toSubtract in dividedByDifference) {
 dividedByMultiplication = [toSubtract componentsSeparatedByString:@"*"];
 for (NSString *toMultiply in dividedByMultiplication) {//only division left
 dividedByDivision = [toMultiply componentsSeparatedByString:@"/"];
 for (NSString *toDivide in dividedByDivision) {//only digits an varible left
 toDivide=[ProgramBrain phantomMultiplicationOf:variable inString:toDivide];
 if (![toDivide isEqualToString:variable]) {
 dividedExpression = [dividedExpression arrayByAddingObject:[@"/" stringByAppendingString:toDivide]];
 }
 }
 }
 }
 }
 } else {
 dividedExpression=[dividedExpression arrayByAddingObjectsFromArray:[ProgramBrain analyzeExpression:inParenthesis withVariable:variable]];
 }
 
 
 
 expression = [expression stringByReplacingCharactersInRange:rangeOfParenthesis withString:@""];
 expression = [expression stringByReplacingCharactersInRange:[expression rangeOfString:@")"] withString:@""];
 expression = [expression stringByReplacingCharactersInRange:[expression rangeOfString:@"("] withString:@""];
 
 }
 
 
 
 
 
 }
 
 
 return dividedExpression;
 }
 
 + (double)analyzePossibleEquation:(NSString *)equation
 {
 double variableValue=0;
 if ([ProgramBrain string:equation containsString:@"="]) {
 NSString *firstExpression = [equation substringToIndex:[equation rangeOfString:@"="].location];
 NSString *secondExpression = [equation substringFromIndex:([equation rangeOfString:@"="].location+1)];
 NSString *variable = [ProgramBrain findVariableInString:firstExpression orString:secondExpression];
 //first part
 double firstExpressionValue=0;
 NSArray *firstExpressionDivided=nil;
 if ([ProgramBrain string:firstExpression containsString:variable]) {
 firstExpressionDivided = [ProgramBrain analyzeExpression:firstExpression withVariable:variable];
 } else {
 firstExpressionValue = [ProgramBrain analyzeInput:firstExpression];
 }
 double secondExpressionValue=0;
 NSArray *secondExpressionDivided=nil;
 if ([ProgramBrain string:secondExpression containsString:variable]) {
 secondExpressionDivided = [ProgramBrain analyzeExpression:secondExpression withVariable:variable];
 } else {
 secondExpressionValue = [ProgramBrain analyzeInput:secondExpression];;
 }
 
 } else {//expression
 variableValue=[ProgramBrain analyzeInput:equation];
 }
 return variableValue;
 }*/


/*
 + (double(^)(double x))analyzeExpression:(NSString *)expression
 {
 expression = [expression stringByReplacingOccurrencesOfString:@" " withString:@""];
 expression = [expression stringByReplacingOccurrencesOfString:@"π" withString:@"pi"];
 expression = [expression stringByReplacingOccurrencesOfString:@"√" withString:@"sqrt"];
 expression = [expression stringByReplacingOccurrencesOfString:@"×" withString:@"*"];
 expression = [expression stringByReplacingOccurrencesOfString:@"÷" withString:@"/"];
 expression = [expression stringByReplacingOccurrencesOfString:@"²" withString:@"^2"];
 NSString *variable=@"x";
 double(^blockToReturn)(double x) = nil;
 if ([ProgramBrain string:expression containsString:@"("]) {
 int lengthOfInput = expression.length;
 NSUInteger endLocation = [expression rangeOfString:@")"].location;
 NSUInteger startLocation = [expression rangeOfString:@"("].location+1;
 NSRange letterSearch = NSMakeRange(startLocation, 1);
 int nestedParenthesis = 1;
 while ((letterSearch.location+1)<=lengthOfInput) {
 NSString *letterToCheck = [expression substringWithRange:letterSearch];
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
 
 if (!startLocation) startLocation = [expression rangeOfString:@"("].location+1;
 if (endLocation>100) endLocation = expression.length;
 NSRange rangeOfParenthesis = NSMakeRange(startLocation, (endLocation-startLocation));
 NSString *inParenthesis = [expression substringWithRange:rangeOfParenthesis];
 
 double(^toParenthesis)(double) = ^(double inParenthesis) {
 return inParenthesis;
 };
 
 BOOL specialBeginning = NO;
 
 if (startLocation>=5 && !specialBeginning) {
 NSRange range4before = NSMakeRange((startLocation-5), 4);
 NSString *beforeParenthesis4 = [expression substringWithRange:range4before];
 
 
 if ([beforeParenthesis4 isEqualToString:@"sqrt"]) {
 
 specialBeginning=YES;
 toParenthesis=^(double inParenthesis) {
 if (inParenthesis>=0){
 return sqrt(inParenthesis);
 } else {
 return NIL_VALUE;
 }
 };
 expression = [expression stringByReplacingCharactersInRange:range4before withString:@""];
 rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-4), rangeOfParenthesis.length);
 } else if ([beforeParenthesis4 isEqualToString:@"atan"]) {
 specialBeginning=YES;
 toParenthesis = ^(double inParenthesis) {return atan(inParenthesis);};
 expression = [expression stringByReplacingCharactersInRange:range4before withString:@""];
 rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-4), rangeOfParenthesis.length);
 } else if ([beforeParenthesis4 isEqualToString:@"asin"]) {
 specialBeginning=YES;
 toParenthesis = ^(double inParenthesis) {return asin(inParenthesis);};
 expression = [expression stringByReplacingCharactersInRange:range4before withString:@""];
 rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-4), rangeOfParenthesis.length);
 } else if ([beforeParenthesis4 isEqualToString:@"acos"]) {
 specialBeginning=YES;
 toParenthesis = ^(double inParenthesis) {return acos(inParenthesis);};
 expression = [expression stringByReplacingCharactersInRange:range4before withString:@""];
 rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-4), rangeOfParenthesis.length);
 }
 }
 if (startLocation>=4 && !specialBeginning) {
 NSRange range3before = NSMakeRange((startLocation-4), 3);
 NSString *beforeParenthesis3 = [expression substringWithRange:range3before];
 
 if ([beforeParenthesis3 isEqualToString:@"log"]) {
 
 specialBeginning=YES;
 toParenthesis = ^(double numberInParenthesis) {return log10(numberInParenthesis);};
 expression = [expression stringByReplacingCharactersInRange:range3before withString:@""];
 rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-3), rangeOfParenthesis.length);
 } else if ([beforeParenthesis3 isEqualToString:@"sin"]) {
 specialBeginning=YES;
 toParenthesis = ^(double numberInParenthesis) {return sin(numberInParenthesis);};
 expression = [expression stringByReplacingCharactersInRange:range3before withString:@""];
 rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-3), rangeOfParenthesis.length);
 } else if ([beforeParenthesis3 isEqualToString:@"cos"]) {
 specialBeginning=YES;
 toParenthesis = ^(double numberInParenthesis) {return cos(numberInParenthesis);};
 expression = [expression stringByReplacingCharactersInRange:range3before withString:@""];
 rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-3), rangeOfParenthesis.length);
 } else if ([beforeParenthesis3 isEqualToString:@"tan"]) {
 specialBeginning=YES;
 toParenthesis = ^(double numberInParenthesis) {return tan(numberInParenthesis);};
 expression = [expression stringByReplacingCharactersInRange:range3before withString:@""];
 rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-3), rangeOfParenthesis.length);
 } else if ([beforeParenthesis3 isEqualToString:@"abs"]) {
 specialBeginning=YES;
 toParenthesis = ^(double numberInParenthesis) {return fabs(numberInParenthesis);};
 expression = [expression stringByReplacingCharactersInRange:range3before withString:@""];
 rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-3), rangeOfParenthesis.length);
 } else if ([beforeParenthesis3 isEqualToString:@"int"]) {
 specialBeginning=YES;
 toParenthesis = ^(double numberInParenthesis) {return fabs(numberInParenthesis);};
 expression = [expression stringByReplacingCharactersInRange:range3before withString:@""];
 rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-3), rangeOfParenthesis.length);
 }
 }
 if (startLocation>=3 && !specialBeginning) {
 NSRange range2before = NSMakeRange((startLocation-3), 2);
 NSString *beforeParenthesis2 = [expression substringWithRange:range2before];
 
 if ([beforeParenthesis2 isEqualToString:@"ln"]) {
 
 specialBeginning=YES;
 toParenthesis = ^(double numberInParenthesis) {return log(numberInParenthesis);};
 expression = [expression stringByReplacingCharactersInRange:range2before withString:@""];
 rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-2), rangeOfParenthesis.length);
 }
 }
 if (startLocation>=2 && !specialBeginning) {
 NSRange range1before = NSMakeRange((startLocation-2), 1);
 NSString *beforeParenthesis1 = [expression substringWithRange:range1before];
 
 if ([beforeParenthesis1 intValue]) {
 //specialBeginning=YES;
 toParenthesis = ^(double numberInParenthesis) {return [beforeParenthesis1 intValue]*(numberInParenthesis);};
 expression = [expression stringByReplacingCharactersInRange:range1before withString:@""];
 rangeOfParenthesis = NSMakeRange((rangeOfParenthesis.location-1), rangeOfParenthesis.length);
 }
 }
 
 lengthOfInput=expression.length;
 
 
 
 blockToReturn = ^(double x) {
 double answer=0;
 double(^analyzeParenthesis)(double x) = [ProgramBrain analyzeExpression:inParenthesis];
 double valueInParenthesis = analyzeParenthesis(x);
 double valueOfParenthesis = [ProgramBrain round:toParenthesis(valueInParenthesis) toDecimals:10];
 NSRange rangeOfParenthesisInclusive = NSMakeRange(rangeOfParenthesis.location-1, rangeOfParenthesis.length+2);
 NSString *prefix = nil;
 if (valueOfParenthesis>=0) {
 prefix=@"%@!&";
 } else {
 prefix=@"%@!|";
 }
 valueOfParenthesis=fabs(valueOfParenthesis);
 NSString *expressionWithParenthesis = [expression stringByReplacingOccurrencesOfString:[expression substringWithRange:rangeOfParenthesisInclusive] withString:[prefix stringByAppendingString:[NSString stringWithFormat:@"%g", valueOfParenthesis]]];
 double(^analyzeTotal)(double x) = [ProgramBrain analyzeExpression:expressionWithParenthesis];
 answer = analyzeTotal(x);
 
 if (valueOfParenthesis==NIL_VALUE) answer=NIL_VALUE;
 
 
 
 
 return answer;
 };
 
 } else if ([ProgramBrain string:expression containsString:@"+"]) {
 NSArray *components = [expression componentsSeparatedByString:@"+"];
 blockToReturn = ^(double x) {
 double inProgress=0;
 int blockNumber = components.count;
 for (int n=0; n<blockNumber; n++) {
 double(^analyze)(double x) = [ProgramBrain analyzeExpression:[components objectAtIndex:n]];
 inProgress+=analyze(x);
 }
 return inProgress;
 };
 } else if ([ProgramBrain string:expression containsString:@"-"]) {
 NSArray *components = [expression componentsSeparatedByString:@"-"];
 blockToReturn = ^(double x) {
 double(^analyzeFirst)(double x) = [ProgramBrain analyzeExpression:[components objectAtIndex:0]];
 double inProgress=analyzeFirst(x);
 int blockNumber = components.count;
 for (int n=1; n<blockNumber; n++) {
 double(^analyze)(double x) = [ProgramBrain analyzeExpression:[components objectAtIndex:n]];
 inProgress-=analyze(x);
 }
 return inProgress;
 };
 } else if ([ProgramBrain string:expression containsString:@"*"]) {
 NSArray *components = [expression componentsSeparatedByString:@"*"];
 components=components;
 blockToReturn = ^(double x) {
 double inProgress=1;
 int blockNumber = components.count;
 for (int n=0; n<blockNumber; n++) {
 double(^analyze)(double x) = [ProgramBrain analyzeExpression:[components objectAtIndex:n]];
 inProgress*=analyze(x);
 }
 return inProgress;
 };
 } else if ([ProgramBrain string:expression containsString:@"/"]) {
 NSArray *components = [expression componentsSeparatedByString:@"/"];
 blockToReturn = ^(double x) {
 double(^analyzeFirst)(double x) = [ProgramBrain analyzeExpression:[components objectAtIndex:0]];
 double inProgress=analyzeFirst(x);
 int blockNumber = components.count;
 for (int n=1; n<blockNumber; n++) {
 double(^analyze)(double x) = [ProgramBrain analyzeExpression:[components objectAtIndex:n]];
 double divisor = [ProgramBrain round:analyze(x) toDecimals:4];
 if (divisor<.1) {
 if (divisor>(-.1)) {
 return NIL_VALUE;
 } 
 }
 inProgress/=divisor;
 }
 return inProgress;
 };
 } else if ([ProgramBrain string:expression containsString:@"^"]) {
 NSArray *components = [expression componentsSeparatedByString:@"^];
 blockToReturn = ^(double x) {
 double(^analyzeFirst)(double x) = [ProgramBrain analyzeExpression:[components objectAtIndex:0]];
 double inProgress=analyzeFirst(x);
 double(^analyze)(double x) = [ProgramBrain analyzeExpression:[components objectAtIndex:1]];
 double exponent = analyze(x);
 double test = pow(-10, exponent);
 if (![[NSString stringWithFormat:@"%g", test] doubleValue] && inProgress<0) {
 return NIL_VALUE;
 }
 inProgress=pow(inProgress, exponent);
 return inProgress;
 };
 } else {
 if ([ProgramBrain string:expression containsString:variable]) {
 NSString *doesntHaveMultiply = expression;
 NSString *couldHaveMultiply = [ProgramBrain phantomMultiplicationOf:variable inString:expression];
 if ([couldHaveMultiply isEqualToString:doesntHaveMultiply]) {
 blockToReturn = ^(double x) {
 return x;
 };
 } else {
 blockToReturn = [ProgramBrain analyzeExpression:couldHaveMultiply];
 }
 } else {
 if (expression.length>=5) {
 if ([[expression substringToIndex:4] isEqualToString:@"%@!&"]) {
 blockToReturn = ^(double x) {
 return [[expression substringFromIndex:4] doubleValue];
 };
 } else if ([[expression substringToIndex:4] isEqualToString:@"%@!|"]) {
 blockToReturn = ^(double x) {
 return -1*[[expression substringFromIndex:4] doubleValue];
 };
 } else {
 blockToReturn = ^(double x) {
 double constantAnswer = [ProgramBrain maybeAnalyzeInput:expression];
 return constantAnswer;
 };
 }
 } else {
 blockToReturn = ^(double x) {
 double constantAnswer = [ProgramBrain maybeAnalyzeInput:expression];
 return constantAnswer;
 };
 }
 
 }
 }
 return [[blockToReturn copy] autorelease];
 }
 */
