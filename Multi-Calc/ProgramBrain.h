//
//  ProgramBrain.h
//  Programs
//
//  Created by Lee Danilek on 8/6/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "MultiCalcProtocol.h"
#define NIL_VALUE 12374218.75

typedef enum {
    BaseSwitch,//convert to binary, then back to letters
    Wrap,//wrap around stick, read down
} CodeType;

typedef struct {
    double x;
    double y;
} Cartesian;

typedef struct {
    double theta;
    double r;
}Polar;

@interface ProgramBrain : NSObject

@property (weak) id <ProgramBrainDelegateProtocol> delegate;

+ (int)occurancesOfString:(NSString *)subString inString:(NSString *)superString;
+ (NSString *)decodeCode:(NSString *)code withCodeType:(CodeType)type variation:(int)variation;
+ (NSString *)codeClearText:(NSString *)clearText withCodeType:(CodeType)type variation:(int)variation;
+ (NSString *)letter:(int)letterIndex;
+ (NSString *)randomString;
+ (BOOL)isOdd:(double)integer;
+ (Cartesian)cartesianCoordinateFromPolarCoordinate:(Polar)polar;
+ (int)factorial:(int)factorial;
+ (void)sendMessage:(NSString *)message;
//+ (double(^)(double x))analyzeExpression:(NSString *)expression;//uses blocks heavily
+ (double)analyzeFunction:(NSString *)function withVariable:(NSString *)variable ofValue:(double)value;
+ (NSString *)letterBefore:(NSString *)sub inString:(NSString *)superString;
+ (BOOL)stringIsntOperation:(NSString *)string;
+ (double)analyzeVariableSetter:(NSString *)setter;
//+ (double)analyzePossibleEquation:(NSString *)equation;
+ (double)maybeAnalyzeInput:(NSString *)input;
+ (double)round:(double)toRound toDecimals:(int)decimalPlaces;
+ (double)analyzeCoordinateX:(NSString *)coordinate;
+ (double)analyzeCoordinateY:(NSString *)coordinate;
+ (double)analyzeCoordinateZ:(NSString *)coordinate;
+ (NSString *)analyzeOutput:(double)output;
+ (double)analyzeInput:(NSString *)input;
+ (double)analyzeAngle:(NSString *)angleString outputDefault:(BOOL)outputShouldBeDefault;//returns radians, default input degrees
+ (double)analyzeConvert:(NSString *)convertString;
+ (BOOL)string:(NSString *)superString containsString:(NSString *)subString;
+ (NSMutableArray *)factor:(int)multiple;
+ (NSMutableArray *)commonFactorsOf:(int)one andOf:(int)two;
+ (NSString *)phantomMultiplicationOf:(NSString *)subString inString:(NSString *)superString;
+ (int)randomBetweenMin:(int)min andMax:(int)max;
+ (NSString *)enumerateThroughAlphabetWithBlock:(BOOL (^)(NSString *character))block;
+ (BOOL)isPoint:(CGPoint)unknownPoint withinRadius:(double)radius ofPoint:(CGPoint)center;
+ (NSString *)value:(NSString *)value convertBase:(int)base toBase:(int)newBase;
+ (double)absoluteValue:(double)number;
+ (double)leastInteger:(double)number;

@end
