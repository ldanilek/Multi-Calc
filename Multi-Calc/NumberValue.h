//
//  NumberValue.h
//  Multi-Calc
//
//  Created by Lee Danilek on 5/14/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//
@class NumberAngle;

@protocol NumberWrapper <NSObject, NSCoding>

@property (nonatomic, readonly) NSString *display;

@end

#import <Foundation/Foundation.h>
#import "MultiCalcProtocol.h"

#import "DecimalNumber.h"

#define ERROR_INCONSTANT @"Inconstant"
#define ERROR_DIVIDEBYZERO @"Divide By Zero"
#define ERROR_BLANKINPUT @"No Input"
#define ERROR_OVERFLOW @"Overflow"
#define ERROR_COMPLEX @"Complex Error"
#define ERROR_DOMAIN @"Domain Error"
#define ERROR_INVALIDINPUT @"Invalid Input"



#define NIL_VALUE 12374218.75
/*
typedef enum {
    NumberTypePlain,
    NumberTypeAngle,
    NumberTypeCoordinate,
    NumberTypeVector,
    NumberTypeMatrix
} NumberType;
*/
@interface NumberValue : NSObject <NumberWrapper, NSCoding, NSCopying>

+ (NumberValue *)arithmeticMeanOfNumbers:(NumberValue *)numbersToAverage, ... NS_REQUIRES_NIL_TERMINATION;

- (BOOL)isEqualToNumber:(NumberValue *)number;

@property (nonatomic, strong) DecimalNumber *real;
@property (nonatomic, strong) DecimalNumber *imaginary;

@property (nonatomic) double value;//setting these properties is bad because it removes precision of DecimalNumber
@property (nonatomic) double imaginaryPart;

@property (nonatomic, strong) NSString * error;//nil if no error

+ (NumberValue *)zero;
+ (NumberValue *)one;
+ (NumberValue *)two;
+ (NumberValue *)pi;
+ (NumberValue *)value:(double)value;
+ (NumberValue *)integer:(NSInteger)integer;
+ (NumberValue *)error:(NSString *)error;
+ (NumberValue *)number:(DecimalNumber *)real;
- (id)initWithRadius:(DecimalNumber *)radius angle:(DecimalNumber *)angle;

- (BOOL)isZero;

- (BOOL)goodNumber;
- (BOOL)goodAndNotBlank;

//for cis and re^thetai notation
@property (nonatomic,readonly) DecimalNumber *radius;
@property (nonatomic, readonly)DecimalNumber *theta;

- (NumberValue *)multiplyBy:(NumberValue *)number;
- (NumberValue *)divideBy:(NumberValue *)number;
- (NumberValue *)add:(NumberValue *)number;
- (NumberValue *)subtract:(NumberValue *)number;
- (NumberValue *)toPower:(NumberValue *)number;
- (NumberValue *)absoluteValue;
- (NumberValue *)squareRoot;
- (NumberValue *)square;

- (NumberAngle *)arcsine;
- (NumberAngle *)arccosine;
- (NumberAngle *)arctangent;
- (NumberAngle *)arccosecant;
- (NumberAngle *)arcsecant;
- (NumberAngle *)arccotangent;

- (NumberValue *)integer;
- (NumberValue *)logBase10;
- (NumberValue *)logNatural;

- (NumberValue *)averageWithNumber:(NumberValue *)other;

- (NumberValue *)principalRoot:(DecimalNumber *)root;
- (NumberValue *)numberByRotatingAngle:(DecimalNumber *)angle;

@end

@interface NumberAngle : NSObject <NumberWrapper>

- (id)initWithRadians:(NumberValue *)radians;

- (void)moveToQuadrant:(int)quadrant;

- (id)initWithNumberValue:(NumberValue *)value;
- (id)initWithValue:(double)value;

@property (nonatomic, strong) NumberValue *numberValue;//in radians, setting and retrieving
- (BOOL)good;
@property (nonatomic) double value;//determined by radians setting
@property (nonatomic, readonly) double radianValue;//in radians, setting and retrieving

+ (NumberAngle *)value:(double)value;
+ (NumberAngle *)error:(NSString *)error;
   
- (NumberValue *)sine;
- (NumberValue *)cosine;
- (NumberValue *)tangent;
- (NumberValue *)cosecant;
- (NumberValue *)secant;
- (NumberValue *)cotangent;

- (NumberValue *)cis;

@end

@class NumberVector;

@interface NumberCoordinate : NSObject <NumberWrapper>

@property (nonatomic) int dimensions;
@property (nonatomic, strong) NumberValue *x;
@property (nonatomic, strong) NumberValue *y;
@property (nonatomic, strong) NumberValue *z;
- (BOOL)good;
- (BOOL)goodAndNotBlank;
- (id)initWithX:(NumberValue *)x y:(NumberValue *)y z:(NumberValue *)z;
- (id)initWithX:(double)x y:(double)y;
- (NumberVector *)vectorToPoint:(NumberCoordinate *)point;
- (NumberValue *)distanceToPoint:(NumberCoordinate *)point;
+ (NumberCoordinate *)blankCoordinate;
- (NumberCoordinate *)midpointWithPoint:(NumberCoordinate *)point;
- (NumberCoordinate *)reflectOverPoint:(NumberCoordinate *)reflectionPoint;
- (NumberCoordinate *)rotateRadians:(double)radians;

@end

@interface NumberPolarCoordinate : NSObject <NumberWrapper>

@property (nonatomic, strong) NumberValue *r;
@property (nonatomic, strong) NumberAngle *theta;

@end

@interface NumberVector : NSObject <NumberWrapper>//same storage as number coordinate

@property (nonatomic) int dimensions;
@property (nonatomic, strong) NumberValue *x;
@property (nonatomic, strong) NumberValue *y;
@property (nonatomic, strong) NumberValue *z;
@property (nonatomic) NumberAngle *azimuth;
@property (nonatomic) NumberAngle *elevation;
@property (nonatomic) NumberValue *magnitude;
- (id)initWithX:(NumberValue *)x y:(NumberValue *)y z:(NumberValue *)z;
- (BOOL)good;
- (NumberAngle *)angleWithVector:(NumberVector *)vector;
- (NumberVector *)sumWithVector:(NumberVector *)vector;
- (NumberVector *)differenceWithVector:(NumberVector *)vector;
- (BOOL)goodAndNotBlank;
- (NumberVector *)crossProduct:(NumberVector *)other;
- (NumberValue *)dotProduct:(NumberVector *)other;
+ (NumberVector *)blankVector;
@property (strong) NSString *name;

@end

@interface NumberMatrix : NSObject <NumberWrapper>

@property (nonatomic) int columns;
@property (nonatomic) int rows;
- (NumberValue *)valueAtColumn:(int)column row:(int)row;
- (void)setValue:(NumberValue *)value atColumn:(int)column row:(int)row;
@property (nonatomic) NumberValue * topLeft;
@property (nonatomic) NumberValue * topRight;
@property (nonatomic) NumberValue * bottomLeft;
@property (nonatomic) NumberValue * bottomRight;
- (id)initWithColumns:(int)columns rows:(int)rows;
- (NumberValue *)determinant;//not completely done
- (void)appendRow;
- (void)appendColumn;
- (void)deleteRow:(unsigned int)row;
- (void)deleteColumn:(unsigned int)column;

@property (nonatomic, strong) NSString *name;

- (NumberMatrix *)multiplyBy:(NumberMatrix *)matrix;
- (NumberMatrix *)scalarMultiply:(NumberValue *)scalar;
- (NumberMatrix *)addMatrix:(NumberMatrix *)matrix;

@end

@interface NumberList : NSObject <NumberWrapper>

- (NumberValue *)valueAtIndex:(unsigned int)index;//starting at 0
- (void)setValue:(NumberValue *)value atIndex:(unsigned int)index;
- (unsigned int)length;
- (void)appendObject;
@property (nonatomic, strong) NSString *name;
- (id)initWithLength:(unsigned int)length;
- (void)deleteIndex:(unsigned int)index;

- (NumberValue *)mean;
- (NumberValue *)populationStandardDeviation;
- (NumberValue *)sampleStandardDeviation;
- (NSSet *)modes;
- (NumberValue *)geometricMean;
- (NumberValue *)median;

@end
