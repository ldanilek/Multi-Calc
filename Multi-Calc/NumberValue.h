//
//  NumberValue.h
//  Multi-Calc
//
//  Created by Lee Danilek on 5/14/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//
@class NumberAngle;

#import <Foundation/Foundation.h>
#import "MultiCalcProtocol.h"

#define NIL_VALUE 12374218.75
/*
typedef enum {
    BlankInput,
    DivideByZero,
    Overflow,
    ComplexError,//squareroot of imaginary, trig function of imaginary
    DomainError,
    NoError,
    InvalidInput,
} ErrorType;
*/
typedef enum {
    NumberTypePlain,
    NumberTypeAngle,
    NumberTypeCoordinate,
    NumberTypeVector,
    NumberTypeMatrix
} NumberType;

@interface NumberValue : NSObject

@property (nonatomic, strong) NSDecimalNumber *real;
@property (nonatomic, strong) NSDecimalNumber *imaginary;

@property (nonatomic) double value;//setting these properties is bad because it removes precision of NSDecimalNumber
@property (nonatomic) double imaginaryPart;

@property (nonatomic, strong) NSString * error;//nil if no error, empty string if blank error

+ (NumberValue *)value:(double)value;
+ (NumberValue *)error:(NSString *)error;
+ (NumberValue *)number:(NSDecimalNumber *)real;

- (BOOL)goodNumber;
- (BOOL)goodAndNotBlank;

@property (nonatomic,readonly) NSDecimalNumber *r;
@property (nonatomic, readonly)NSDecimalNumber *theta;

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

- (NumberValue *)factorial;

- (NSString *)display;

- (NumberValue *)averageWithNumber:(NumberValue *)other;

@end

@interface NumberAngle : NSObject

- (id)initWithNumberValue:(NumberValue *)value;
- (id)initWithValue:(double)value;

@property (nonatomic, strong) NumberValue *numberValue;
- (BOOL)good;
@property (nonatomic) double value;
- (NumberValue *)sine;
- (NumberValue *)cosine;
- (NSString *)display;

+ (NumberAngle *)value:(double)value;
+ (NumberAngle *)error:(NSString *)error;
   
- (NumberValue *)sine;
- (NumberValue *)cosine;
- (NumberValue *)tangent;
- (NumberValue *)cosecant;
- (NumberValue *)secant;
- (NumberValue *)cotangent;

@end

@class NumberVector;

@interface NumberCoordinate : NSObject

@property (nonatomic) int dimensions;
@property (nonatomic, strong) NumberValue *x;
@property (nonatomic, strong) NumberValue *y;
@property (nonatomic, strong) NumberValue *z;
- (BOOL)good;
- (BOOL)goodAndNotBlank;
- (id)initWithX:(NumberValue *)x y:(NumberValue *)y z:(NumberValue *)z;
- (NSString *)display;
- (NumberVector *)vectorToPoint:(NumberCoordinate *)point;
- (NumberValue *)distanceToPoint:(NumberCoordinate *)point;
+ (NumberCoordinate *)blankCoordinate;
- (NumberCoordinate *)midpointWithPoint:(NumberCoordinate *)point;
- (NumberCoordinate *)reflectOverPoint:(NumberCoordinate *)reflectionPoint;
- (NumberCoordinate *)rotateRadians:(double)radians;

@end

@interface NumberPolarCoordinate : NSObject

@property (nonatomic, strong) NumberValue *r;
@property (nonatomic, strong) NumberAngle *theta;

@end

@interface NumberVector : NSObject//same storage as number coordinate

@property (nonatomic) int dimensions;
@property (nonatomic, strong) NumberValue *x;
@property (nonatomic, strong) NumberValue *y;
@property (nonatomic, strong) NumberValue *z;
- (id)initWithX:(NumberValue *)x y:(NumberValue *)y z:(NumberValue *)z;
- (BOOL)good;
- (NSString *)display;
- (NumberAngle *)angleWithVector:(NumberVector *)vector;
- (NumberVector *)sumWithVector:(NumberVector *)vector;
- (NumberValue *)magnitude;
- (NumberAngle *)direction;
- (BOOL)goodAndNotBlank;
- (NumberVector *)crossProduct:(NumberVector *)other;
- (NumberValue *)dotProduct:(NumberVector *)other;
+ (NumberVector *)blankVector;

@end

@interface NumberMatrix : NSObject

@property (nonatomic) int columns;
@property (nonatomic) int rows;
@property (nonatomic, readonly) BOOL square;
- (NumberValue *)valueAtColumn:(int)column row:(int)row;
- (void)setValue:(NumberValue *)value atColumn:(int)column row:(int)row;
@property (nonatomic)double topLeft;
@property (nonatomic)double topRight;
@property (nonatomic)double bottomLeft;
@property (nonatomic)double bottomRight;
- (id)initWithColumns:(int)columns rows:(int)rows;
- (NumberValue *)determinant;//not completely done

@end

