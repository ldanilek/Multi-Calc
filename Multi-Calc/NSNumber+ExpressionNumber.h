//
//  NSNumber+ExpressionNumber.h
//  Multi-Calc
//
//  Created by Lee Danilek on 5/10/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

typedef enum {
    BlankInput,
    DivideByZero,
    Overflow,
    ComplexError,//squareroot of imaginary, trig function of imaginary
    DomainError,
    NoError,
    InvalidInput,
} ErrorType;

typedef enum {
    Double,
    Int,
    Radian,
    Degree,
    Dollars,
} UnitType;

typedef struct {
    double value;
    double imaginaryPart;
    UnitType unit;
    ErrorType error;
} NumberValue;

#import <Foundation/Foundation.h>

@protocol MathExpressionProtocol <NSObject>

@property (nonatomic, readonly) NSSet *factors;
@property (nonatomic, readonly) NSString *display;
- (id <MathExpressionProtocol>)reciprocal;
- (id <MathExpressionProtocol>)copy;
- (BOOL)isConstant;//varible not included
- (id <MathExpressionProtocol>)factorOut:(id)factor;
- (BOOL)isSquare;
- (id <MathExpressionProtocol>)square;
- (id <MathExpressionProtocol>)squareRoot;
- (BOOL)isEqualTo:(id <MathExpressionProtocol>)expression;
- (id <MathExpressionProtocol>)copy;
- (id <MathExpressionProtocol>)negative;
- (id <MathExpressionProtocol>)simplified;
- (NumberValue)numberValue;

@end

@interface NSNumber (ExpressionNumber) <MathExpressionProtocol>

@property (nonatomic) BOOL imaginary;
+ (NSNumber *)imaginaryNumberWithDouble:(double)value;
+ (NSNumber *)one;
+ (NSNumber *)zero;
+ (NSNumber *)i;
+ (NSNumber *)negativeOne;

@end

#define NIL_VALUE 12374218.75

typedef struct {
    double topLeft;
    double topRight;
    double bottomLeft;
    double bottomRight;
} Matrix22;

static NumberValue value(double value) {
    NumberValue number;
    number.value=value;
    number.imaginaryPart=0;
    number.unit=Double;
    number.error=NoError;
    return number;
}

static BOOL JustNumber(NumberValue number) {
    if (number.unit==Double) {
        return YES;
    }
    if (number.unit==Int) {
        return YES;
    }
    return NO;
}

static NumberValue error(ErrorType error) {
    NumberValue number;
    if (error!=BlankInput){
        number=value(NIL_VALUE);
    } else {
        number=value(0);
    }
    number.error=error;
    return number;
}

static BOOL GoodValue(NumberValue value) {
    if (value.error==BlankInput) {
        return YES;
    }
    if (value.value==NIL_VALUE) {
        return NO;
    }
    if (value.error!=NoError) {
        return NO;
    }
    return YES;
}

static NumberValue BasicOperation(NumberValue num1, NumberValue num2) {
    NumberValue number;
    number.value=0;
    number.imaginaryPart=0;
    if (!GoodValue(num1)){
        number.error=num1.error;
    } else if (!GoodValue(num2)) {
        number.error=num2.error;
    } else {
        number.error=NoError;
    }
    if (num1.error==BlankInput) {
        number.error=BlankInput;
    } else if (num2.error==BlankInput) {
        number.error=BlankInput;
    }
    if (!JustNumber(num1)) {
        number.unit=num1.unit;
    } else if (!JustNumber(num2)) {
        number.unit=num2.unit;
    } else {
        number.unit=Double;
    }
    return number;
}

static NumberValue Multiply(NumberValue num1, NumberValue num2) {
    NumberValue number=BasicOperation(num1, num2);
    number.value=num1.value*num2.value-(num1.imaginaryPart*num2.imaginaryPart);
    number.imaginaryPart=num1.value*num2.imaginaryPart+num1.imaginaryPart*num2.value;
    return number;
}

static NumberValue AbsoluteValue(NumberValue number) {
    return value(sqrt(number.imaginaryPart*number.imaginaryPart+number.value*number.value));
}

static NumberValue Divide(NumberValue num1, NumberValue num2) {
    NumberValue number=BasicOperation(num1, num2);
    NumberValue complexConjugate=num2;
    complexConjugate.imaginaryPart*=-1;
    NumberValue numerator=Multiply(num1, complexConjugate);
    double denominator=Multiply(num2, complexConjugate).value;
    if (!denominator) {
        return error(DivideByZero);
    }
    number.value=numerator.value/denominator;
    number.imaginaryPart=numerator.imaginaryPart/denominator;
    /*if (num2.imaginaryPart) {
     num2.imaginaryPart*=-1;
     NumberValue numerator=Multiply(num1, num2);
     double denominator=num2.value*num2.value+num2.imaginaryPart*num2.imaginaryPart;
     if (!denominator) {
     return error(DivideByZero);
     }
     number.value=numerator.value/denominator;
     number.imaginaryPart=numerator.imaginaryPart/denominator;
     } else {
     if (!num2.value) {
     return error(DivideByZero);
     }
     number.value=num1.value/num2.value;
     number.imaginaryPart=num1.imaginaryPart/num2.value;
     }*/
    return number;
}

static NumberValue Add(NumberValue num1, NumberValue num2) {
    NumberValue number=BasicOperation(num1, num2);
    number.value=num1.value+num2.value;
    number.imaginaryPart=num1.imaginaryPart+num2.imaginaryPart;
    return number;
}

static NumberValue Subtract(NumberValue num1, NumberValue num2) {
    NumberValue number=BasicOperation(num1, num2);
    number.value=num1.value-num2.value;
    number.imaginaryPart=num1.imaginaryPart-num2.imaginaryPart;
    return number;
}

static NumberValue SquareRoot(NumberValue squared) {
    NumberValue number=value(0);
    number.unit=squared.unit;
    number.error=squared.error;
    if (squared.imaginaryPart) {
        return error(ComplexError);
    } else {
        if (squared.value<0) {
            number.imaginaryPart=sqrt(-1*squared.value);
        } else if (squared.value>0) {
            number.value=sqrt(squared.value);
        }
    }
    return number;
}

static NumberValue Power(NumberValue base, NumberValue exponent) {
    NumberValue initialDecimal = base;
    if (exponent.imaginaryPart) {
        return error(ComplexError);
    }
    if (exponent.value==floor(exponent.value)) {
        if (exponent.value<0) {
            exponent.value*=-1;
            base=Divide(value(1),base);
        }
        if (exponent.value==0) {
            return value(1);
        }
        for (int n=2; n<=exponent.value; n++) {
            base=Multiply(base, initialDecimal);
        }
    } else {
        double test = pow(base.value, exponent.value);
        //double otherTest = pow(-10,(1/3));//return 1
        if (![[NSString stringWithFormat:@"%g", test] doubleValue] && base.value<0) {
            return error(ComplexError);
        }
        base.value = pow(base.value,exponent.value);
    }
    return base;
}

static BOOL nonBlankGoodValue(NumberValue value) {
    if (value.error!=NoError) {
        return NO;
    } else {
        return YES;
    }
}

typedef struct {
    double x;
    double y;
} Cartesian;

typedef struct {
    NumberValue x;
    NumberValue y;
    NumberValue z;
} ThreeD;

static BOOL GoodCoordinate(ThreeD coord) {
    return GoodValue(coord.x)&&GoodValue(coord.y)&&GoodValue(coord.z);
}

static ThreeD ThreeDCoordinate(NumberValue x, NumberValue y, NumberValue z) {
    ThreeD coord;
    coord.x=x;
    coord.y=y;
    coord.z=z;
    return coord;
}

typedef struct {
    NumberValue deltaX;
    NumberValue deltaY;
    NumberValue deltaZ;
} Vector;

static Vector VectorWithComponents(NumberValue deltax, NumberValue deltay, NumberValue deltaz) {
    Vector vect;
    vect.deltaX=deltax;
    vect.deltaY=deltay;
    vect.deltaZ=deltaz;
    return vect;
}

static BOOL GoodVector(Vector vect) {
    return GoodValue(vect.deltaX)&&GoodValue(vect.deltaY)&&GoodValue(vect.deltaZ);
}

static BOOL nonBlankGoodCoordinate(ThreeD coord) {
    return nonBlankGoodValue(coord.x)&&nonBlankGoodValue(coord.y);
}

typedef struct {
    double theta;
    double r;
} Polar;