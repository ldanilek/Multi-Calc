//
//  MultiCalcProtocol.h
//  Multi-Calc
//
//  Created by Lee Danilek on 1/25/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import <Foundation/Foundation.h>

@class Setting;
@protocol ProgramBrainDelegateProtocol;

typedef enum {
    YesNO,
    Number
} EdittingType;

typedef enum {
    DivideByZero,
    Overflow,
    NoError,
} ErrorType;

typedef enum {
    Double,
    Int,
    Radian,
    Degree,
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

typedef enum {
    BaseSwitch,//convert to binary, then back to letters
    Wrap,//wrap around stick, read down
} CodeType;

typedef struct {
    double x;
    double y;
} Cartesian;

typedef struct {
    double x;
    double y;
    double z;
} ThreeD;

typedef struct {
    double deltaX;
    double deltaY;
    double deltaZ;
} Vector;

static Vector VectorWithComponents(double x, double y, double z) {
    Vector vect;
    vect.deltaX=x;
    vect.deltaY=y;
    vect.deltaZ=z;
    return vect;
}

static double DotProduct(Vector u, Vector v) {
    return u.deltaX*v.deltaX + u.deltaY*v.deltaY + u.deltaZ*v.deltaZ;
}

static Vector CrossProduct(Vector u, Vector v) {
    double icoefficient = u.deltaY*v.deltaZ - u.deltaZ*v.deltaY;
    double jcoefficient = -1*(u.deltaX*v.deltaZ - u.deltaZ*v.deltaX);
    double kcoefficient = u.deltaX*v.deltaY - u.deltaY*v.deltaX;
    return VectorWithComponents(icoefficient, jcoefficient, kcoefficient);
}

static Vector VectorFromAToB(ThreeD a, ThreeD b) {
    return VectorWithComponents(b.x-a.x, b.y-a.y, b.z-a.z);
}

static ThreeD ThreeDCoordinate(double x, double y, double z) {
    ThreeD coord;
    coord.x=x;
    coord.y=y;
    coord.z=z;
    return coord;
}

typedef struct {
    double theta;
    double r;
}Polar;

static int factorial(unsigned int n) 
{
    if (n <= 1) 
        return 1;
    else
        return n * factorial(n-1);
}

#define NIL_VALUE 12374218.75
#define NEGATIVE @"@%!"
/*
@protocol SplitViewBarButtonItemPresenterProtocol <NSObject>

@property (nonatomic, strong) UIBarButtonItem *splitViewBarButtonItem;

@end
 */

@protocol CalculatorAppDelegate;
@protocol MenuProtocol;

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

- (double)variable:(NSString *)variable;
- (BOOL)supportsBlocks;
@property (weak, nonatomic) id <CalculatorAppDelegate> delegate;
- (void)setStarterVariables;
- (void)resetAllSettings;
- (void)messUpStuff;
- (void)setVariable:(NSString *)variable toValue:(double)value;
- (double)valueForSettingTitle:(NSString *)settingTitle;
- (void)playSound;
- (void)dismissModalViewControllerAnimated:(BOOL)animated;


@end

@protocol GrapherProtocol <NSObject>

@property (nonatomic) GraphingCalculatorType type;

@end

@protocol GraphEquationsDelegate <NSObject>

- (double)function:(int)function forX:(double)x;
- (void)computeFunction:(int)function starting:(double)min ending:(double)max step:(double)xStep;
- (id)functionValues:(int)function;
@property (retain, nonatomic) NSMutableArray *parametricValues;
@property (retain, nonatomic) NSMutableArray *functionValues;//only function, not para or polar
@property (retain, nonatomic) NSMutableArray *polarValues;
- (void)functionIsMissing:(int)function xValue:(double)x;
@property (weak) id <ProgramBrainDelegateProtocol> delegate;

@end

@protocol CalculatorViewControllerDelegateProtocol <NSObject>

- (double)valueForSettingTitle:(NSString *)settingTitle;
- (void)setVariable:(NSString *)variable toValue:(double)value;
- (double)variable:(NSString *)variable;
- (void)dismissModalViewControllerAnimated:(BOOL)animated;
- (BOOL)supportsBlocks;
- (double)variable:(NSString *)variable;
- (NSDictionary *)hiddenConstants;
- (void)playSound;
- (void)playGoodSound;

@end

@class EditVariablesController;

@protocol EditVariableDelegateProtocol <NSObject>

- (void)editVariableController:(EditVariablesController *)evc changedVariable:(NSString *)variable toVariable:(NSString *)newVariable andValue:(double)value toValue:(double)newValue;

@end

@protocol ProgramBrainDelegateProtocol <NSObject>

@property (weak, nonatomic) id <CalculatorAppDelegate> delegate;
- (void)setVariable:(NSString *)variable toValue:(double)value;
- (double)valueForSettingTitle:(NSString *)settingTitle;
- (double)variable:(NSString *)variable;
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

- (double)variable:(NSString *)variable;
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

- (void)setVariable:(NSString *)variable toValue:(double)value;
- (double)variable:(NSString *)variable;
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
