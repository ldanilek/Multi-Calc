//
//  ProgramBrain.m
//  Programs
//
//  Created by Lee Danilek on 8/6/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "ProgramBrain.h"
#import "NSString+ConvenienceString.h"
#import "NSString+MathematicAnalyzation.h"
#import "CalculatorBrain.h"
@implementation ProgramBrain

- (BOOL)autoCalculate {
    return self.onlyOneInput;
}

- (BOOL)graph {
    return NO;
}

#pragma mark - Methods to use in subclasses

- (NumberValue *)analyzeExpressionInput:(unsigned int)inputIndex {
    NSString *input = [self.inputs objectAtIndex:inputIndex];
    NumberValue *analyzed = [input analyzeExpression];
    return analyzed;
}

- (NumberAngle *)analyzeAngleInput:(unsigned int)inputIndex {
    NSString *input = [self.inputs objectAtIndex:inputIndex];
    NumberAngle *analyzed = [input analyzeAngle];
    return analyzed;
}

- (NumberCoordinate *)analyzeCoordinateInput:(unsigned int)inputIndex {
    NSString *input = [self.inputs objectAtIndex:inputIndex];
    NumberCoordinate * coord = [input analyzePoint];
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

#define IPAD_PORTRAIT_INPUT_WIDTH 300
#define IPAD_LANDSCAPE_INPUT_WIDTH 300

#define IPHONE_PORTRAIT_OUTPUT_WIDTH 200
#define IPHONE_LANDSCAPE_OUTPUT_WIDTH 250

#define IPAD_PORTRAIT_OUTPUT_WIDTH 500
#define IPAD_LANDSCAPE_OUTPUT_WIDTH 600

#define CONVERT_TITLE_OFFSET 10
#define CONVERT_TITLE_FROM_SIDE 10

//evenly spaced vertically
//fixed height
#ifndef MULTICALC_MAC
- (CGRect)fullScreenRect {
    return [[UIScreen mainScreen] bounds];
}
#else
- (CGRect)fullScreenRect {
    return CGRectMake(0,0,10,10);
}
#endif

- (BOOL)customLayout {
    return self.onlyOneInput;
}

- (CGRect)frameForType:(ProgramViewType)type 
                 index:(unsigned int)index 
                  iPad:(BOOL)iPad //bigger
   orientationPortrait:(BOOL)portrait {//not stretched
    BOOL convert = self.onlyOneInput;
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
            if (convert) {//appear on the right
                if (iPad) {
                    if (portrait) {
                        final.origin.x=INPUT_X+IPAD_CONVERT_PORTRAIT_INPUT_WIDTH+CONVERT_TITLE_OFFSET;
                        
                    } else {
                        final.origin.x=INPUT_X+IPAD_CONVERT_LANDSCAPE_INPUT_WIDTH + CONVERT_TITLE_OFFSET;
                    }
                } else {//phone
                    if (portrait) {
                        final.origin.x=INPUT_X+IPHONE_CONVERT_PORTRAIT_INPUT_WIDTH+CONVERT_TITLE_OFFSET;
                    } else {
                        final.origin.x=INPUT_X+IPHONE_CONVERT_LANDSCAPE_INPUT_WIDTH+CONVERT_TITLE_OFFSET;
                    }
                }
                final.size.width=screenWidth-final.origin.x;
            } else { //not convert
                if (iPad) {
                    final.origin.x=0;
                    if (portrait) {
                        final.size.width=screenWidth-IPAD_PORTRAIT_OUTPUT_WIDTH;
                    } else {
                        final.size.width=screenWidth-IPAD_LANDSCAPE_OUTPUT_WIDTH;
                    }
                } else {
                    if (portrait) {
                        final.size.width=screenWidth-IPHONE_PORTRAIT_OUTPUT_WIDTH;
                    } else {
                        final.size.width=screenWidth-IPHONE_LANDSCAPE_OUTPUT_WIDTH;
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
                        final.origin.x= screenWidth-IPAD_PORTRAIT_OUTPUT_WIDTH+10;
                        final.size.width=IPAD_PORTRAIT_OUTPUT_WIDTH;
                    } else {
                        final.origin.x = screenWidth-IPAD_LANDSCAPE_OUTPUT_WIDTH+10;
                        final.size.width=IPAD_LANDSCAPE_OUTPUT_WIDTH;
                    }
                } else {
                    if (portrait) {
                        final.origin.x= screenWidth-IPHONE_PORTRAIT_OUTPUT_WIDTH+10;
                        final.size.width=IPHONE_PORTRAIT_OUTPUT_WIDTH;
                    } else {
                        final.origin.x = screenWidth-IPHONE_LANDSCAPE_OUTPUT_WIDTH+10;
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

- (void)playSound
{
#ifndef MULTICALC_MAC
    SystemSoundID alertSound;
    NSString *soundFilePath = [[NSBundle mainBundle] pathForResource:@"Basso" ofType:@"aiff"];
    NSURL *soundFileURL = [NSURL URLWithString:soundFilePath];  
    AudioServicesCreateSystemSoundID ((__bridge CFURLRef)soundFileURL, &alertSound);
    AudioServicesPlayAlertSound(alertSound);
    AudioServicesDisposeSystemSoundID(alertSound);
#endif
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

- (NSArray *)quikComputingTitles {
    NSMutableArray *mutableComputingValues = [[NSMutableArray alloc] initWithCapacity:self.inputTitles.count+self.outputTitles.count];
    if (!self.onlyOneInput) {
        for (NSString *outputTitle in self.outputTitles) {
            [mutableComputingValues addObject:outputTitle];
        }
    }
    for (NSString *inputTitle in self.inputTitles) {
        [mutableComputingValues addObject:inputTitle];
    }
    return [mutableComputingValues copy];
}

- (NSArray *)quikComputingValues {
    NSMutableArray *mutableComputingValues = [[NSMutableArray alloc] initWithCapacity:self.inputs.count+self.inputs.count];
    if (!self.onlyOneInput) {
        for (NSString *output in self.outputs) {
            [mutableComputingValues addObject:output];
        }
    }
    for (NSString *input in self.inputs) {
        [mutableComputingValues addObject:input];
    }
    return [mutableComputingValues copy];
}

- (NSString *)uniqueIdentifier {//use this to identify each program uniquely
    return NSStringFromClass([self class]);
}

- (NSArray *)inputs {//override to provide default inputs
    if (!_inputs) {
        NSArray *storedInputs = [[NSUserDefaults standardUserDefaults] objectForKey:self.uniqueIdentifier];
        if (storedInputs && storedInputs.count==self.inputTitles.count) {
            _inputs = storedInputs;
            //don't compute, because might crash, and will certainly hold up thread
            //[self compute];
        } else {
            NSMutableArray *inputsMutable = [[NSMutableArray alloc] initWithCapacity:self.inputTitles.count];
            for (int n=0; n<self.inputTitles.count; n++) {
                [inputsMutable addObject:@""];
            }
            _inputs=[inputsMutable copy];
        }
        
    }
    return _inputs;
}

- (void)setOutputs:(NSArray *)outputs {
    if (self.onlyOneInput) {
        self.inputs=outputs;
    } else {
        _outputs=outputs;
    }
}

- (NSArray *)outputs {
    BOOL converting=self.onlyOneInput;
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
    [NSException raise:@"ProgramBrain does not now how to compute" format:@"Computation requires an implementation of abstract class ProgramBrain"];
}

- (void)compute:(MCCancel *)cancel {//if this is not implemented in subclass, call compute instead
    [self compute];
}

- (void)slowCompute {
    //don't do anything
}

- (void)slowCompute:(MCCancel *)cancel {
    [self slowCompute];
}

- (NSString *)description {
    return [NSString stringWithFormat:@"Program Brain %@ (%@) with inputs %@ and outputs %@", self.name, self.formula, self.inputs, self.outputs];
}

#pragma mark - Computation methods
+ (Cartesian)cartesianCoordinateFromPolarCoordinate:(Polar)polar
{
    Cartesian cartesianCoordinate;
    cartesianCoordinate.x = 0;
    cartesianCoordinate.y = 0;
    double sineTheta = sin(polar.theta);
    double cosineTheta = cos(polar.theta);
    //sine(theta)= y/r cosine(theta)=x/r
    cartesianCoordinate.y=sineTheta*polar.r;
    cartesianCoordinate.x=cosineTheta*polar.r;
    
    return cartesianCoordinate;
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
        int index = (int)[string rangeOfString:@"."].location+1;
        int indexOfEnd = index+decimalPlaces;
        if (indexOfEnd>string.length) indexOfEnd=(int)string.length;
        string = [string substringToIndex:indexOfEnd];
    }
    return (double)[string doubleValue];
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

+ (NSArray *)randomlyOrderedNumbersBetweenMin:(int)min andMax:(int)max {
    int range = max-min+1;
    NSMutableArray *mutableNumbers = [NSMutableArray arrayWithCapacity:range];
    while ([mutableNumbers count]<range) { //not full
        int random = [self randomBetweenMin:min andMax:max];
        NSNumber *randomNumber = [NSNumber numberWithInt:random];
        if (![mutableNumbers containsObject:randomNumber]) {
            [mutableNumbers addObject:randomNumber];
        }
    }
    return [mutableNumbers copy];
}

- (NSArray *)equationsForGraphing {
    return nil;
}

- (void)storeValues {
    [[NSUserDefaults standardUserDefaults] setObject:self.inputs forKey:self.uniqueIdentifier];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

@end