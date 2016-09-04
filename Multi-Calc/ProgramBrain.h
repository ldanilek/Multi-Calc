//
//  ProgramBrain.h
//  Programs
//
//  Created by Lee Danilek on 8/6/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <AudioToolbox/AudioToolbox.h>
#import "MultiCalcProtocol.h"
#import "NSString+ConvenienceString.h"
#import "NSString+MathematicAnalyzation.h"
#import "MathExpressionProtocol.h"
@class MCCancel;

#ifdef MULTICALC_MAC
#define UIColor NSColor
#define colorWithRed colorWithCalibratedRed
#endif

typedef enum{
    ProgramViewTypeInput,
    ProgramViewTypeOutput,
    ProgramViewTypeOutputTitle,
}ProgramViewType;

@interface ProgramBrain : NSObject // Abstract, do not create instance, only subclasses

- (NSArray *)equationsForGraphing;
- (CGRect)frameForType:(ProgramViewType)type index:(unsigned int)index iPad:(BOOL)iPad orientationPortrait:(BOOL)portrait;
@property (nonatomic, readonly) BOOL customLayout; // includes brains with custom layouts AND conversions

- (void)playSound;

+ (BOOL)isOdd:(double)integer;
//+ (Cartesian)cartesianCoordinateFromPolarCoordinate:(Polar)polar;
+ (double)round:(double)toRound toDecimals:(int)decimalPlaces;
+ (int)randomBetweenMin:(int)min andMax:(int)max;
+ (NSArray *)randomlyOrderedNumbersBetweenMin:(int)min andMax:(int)max;
@property (nonatomic, readonly) BOOL autoCalculate;

@property (retain, nonatomic) NSArray *inputs;//strings
@property (retain, nonatomic) NSArray *outputs;//strings
@property (nonatomic, strong, readonly) NSArray *inputTitles;
@property (nonatomic, strong, readonly) NSArray *outputTitles;
@property (retain, nonatomic, readonly) NSString *formula;
@property (retain, nonatomic, readonly) NSString *name;//Must be short (navigation controller). must be unique.
@property (retain, nonatomic, readonly) NSArray *quikComputingValues;
@property (strong, nonatomic, readonly) NSArray *quikComputingTitles;
@property (nonatomic, readonly) BOOL onlyOneInput;

- (void)storeValues;

- (void)compute;
- (void)compute:(MCCancel *)cancel;
- (void)slowCompute;
- (void)slowCompute:(MCCancel *)cancel;

- (BOOL)graph;

//to be used by subclasses only
- (NumberValue *)analyzeExpressionInput:(unsigned int)inputIndex;
- (NumberValue *)analyzeAngleInput:(unsigned int)inputIndex;
- (NumberCoordinate *)analyzeCoordinateInput:(unsigned int)inputIndex;

@end
