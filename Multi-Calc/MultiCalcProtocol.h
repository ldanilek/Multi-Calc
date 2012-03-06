//
//  MultiCalcProtocol.h
//  Multi-Calc
//
//  Created by Lee Danilek on 1/25/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "NSString+ConvenienceString.h"

#pragma mark Utility methods

#define DIVIDEBYZEROERROR @"Divide By Zero"
#define BLANKINPUTERROR @"No Input"
#define OVERFLOWERROR @"Overflow"
#define COMPLEXERROR @"Complex Error"
#define DOMAINERROR @"Domain Error"
#define INVALIDINPUT @"Invalid Input"

#define THETA @"θ"

#define NIL_VALUE 12374218.75

@class Setting;

typedef enum {
    YesNO,
    Number
} EdittingType;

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
    double topLeft;
    double topRight;
    double bottomLeft;
    double bottomRight;
}Matrix22;

typedef struct {
    double value;
    double imaginaryPart;
    UnitType unit;
    ErrorType error;
} NumberValue;

static NumberValue value(double value) {
    NumberValue number;
    number.value=value;
    number.imaginaryPart=0;
    number.unit=Double;
    number.error=NoError;
    return number;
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

static double Round(double number, int decimals) {
    NSString *string = [NSString stringWithFormat:@"%g", number];
    if ([string containsString:@"e"]) {//scientific notation
        return number;
    }
    if ([string containsString:@"."]) {
        int index = [string rangeOfString:@"."].location+1;
        int indexOfEnd = index+decimals;
        if (indexOfEnd>string.length) indexOfEnd=string.length;
        string = [string substringToIndex:indexOfEnd];
    }
    return [string doubleValue];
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

typedef enum {
    BaseSwitch,//convert to binary, then back to letters
    Wrap,//wrap around stick, read down
} CodeType;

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

typedef struct {
    double theta;
    double r;
}Polar;

static BOOL JustNumber(NumberValue number) {
    if (number.unit==Double) {
        return YES;
    }
    if (number.unit==Int) {
        return YES;
    }
    return NO;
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

static BOOL nonBlankGoodCoordinate(ThreeD coord) {
    return nonBlankGoodValue(coord.x)&&nonBlankGoodValue(coord.y);
}

#define NEGATIVE @"@%!"
/*
@protocol SplitViewBarButtonItemPresenterProtocol <NSObject>

@property (nonatomic, strong) UIBarButtonItem *splitViewBarButtonItem;

@end
 */
#pragma mark - Protocols -
@protocol CalculatorAppDelegate;
@protocol MenuProtocol;

@protocol ProgramBrainProtocol <NSObject>

@required
@property (retain, nonatomic) NSArray *inputs;//strings
@property (retain, nonatomic) NSArray *outputs;//strings
@property (nonatomic, strong, readonly) NSArray *inputTitles;
@property (nonatomic, strong, readonly) NSArray *outputTitles;
@property (retain, nonatomic, readonly) NSString *formula;
@property (retain, nonatomic, readonly) NSString *name;//Must be short (navigation controller)

- (void)compute;


@optional
@property (readonly, nonatomic) BOOL onlyOneInput;//only in convert
@property (retain, nonatomic) UIView *customView;
- (NSArray *)inputBoxes;
- (NSArray *)outputBoxes;
- (NSArray *)inputTitleBoxes;
- (NSArray *)outputTitleBoxes;

@end

@protocol HelpDelegateProtocol <NSObject>

- (void)dismissModalViewControllerAnimated:(BOOL)animated;

@property (weak) id <MenuProtocol> delegate;

@end

typedef enum {
    GraphingCalculatorTypeDefault,
    GraphingCalculatorTypeYEquals,
    GraphingCalculatorTypeGraph,
    GraphingCalculatorTypeList,
    GraphingCalculatorTypeTable
} GraphingCalculatorType;

@protocol MenuProtocol <NSObject>

- (NumberValue)variable:(NSString *)variable;
- (BOOL)supportsBlocks;
@property (weak, nonatomic) id <CalculatorAppDelegate> delegate;
- (void)setStarterVariables;
- (void)resetAllSettings;
- (void)messUpStuff;
- (void)setVariable:(NSString *)variable toValue:(NumberValue)value;
- (double)valueForSettingTitle:(NSString *)settingTitle;
- (void)playSound;
- (void)dismissModalViewControllerAnimated:(BOOL)animated;


@end

@protocol GrapherProtocol <NSObject>

@property (nonatomic) GraphingCalculatorType type;

@end
@protocol MathematicAnalyzationDelegate;
@protocol GraphEquationsDelegate <NSObject>

- (double)function:(int)function forX:(double)x;
- (void)computeFunction:(int)function starting:(double)min ending:(double)max step:(double)xStep;
- (id)functionValues:(int)function;
@property (retain, nonatomic) NSMutableArray *parametricValues;
@property (retain, nonatomic) NSMutableArray *functionValues;//only function, not para or polar
@property (retain, nonatomic) NSMutableArray *polarValues;
- (void)functionIsMissing:(int)function xValue:(double)x;
@property (weak) id <MathematicAnalyzationDelegate> delegate;

@end

@protocol CalculatorViewControllerDelegateProtocol <NSObject>

- (double)valueForSettingTitle:(NSString *)settingTitle;
- (void)setVariable:(NSString *)variable toValue:(NumberValue)value;
- (NumberValue)variable:(NSString *)variable;
- (void)dismissModalViewControllerAnimated:(BOOL)animated;
- (BOOL)supportsBlocks;
- (NSDictionary *)hiddenConstants;
- (void)playSound;
- (void)playGoodSound;

@end

@class EditVariablesController;

@protocol EditVariableDelegateProtocol <NSObject>

- (void)editVariableController:(EditVariablesController *)evc changedVariable:(NSString *)variable toVariable:(NSString *)newVariable andValue:(NumberValue)value toValue:(NumberValue)newValue;

@end

@protocol MathematicAnalyzationDelegate <NSObject>

@property (weak, nonatomic) id <CalculatorAppDelegate> delegate;
- (void)setVariable:(NSString *)variable toValue:(NumberValue)value;
- (double)valueForSettingTitle:(NSString *)settingTitle;
- (NumberValue)variable:(NSString *)variable;
- (NSDictionary *)constants;
- (NSDictionary *)hiddenConstants;
- (void)setStarterVariables;
- (void)resetAllSettings;
- (void)messUpStuff;
@property (retain, nonatomic) NSDictionary *variables;
- (void)setSetting:(Setting *)setting;
- (Setting *)settingForTitle:(NSString *)title;

@end

@protocol DurationConvertDelegateProtocol <NSObject>

- (NSArray *)password;

@end

@protocol VariablesDelegateProtocol <NSObject>

- (NumberValue)variable:(NSString *)variable;
- (void)deleteVariable:(NSString *)variable;
@property (retain, nonatomic) NSDictionary *variables;
- (NSDictionary *)constants;
- (NSDictionary *)hiddenConstants;
- (NSArray *)password;

@end

@protocol VariablesProtocol <NSObject>

@property (weak) id <VariablesDelegateProtocol> delegate;

@end

@protocol BasicCalculatorDelegateProtocol <NSObject>

- (void)setVariable:(NSString *)variable toValue:(NumberValue)value;
- (NumberValue)variable:(NSString *)variable;
- (void)dismissModalViewControllerAnimated:(BOOL)animated;
- (BOOL)supportsBlocks;

@end


@protocol MultiCalcProtocol <NSObject>



@end

@protocol CalculatorViewControllerDelegate <NSObject>

- (void)sendMessage:(NSArray *)message;

@end

@protocol CalculatorAppDelegate <NSObject>

- (void)sendMessage:(NSString *)message;

@property (weak) UIViewController  <CalculatorViewControllerDelegate> *currentViewController;

- (void)helpViewController:(UIViewController *)controller;

@end
