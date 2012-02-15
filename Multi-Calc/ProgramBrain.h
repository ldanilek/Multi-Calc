//
//  ProgramBrain.h
//  Programs
//
//  Created by Lee Danilek on 8/6/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "MultiCalcProtocol.h"

typedef enum{
    input,
    inputTitle,
    output,
    outputTitle,
}ProgramViewType;

@interface ProgramBrain : NSObject

@property (weak) id <ProgramBrainDelegateProtocol> delegate;
- (CGRect)frameForType:(ProgramViewType)type index:(unsigned int)index iPad:(BOOL)iPad orientationPortrait:(BOOL)portrait convert:(BOOL)convert;

+ (NSString *)displayOfVector:(Vector)vector;
+ (double)magnitudeOfVector:(Vector)vector;
+ (NSString *)displayForValue:(NumberValue)number delegate:(id <ProgramBrainDelegateProtocol>)delegate;
+ (NumberValue)directionOfVector:(Vector)vector;
+ (Vector)analyzeVector:(NSString *)vector delegate:(id <ProgramBrainDelegateProtocol>)delegate;
+ (ThreeD)analyzeCoordinate:(NSString *)coordinate delegate:(id <ProgramBrainDelegateProtocol>)delegate;
+ (double)maybeAnalyzeFunction:(NSString *)input radians:(BOOL)radians;
+ (NSString *)replacementFor:(double)toReplace;
+ (BOOL)containLetters:(NSString *)input;
+ (double)analyzeFunction:(NSString *)input radians:(BOOL)radians;
+ (int)occurancesOfString:(NSString *)subString inString:(NSString *)superString;
+ (NSString *)decodeCode:(NSString *)code withCodeType:(CodeType)type variation:(int)variation;
+ (NSString *)codeClearText:(NSString *)clearText withCodeType:(CodeType)type variation:(int)variation;
+ (NSString *)letter:(int)letterIndex;
+ (NSString *)randomString;
+ (BOOL)isOdd:(double)integer;
+ (Cartesian)cartesianCoordinateFromPolarCoordinate:(Polar)polar;
+ (int)factorial:(int)factorial;
+ (void)sendMessage:(NSString *)message;
+ (BOOL)justDouble:(NSString *)string;
//+ (double(^)(double x))analyzeExpression:(NSString *)expression;//uses blocks heavily
+ (double)analyzeFunction:(NSString *)function withVariable:(NSString *)variable ofValue:(double)value radians:(BOOL)radians;
+ (NSString *)letterBefore:(NSString *)sub inString:(NSString *)superString;
+ (BOOL)stringIsntOperation:(NSString *)string;
+ (double)analyzeVariableSetter:(NSString *)setter delegate:(id <ProgramBrainDelegateProtocol>)delegate;
//+ (double)analyzePossibleEquation:(NSString *)equation;
+ (double)maybeAnalyzeInput:(NSString *)input delegate:(id <ProgramBrainDelegateProtocol>)delegate;
+ (double)round:(double)toRound toDecimals:(int)decimalPlaces;
+ (double)analyzeCoordinateX:(NSString *)coordinate delegate:(id <ProgramBrainDelegateProtocol>)delegate;
+ (double)analyzeCoordinateY:(NSString *)coordinate delegate:(id <ProgramBrainDelegateProtocol>)delegate;
+ (double)analyzeCoordinateZ:(NSString *)coordinate delegate:(id <ProgramBrainDelegateProtocol>)delegate;
+ (NSString *)analyzeOutput:(double)output;
+ (double)analyzeInput:(NSString *)input delegate:(id <ProgramBrainDelegateProtocol>)delegate;
+ (double)analyzeAngle:(NSString *)angleString outputDefault:(BOOL)outputShouldBeDefault delegate:(id <ProgramBrainDelegateProtocol>)delegate;//returns radians, default input degrees
+ (double)analyzeFunctionAngle:(double)angle radians:(BOOL)radians;//returns radians
+ (double)analyzeConvert:(NSString *)convertString delegate:(id <ProgramBrainDelegateProtocol>)delegate;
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
