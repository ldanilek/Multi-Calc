//
//  NumberValue.h
//  Multi-Calc
//
//  Created by Lee Danilek on 5/14/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//
@class NumberAngle;
#import "MCUnit.h"

//http://www.codeproject.com/Articles/432194/How-To-Calculate-the-Chi-Squared-P-Value
//for calculating p from chi squared values
static double igf(double S, double Z)
{
    if(Z < 0.0)
    {
        return 0.0;
    }
    double Sc = (1.0 / S);
    Sc *= pow(Z, S);
    Sc *= exp(-Z);
    
    double Sum = 1.0;
    double Nom = 1.0;
    double Denom = 1.0;
    
    for(int I = 0; I < 200; I++)
    {
        Nom *= Z;
        S++;
        Denom *= S;
        Sum += (Nom / Denom);
    }
    
    return Sum * Sc;
}
static double chisqr(int Dof, double Cv)
{
    if(Cv < 0 || Dof < 1)
    {
        return 0.0;
    }
    double K = ((double)Dof) * 0.5;
    double X = Cv * 0.5;
    if(Dof == 2)
    {
        return exp(-1.0 * X);
    }
    
    double PValue = igf(K, X);
    if(isnan(PValue) || isinf(PValue) || PValue <= 1e-8)
    {
        return 1e-14;
    }
    
    PValue /= tgamma(K);
	
    return (1.0 - PValue);
}

@protocol NumberWrapper <NSObject, NSCoding, NSCopying>

@property (nonatomic, readonly) NSString *display;
- (NSString *)description;//for debugging. this can (and probably should) return display

- (BOOL)isEqual:(id)object;//these must be defined separately
- (NSUInteger)hash;
//to remind you, first do these
- (BOOL)isEqualTo:(id)object;
- (NSUInteger)numberHash;

@end

#import <Foundation/Foundation.h>
#import "DecimalNumber.h"

#define ERROR_INCONSTANT @"Inconstant"
#define ERROR_DIVIDEBYZERO @"Divide By Zero"
#define ERROR_BLANKINPUT @"No Input"
#define ERROR_OVERFLOW @"Overflow"
#define ERROR_COMPLEX @"Complex Error"
#define ERROR_DOMAIN @"Domain Error"
#define ERROR_INVALIDINPUT @"Invalid Input"

#define BACKWARDS_COMPATIBLE_NIL_VALUE 12374218.75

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

@property (strong, nonatomic) MCUnit *units;

+ (NumberValue *)arithmeticMeanOfNumbers:(NumberValue *)numbersToAverage, ... NS_REQUIRES_NIL_TERMINATION;

- (BOOL)isEqualToNumber:(NumberValue *)number;
- (BOOL)looksLikeNumber:(NumberValue *)number; //compares display strings. like approximately equal to method

@property (nonatomic, strong) DecimalNumber *real;
@property (nonatomic, strong) DecimalNumber *imaginary;

@property (nonatomic) double value;//setting these properties is bad because it removes precision of DecimalNumber
@property (nonatomic) double imaginaryPart;

@property (nonatomic, strong) NSString * error;//nil if no error

+ (NumberValue *)zero;
+ (NumberValue *)i;
+ (NumberValue *)one;
+ (NumberValue *)negativeOne;
+ (NumberValue *)two;
+ (NumberValue *)pi;
+ (NumberValue *)e;
+ (NumberValue *)value:(double)value;
+ (NumberValue *)integer:(NSInteger)integer;
+ (NumberValue *)error:(NSString *)error;
+ (NumberValue *)number:(DecimalNumber *)real;
- (id)initWithRadius:(DecimalNumber *)radius angle:(DecimalNumber *)angle;

- (BOOL)isZero;
- (BOOL)nonZero;

- (BOOL)goodNumber;
- (BOOL)goodAndNotBlank;

- (NumberValue *)roundedToZeroIfClose;

//for cis and re^thetai notation
//converted from a+bi
@property (nonatomic,readonly) DecimalNumber *radius;//sqrt(a^2+b^2)
@property (nonatomic, readonly)DecimalNumber *theta;//atan2(b/a)

//none of the following mathematical formulae changes the receiver.
- (NumberValue *)multiplyBy:(NumberValue *)number;
- (NumberValue *)divideBy:(NumberValue *)number;
- (NumberValue *)add:(NumberValue *)number;
- (NumberValue *)subtract:(NumberValue *)number;
- (NumberValue *)toPower:(NumberValue *)number;
- (NumberValue *)toRealPower:(DecimalNumber *)realPower;
- (NumberValue *)toTheIthPower;
- (NumberValue *)eToPower;//exponential function. separate because this can be done much more efficiently (with taylor series instead of multiplication and ratio exponents)
- (NumberValue *)absoluteValue;//guarenteed to only be real. radius is this real component
- (NumberValue *)squareRoot;
- (NumberValue *)square;//complex-friendly
- (NumberValue *)negate;//multiplies by -1
- (NumberValue *)reciprocal;//complex-friendly

- (NumberAngle *)arcsine;
- (NumberAngle *)arccosine;
- (NumberAngle *)arctangent;
- (NumberAngle *)arccosecant;
- (NumberAngle *)arcsecant;
- (NumberAngle *)arccotangent;

- (NumberAngle *)hyperbolicArcsine;
- (NumberAngle *)hyperbolicArccosine;
- (NumberAngle *)hyperbolicArctangent;
- (NumberAngle *)hyperbolicArccosecant;
- (NumberAngle *)hyperbolicArcsecant;
- (NumberAngle *)hyperbolicArccotangent;

//the following methods work fully for complex numbers
- (NumberValue *)logBase:(NumberValue *)base;
- (NumberValue *)logBase10;
//for convenience, these methods have different names
- (NumberValue *)naturalLog;//safe to call from a high order function. does not call other NumberValue functions besides arithmetic
- (NumberValue *)ln;

- (NumberValue *)integer;

- (NumberValue *)averageWithNumber:(NumberValue *)other;

- (NumberValue *)principalRoot:(DecimalNumber *)root;
- (NumberValue *)numberByRotatingAngle:(DecimalNumber *)angle;

@end

//responds to NumberValue methods with default-setting numbervalue (30º is a numbervalue)
@interface NumberAngle : NSObject <NumberWrapper>

- (id)initWithRadians:(NumberValue *)radians; //input must be radians

- (void)moveToQuadrant:(int)quadrant;

- (id)initWithNumberValue:(NumberValue *)value; //input default, radians or degrees. Input will be converted into and stored in radians
- (id)initWithValue:(double)value; //input radians

@property (nonatomic, strong) NumberValue *numberValue;//in radians, setting and retrieving
- (BOOL)good;
@property (nonatomic) double value;// radians retrieving, default setting?
@property (nonatomic, readonly) double radianValue;//in radians, setting and retrieving

+ (NumberAngle *)value:(double)value;
+ (NumberAngle *)error:(NSString *)error;

//all trig functions on angles are full precision and have full complex plane capabilities
- (NumberValue *)sine;
- (NumberValue *)cosine;
- (NumberValue *)tangent;
- (NumberValue *)cosecant;
- (NumberValue *)secant;
- (NumberValue *)cotangent;

- (NumberValue *)hyperbolicSine;
- (NumberValue *)hyperbolicCosine;
- (NumberValue *)hyperbolicTangent;
- (NumberValue *)hyperbolicCosecant;
- (NumberValue *)hyperbolicSecant;
- (NumberValue *)hyperbolicCotangent;

- (NumberValue *)cis;

//between 0 and 2π radians
//a copy
- (NumberAngle *)simplified;

//these constants are static, don't change them
+ (DecimalNumber *)conversionRadiansToDegrees;
+ (DecimalNumber *)conversionDegreesToRadians;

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

//this is a three dimensional vector. The dimensions should not be fixed (n-dimensional).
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
- (NumberVector *)differenceWithVector:(NumberVector *)vector;//does self-vector
- (BOOL)goodAndNotBlank;
- (NumberVector *)crossProduct:(NumberVector *)other;
- (NumberValue *)dotProduct:(NumberVector *)other;
+ (NumberVector *)blankVector;
@property (strong) NSString *name;

@end

@interface NumberMatrix : NSObject <NumberWrapper>

//create an identity matrix with the given size
+ (NumberMatrix *)identityWithSize:(unsigned int)matrixSize;

@property (nonatomic) int columns;
@property (nonatomic) int rows;

//start at 1, 1
- (NumberValue *)valueAtColumn:(int)column row:(int)row;
- (void)setValue:(NumberValue *)value atColumn:(int)column row:(int)row;

@property (nonatomic) NumberValue * topLeft;
@property (nonatomic) NumberValue * topRight;
@property (nonatomic) NumberValue * bottomLeft;
@property (nonatomic) NumberValue * bottomRight;

- (id)initWithColumns:(int)columns rows:(int)rows; //designated initializer. Must use.
- (void)setValues:(NSMutableArray *)values; //input is checked and copied before storage

- (void)appendRow;
- (void)appendColumn;
- (void)deleteRow:(unsigned int)row;
- (void)deleteColumn:(unsigned int)column;

@property (nonatomic, strong) NSString *name;

- (NumberMatrix *)multiplyBy:(NumberMatrix *)matrix;
- (NumberMatrix *)scalarMultiply:(NumberValue *)scalar;
- (NumberMatrix *)addMatrix:(NumberMatrix *)matrix;

- (NumberValue *)determinant;
- (NumberMatrix *)cofactorMatrix;
- (NumberMatrix *)transpose;
- (NumberMatrix *)adjoint;
- (NumberMatrix *)inverse;
- (NumberMatrix *)pseudoInverse;

- (NumberMatrix *)solvedAugmentedMatrix;

//row operations
- (void)multiplyRow:(int)row byScalar:(NumberValue *)scalar;
- (void)multiplyRow:(int)row byScalar:(NumberValue *)scalar thenAddToAndStoreInRow:(int)destinationRow;

@end

//also responds to NSArray methods, which are passed to the NSArray of NumberValues
//also responds to NumberValue methods, which are passed to the list's sum
@interface NumberList : NSObject <NumberWrapper>

- (NumberValue *)valueAtIndex:(unsigned int)index;//starting at 0
- (void)setValue:(NumberValue *)value atIndex:(unsigned int)index;
- (unsigned int)length;
- (void)appendObject;
@property (nonatomic, strong) NSString *name;
- (id)initWithLength:(unsigned int)length;
- (void)deleteIndex:(unsigned int)index;

- (NumberValue *)arithmeticMean;
- (NumberValue *)populationStandardDeviation;
- (NumberValue *)sampleStandardDeviation;
- (NSSet *)modes;
- (NumberValue *)geometricMean;
- (NumberValue *)median;
- (NumberValue *)sum;
- (NumberValue *)harmonicMean;

+ (NumberValue *)sumOfList:(NSArray *)list;
+ (NumberValue *)sampleSSDOfList:(NSArray *)list;
+ (NumberValue *)arithmeticMeanOfList:(NSArray *)list;

@end

//for paired data like (x, y)
//also for chi squared GOF test
@interface NumberDoubleList : NSObject <NumberWrapper>

//designated init is init
- (void)appendObjects;
- (NumberValue *)goodnessOfFit;//returns chi-squared value
- (double)probAssumingNullHypothesisGOF;
- (id)initWithLength:(unsigned int)length;
@property (nonatomic, strong) NSString *name;
- (void)deleteIndex:(unsigned int)index;
@property (nonatomic) unsigned int length;
- (NumberValue *)firstValueAtIndex:(unsigned int)index secondValue:(NumberValue **)second;
- (void)setValues:(NumberValue *)value1 :(NumberValue *)value2 atIndex:(unsigned int)index;

- (NumberValue *)slope;
- (NumberValue *)intercept;
- (NumberValue *)correlation;

@end

@interface NumberNVector : NSObject <NumberWrapper, NSFastEnumeration> //n-dimensional vector

//designated initializer is init
- (id)initWithDimensions:(int)dimensions;//every dimension starts at zero
@property (nonatomic, readonly) int dimensions;//not actually stored
- (NumberValue *)valueAtDimension:(int)dimension;//dimensions start at zero and go to self.dimensions-1
- (void)setValue:(NumberValue *)value atDimension:(int)dimension;

- (NumberNVector *)timesScalar:(NumberValue *)scalar;
- (NumberValue *)dotMultiply:(NumberNVector *)vector;
- (double)simpleDotMultiply:(NumberNVector *)vector;//hopefully improve performance
- (NumberNVector *)minus:(NumberNVector *)vector;
- (NumberNVector *)add:(NumberNVector *)vector;

//inserts a one at index 0
- (void)insertArtificialCoord;

@end

@interface NumberHyperplane : NSObject <NumberWrapper>
//stored as a vector of weights
//can be used to determine a dividing "line" between values
//used primarily as a return value for machine learning algorithms
@property (nonatomic, strong) NumberNVector *model;

//designated init is init

- (NumberValue *)resultForInput:(NumberNVector *)input;
- (void)standardize;//divides each weight by the same number to get the first weight (-threshold) to be 1. Used for comparisons and tests

@end

@interface NumberDataSet : NSObject <NumberWrapper>

@property BOOL binary;

//designated initializer is init
- (void)setResult:(NumberValue *)result forInput:(NumberNVector *)input;
- (NumberMatrix *)XMatrix;//input matrix
- (NumberMatrix *)YMatrix;//result matrix
//n starts at 0
- (NumberValue *)resultForN:(int)n;
- (NumberNVector *)inputForN:(int)n;
- (NumberHyperplane *)linearRegression;
- (NumberHyperplane *)perceptron;
- (NumberHyperplane *)pocket;//best of perceptron
- (NumberHyperplane *)smartPerceptron;//uses linear regression to get starting point of perceptron
- (double)inSampleError:(NumberHyperplane *)hypothesis;
- (int)indexOfMisclassifiedPoint:(NumberHyperplane *)h;

@end
