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

- (BOOL)autoCalculate {
    return self.onlyOneInput;
}

#pragma mark - Methods to use in subclasses

- (NumberValue)analyzeExpressionInput:(unsigned int)inputIndex {
    NSString *input = [self.inputs objectAtIndex:inputIndex];
    NumberValue analyzed = [input analyzeExpression];
    return analyzed;
}

- (NumberValue)analyzeAngleInput:(unsigned int)inputIndex {
    NSString *input = [self.inputs objectAtIndex:inputIndex];
    NumberValue analyzed = [input analyzeAngle];
    return analyzed;
}

- (ThreeD)analyzeCoordinateInput:(unsigned int)inputIndex {
    NSString *input = [self.inputs objectAtIndex:inputIndex];
    ThreeD coord = [input analyzePoint];
    return coord;
}

#define IPAD_Y_INITIAL 15
#define IPAD_Y_INCREMENT 65
#define IPHONE_Y_INITIAL 5
#define IPHONE_Y_INCREMENT 34
#define IPAD_HEIGHT 45
#define IPHONE_HEIGHT 31

#define INPUT_X 10

#define IPHONE_CONVERT_PORTRAIT_INPUT_WIDTH 200
#define IPHONE_CONVERT_LANDSCAPE_INPUT_WIDTH 300

#define IPAD_CONVERT_PORTRAIT_INPUT_WIDTH 500
#define IPAD_CONVERT_LANDSCAPE_INPUT_WIDTH 650

#define IPHONE_PORTRAIT_INPUT_WIDTH 100
#define IPHONE_LANDSCAPE_INPUT_WIDTH 150

#define IPHONE_PORTRAIT_OUTPUTTITLE_OFFSET 7
#define IPHONE_LANDSCAPE_OUTPUTTITLE_OFFSET 10

#define IPAD_PORTRAIT_OUTPUTTITLE_OFFSET 10
#define IPAD_LANDSCAPE_OUTPUTTITLE_OFFSET 12

#define IPAD_PORTRAIT_OUTPUTTITLE_WIDTH 70
#define IPAD_LANDSCAPE_OUTPUTTITLE_WIDTH 70

#define IPHONE_PORTRAIT_OUTPUTTITLE_WIDTH 70
#define IPHONE_LANDSCAPE_OUTPUTTITLE_WIDTH 70

#define IPAD_PORTRAIT_INPUT_WIDTH 300
#define IPAD_LANDSCAPE_INPUT_WIDTH 300

#define IPHONE_PORTRAIT_OUTPUT_WIDTH 100
#define IPHONE_LANDSCAPE_OUTPUT_WIDTH 150

#define IPAD_PORTRAIT_OUTPUT_WIDTH 250
#define IPAD_LANDSCAPE_OUTPUT_WIDTH 300

#define CONVERT_TITLE_OFFSET 10
#define CONVERT_TITLE_FROM_SIDE 10

//evenly spaced vertically
//fixed height
- (CGRect)fullScreenRect {
    return [[UIScreen mainScreen] bounds];
}
- (CGRect)frameForType:(ProgramViewType)type 
                 index:(unsigned int)index 
                  iPad:(BOOL)iPad //bigger
   orientationPortrait:(BOOL)portrait //not stretched
               convert:(BOOL)convert{//centered
    CGRect final=CGRectZero;
    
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
        case ProgramViewTypeInput:
            final.origin.x=INPUT_X;
            if (convert) {
                if (iPad) {
                    if (portrait) {
                        final.size.width = IPAD_CONVERT_PORTRAIT_INPUT_WIDTH;
                    } else {
                        final.size.width = IPAD_CONVERT_LANDSCAPE_INPUT_WIDTH;
                    }
                } else {
                    if (portrait) {
                        final.size.width = IPHONE_CONVERT_PORTRAIT_INPUT_WIDTH;
                    } else {
                        final.size.width = IPHONE_CONVERT_LANDSCAPE_INPUT_WIDTH;
                    }
                }
            } else {
                if (iPad) {
                    if (portrait) {
                        final.size.width = IPAD_PORTRAIT_INPUT_WIDTH;
                    } else {
                        final.size.width = IPAD_LANDSCAPE_INPUT_WIDTH;
                    }
                } else {
                    if (portrait) {
                        final.size.width = IPHONE_PORTRAIT_INPUT_WIDTH;
                    } else {
                        final.size.width = IPHONE_LANDSCAPE_INPUT_WIDTH;
                    }
                }
            }
            break;
            
        case ProgramViewTypeOutputTitle:
            if (convert) {//won't appear
                if (iPad) {
                    if (portrait) {
                        final.origin.x=INPUT_X+IPAD_CONVERT_PORTRAIT_INPUT_WIDTH+CONVERT_TITLE_OFFSET;
                        
                    } else {
                        final.origin.x=INPUT_X+IPAD_CONVERT_LANDSCAPE_INPUT_WIDTH + CONVERT_TITLE_OFFSET;
                    }
                } else {
                    if (portrait) {
                        final.origin.x=INPUT_X+IPHONE_CONVERT_PORTRAIT_INPUT_WIDTH+CONVERT_TITLE_OFFSET;
                    } else {
                        final.origin.x=INPUT_X+IPHONE_CONVERT_LANDSCAPE_INPUT_WIDTH+CONVERT_TITLE_OFFSET;
                    }
                }
                final.size.width=screenWidth-final.origin.x;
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
            
        case ProgramViewTypeOutput:
            if (convert) {
                return CGRectZero;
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
            return CGRectZero;
            break;
    }
    return final;
}

- (void)vibrate
{
    AudioServicesPlaySystemSound (kSystemSoundID_Vibrate);
}

- (void)playSound
{
    SystemSoundID alertSound;
    NSString *soundFilePath = [[NSBundle mainBundle] pathForResource:@"Basso" ofType:@"aiff"];
    NSURL *soundFileURL = [NSURL URLWithString:soundFilePath];  
    AudioServicesCreateSystemSoundID ((__bridge CFURLRef)soundFileURL, &alertSound);
    AudioServicesPlayAlertSound(alertSound);
    AudioServicesDisposeSystemSoundID(alertSound);
}
@synthesize formula=_formula;
@synthesize name=_name;
@synthesize inputs=_inputs;
@synthesize outputs=_outputs;
@synthesize outputTitles=_outputTitles;
@synthesize inputTitles=_inputTitles;

- (BOOL)onlyOneInput {
    return NO;
}

- (NSArray *)quikComputingValues {
    NSMutableArray *mutableComputingValues = [[NSMutableArray alloc] initWithCapacity:self.inputs.count+self.outputs.count];
    NSArray *arrayOfOutputedValues = self.outputs;
    if (self.onlyOneInput) {
        arrayOfOutputedValues=self.inputs;
    }
    for (int outputIndex=0; outputIndex<arrayOfOutputedValues.count; outputIndex++) {
        NSString *outputStringToAdd = [arrayOfOutputedValues objectAtIndex:outputIndex];
        if (outputIndex<self.outputTitles.count) {
            outputStringToAdd=[NSString stringWithFormat:@"%@: %@",[self.outputTitles objectAtIndex:outputIndex], outputStringToAdd];
        }
        [mutableComputingValues addObject:outputStringToAdd];
    }
    if (!self.onlyOneInput) {
        for (int inputIndex=0; inputIndex<self.inputs.count; inputIndex++) {
            NSString *inputStringToAdd=[self.inputs objectAtIndex:inputIndex];
            if (inputIndex<self.inputTitles.count) {
                inputStringToAdd=[NSString stringWithFormat:@"%@: %@",[self.inputTitles objectAtIndex:inputIndex], inputStringToAdd];
            }
            [mutableComputingValues addObject:inputStringToAdd];
        }
    }
    return [mutableComputingValues copy];
}

- (NSArray *)inputs {//override to provide default inputs
    if (!_inputs) {
        NSMutableArray *inputsMutable = [[NSMutableArray alloc] initWithCapacity:self.inputTitles.count];
        for (int n=0; n<self.inputTitles.count; n++) {
            [inputsMutable addObject:@""];
        }
        _inputs=[inputsMutable copy];
    }
    return _inputs;
}

- (NSArray *)outputs {
    BOOL converting=NO;
    if ([self respondsToSelector:@selector(onlyOneInput)]) {
        converting=self.onlyOneInput;
    }
    if (!_outputs||converting) {
        NSString *outputLabel=@"0";
        if (converting) {
            outputLabel=@"";
        }
        NSMutableArray *mutableOutputs = [[NSMutableArray alloc] initWithCapacity:self.outputTitles.count];
        for (int n=0; n<self.outputTitles.count; n++) {
            [mutableOutputs addObject:outputLabel];
        }
        _outputs=[mutableOutputs copy];
    }
    return _outputs;
}

- (void)compute {
    //Must Override!
}

- (NSString *)description {
    return [NSString stringWithFormat:@"Program Brain %@ (%@) with inputs %@ and outputs %@", self.name, self.formula, self.inputs, self.outputs];
}

#pragma mark - Computation methods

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
        int decimalValue = [letter valueOfCharacter];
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
                NSString *randomLetter = [NSString letter:random];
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
        int indexCodedLetter = [letter valueOfLetter];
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
        NSString *decodedLetter;// = letter;
        if (![letter containsString:@"*"]) {
            if ([clearText containsString:letter]) {
                int index = [[ProgramBrain value:letter convertBase:variation toBase:10] intValue];
                decodedLetter = [NSString letter:index];
                
                int indexOfLetter = [clearText rangeOfString:letter].location;
                NSString *before = [clearText substringToIndex:indexOfLetter];
                NSString *after = [clearText substringFromIndex:indexOfLetter+letter.length];
                int spacesBefore = [before occurancesOfString:@" "];
                while ((spacesBefore<n)) {
                    indexOfLetter = [after rangeOfString:letter].location+indexOfLetter+1;
                    before = [clearText substringToIndex:indexOfLetter];
                    after = [clearText substringFromIndex:indexOfLetter+letter.length];
                    spacesBefore = [before occurancesOfString:@" "];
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

+ (NSString *)value:(NSString *)value convertBase:(int)base toBase:(int)newBase
{
    if (newBase==1) return @"";
    double inDecimal = 0;
    //!convert to Decimal
    double startingPlaceValue = 1;
    if ([value containsString:@"."]) {
        int decimalPlaces = [value substringFromIndex:[value rangeOfString:@"."].location+1].length;
        startingPlaceValue = 1/pow(base, decimalPlaces);
        value = [value stringByReplacingOccurrencesOfString:@"." withString:@""];
    }
    double placeValue = startingPlaceValue;
    NSArray *values = [NSString numbersAndAlphabetValues];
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
        inDecimal -= toSubtract;
        
        if (firstPlaceValueFound) [stringAnswer appendString:[values objectAtIndex:fullTimesItGoesIntoDecimal]];
        //}
        thePlaceValue /= newBase;
    }
    
    //!convert to New Base From Decimal
    NSString *answer = [stringAnswer copy];
    return answer;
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

+ (double)round:(double)toRound toDecimals:(int)decimalPlaces//!Does work with Scientific Notation! Not with imaginary!
{
    NSString *string = [NSString stringWithFormat:@"%g", toRound];
    if ([string containsString:@"e"]) {//scientific notation
        return toRound;
    }
    if ([string containsString:@"."]) {
        int index = [string rangeOfString:@"."].location+1;
        int indexOfEnd = index+decimalPlaces;
        if (indexOfEnd>string.length) indexOfEnd=string.length;
        string = [string substringToIndex:indexOfEnd];
    }
    return [string doubleValue];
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

+ (Vector)sumOfVector1:(Vector)vector1 andVector2:(Vector)vector2 {
    return VectorWithComponents(Add(vector1.deltaX, vector2.deltaX), Add(vector1.deltaY, vector2.deltaY), Add(vector1.deltaZ, vector2.deltaZ));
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

- (NSArray *)equationsForGraphing {
    return nil;
}

@end