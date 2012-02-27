//
//  ProgramBrain.h
//  Programs
//
//  Created by Lee Danilek on 8/6/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "MultiCalcProtocol.h"
#import "NSString+ConvenienceString.h"
#import "NSString+MathematicAnalyzation.h"

#define TOTALPROCESSESCOUNTKEY @"This is a total program Process count key"
#define TOTALPROGRAMPROCESSES @"This is a notification with a dictionary with TOTALPROCESSCOUNT key"
#define STARTINGPROCESS @"Notification to say that this program is starting a new process"
#define NEWPROCESSKEY @"Key for current (new)process"

static NumberValue DotProduct(Vector u, Vector v) {
    return Add(Add(Multiply(u.deltaX,v.deltaX),Multiply(u.deltaY,v.deltaY)),Multiply(u.deltaZ,v.deltaZ));
}

static Vector CrossProduct(Vector u, Vector v) {
    NumberValue icoefficient = Subtract(Multiply(u.deltaY,v.deltaZ),Multiply(u.deltaZ,v.deltaY));
    NumberValue jcoefficient = Subtract(Multiply(u.deltaX, v.deltaZ), Multiply(u.deltaZ, v.deltaX));
    jcoefficient.value*=-1;
    jcoefficient.imaginaryPart*=-1;
    NumberValue kcoefficient = Subtract(Multiply(u.deltaX, v.deltaY), Multiply(u.deltaY, v.deltaX));
    return VectorWithComponents(icoefficient, jcoefficient, kcoefficient);
}

static Vector VectorFromAToB(ThreeD a, ThreeD b) {
    return VectorWithComponents(Subtract(b.x,a.x), Subtract(b.y,a.y), Subtract(b.z,a.z));
}

static int factorial(unsigned int n) 
{
    if (n <= 1) 
        return 1;
    else
        return n * factorial(n-1);
}

typedef enum{
    input,
    inputTitle,
    output,
    outputTitle,
}ProgramViewType;

@interface ProgramBrain : NSObject

@property (weak) id <MathematicAnalyzationDelegate> delegate;
- (CGRect)frameForType:(ProgramViewType)type index:(unsigned int)index iPad:(BOOL)iPad orientationPortrait:(BOOL)portrait convert:(BOOL)convert;

- (void)totalProcessCount:(int)processes;
- (void)startingProcess:(int)processNumber;
//+ (NSString *)replacementForValue:(NumberValue)number delegate:(id <ProgramBrainDelegateProtocol>)delegate;
+ (NumberValue)angleBetweenVector1:(Vector)vector1 andVector:(Vector)vector2;
+ (Vector)sumOfVector1:(Vector)vector1 andVector2:(Vector)vector2;
//+ (NSString *)displayOfVector:(Vector)vector delegate:(id <ProgramBrainDelegateProtocol>)delegate;
+ (NumberValue)magnitudeOfVector:(Vector)vector;
//+ (NSString *)displayForValue:(NumberValue)number delegate:(id <ProgramBrainDelegateProtocol>)delegate;
+ (NumberValue)directionOfVector:(Vector)vector;
//+ (Vector)analyzeVector:(NSString *)vector delegate:(id <ProgramBrainDelegateProtocol>)delegate;
//+ (ThreeD)analyzeCoordinate:(NSString *)coordinate delegate:(id <ProgramBrainDelegateProtocol>)delegate;
//+ (double)maybeAnalyzeFunction:(NSString *)input radians:(BOOL)radians;
//+ (NSString *)replacementFor:(double)toReplace;
//+ (BOOL)containLetters:(NSString *)input;
//+ (double)analyzeFunction:(NSString *)input radians:(BOOL)radians;
+ (NSString *)decodeCode:(NSString *)code withCodeType:(CodeType)type variation:(int)variation;
+ (NSString *)codeClearText:(NSString *)clearText withCodeType:(CodeType)type variation:(int)variation;
+ (BOOL)isOdd:(double)integer;
//+ (BOOL)isOdd:(double)integer;
+ (Cartesian)cartesianCoordinateFromPolarCoordinate:(Polar)polar;
//+ (int)factorial:(int)factorial;
//+ (BOOL)justDouble:(NSString *)string;
//+ (NumberValue)numberAbsoluteValue:(NumberValue)number;
//+ (double)analyzeFunction:(NSString *)function withVariable:(NSString *)variable ofValue:(double)value radians:(BOOL)radians;
//+ (NumberValue)analyzeVariableSetter:(NSString *)setter delegate:(id <ProgramBrainDelegateProtocol>)delegate;
//+ (double)analyzePossibleEquation:(NSString *)equation;
//+ (NumberValue)maybeAnalyzeInput:(NSString *)input delegate:(id <ProgramBrainDelegateProtocol>)delegate;
+ (double)round:(double)toRound toDecimals:(int)decimalPlaces;
//+ (NumberValue)analyzeCoordinateX:(NSString *)coordinate delegate:(id <ProgramBrainDelegateProtocol>)delegate;
//+ (NumberValue)analyzeCoordinateY:(NSString *)coordinate delegate:(id <ProgramBrainDelegateProtocol>)delegate;
//+ (NumberValue)analyzeCoordinateZ:(NSString *)coordinate delegate:(id <ProgramBrainDelegateProtocol>)delegate;
//+ (NSString *)analyzeOutput:(double)output;
//+ (NumberValue)analyzeInput:(NSString *)input delegate:(id <ProgramBrainDelegateProtocol>)delegate;
//+ (NumberValue)analyzeAngle:(NSString *)angleString outputDefault:(BOOL)outputShouldBeDefault delegate:(id <ProgramBrainDelegateProtocol>)delegate;//returns radians, default input degrees
//+ (double)analyzeFunctionAngle:(double)angle radians:(BOOL)radians;//returns radians
//+ (NumberValue)analyzeConvert:(NSString *)convertString delegate:(id <ProgramBrainDelegateProtocol>)delegate;
+ (NSMutableArray *)factor:(int)multiple;
+ (NSMutableArray *)commonFactorsOf:(int)one andOf:(int)two;
//+ (NSString *)phantomMultiplicationOf:(NSString *)subString inString:(NSString *)superString;
+ (int)randomBetweenMin:(int)min andMax:(int)max;
//+ (NSString *)enumerateThroughAlphabetWithBlock:(BOOL (^)(NSString *character))block;
//+ (BOOL)isPoint:(CGPoint)unknownPoint withinRadius:(double)radius ofPoint:(CGPoint)center;
+ (NSString *)value:(NSString *)value convertBase:(int)base toBase:(int)newBase;
//+ (double)absoluteValue:(double)number;
//+ (double)leastInteger:(double)number;

@end
