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

//#define GRAPHNOTIFICATION @"Graph a given equation"
//#define GRAPHEQUATIONKEY @"Key for an equation in a graph notification"

//#define TOTALPROCESSESCOUNTKEY @"This is a total program Process count key"
//#define TOTALPROGRAMPROCESSES @"This is a notification with a dictionary with TOTALPROCESSCOUNT key"
//#define STARTINGPROCESS @"Notification to say that this program is starting a new process"
//#define NEWPROCESSKEY @"Key for current (new)process"

static NumberValue DotProduct(Vector u, Vector v) {
    NumberValue answer =Add(Add(Multiply(u.deltaX,v.deltaX),Multiply(u.deltaY,v.deltaY)),Multiply(u.deltaZ,v.deltaZ));
    answer.error=NoError;
    answer.unit=Number;
    return answer;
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
    ProgramViewTypeInput,
    ProgramViewTypeOutput,
    ProgramViewTypeOutputTitle,
}ProgramViewType;

@interface ProgramBrain : NSObject <ProgramBrainProtocol>// Abstract, do not create instance, only subclasses

- (NSArray *)equationsForGraphing;
- (CGRect)frameForType:(ProgramViewType)type index:(unsigned int)index iPad:(BOOL)iPad orientationPortrait:(BOOL)portrait convert:(BOOL)convert;

- (void)vibrate;
- (void)playSound;
+ (NumberValue)angleBetweenVector1:(Vector)vector1 andVector:(Vector)vector2;
+ (Vector)sumOfVector1:(Vector)vector1 andVector2:(Vector)vector2;
+ (NumberValue)magnitudeOfVector:(Vector)vector;
+ (NumberValue)directionOfVector:(Vector)vector;
+ (NSString *)decodeCode:(NSString *)code withCodeType:(CodeType)type variation:(int)variation;
+ (NSString *)codeClearText:(NSString *)clearText withCodeType:(CodeType)type variation:(int)variation;
+ (BOOL)isOdd:(double)integer;
+ (Cartesian)cartesianCoordinateFromPolarCoordinate:(Polar)polar;
+ (double)round:(double)toRound toDecimals:(int)decimalPlaces;
+ (NSMutableArray *)factor:(int)multiple;
+ (NSMutableArray *)commonFactorsOf:(int)one andOf:(int)two;
+ (int)randomBetweenMin:(int)min andMax:(int)max;
+ (NSString *)value:(NSString *)value convertBase:(int)base toBase:(int)newBase;
@property (nonatomic, readonly) BOOL autoCalculate;

//to be used by subclasses only
- (NumberValue)analyzeExpressionInput:(unsigned int)inputIndex;
- (NumberValue)analyzeAngleInput:(unsigned int)inputIndex;
- (ThreeD)analyzeCoordinateInput:(unsigned int)inputIndex;

@end
