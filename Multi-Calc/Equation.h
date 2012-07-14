//
//  Equation.h
//  Multi-Calc
//
//  Created by Lee Danilek on 3/17/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "NSString+FuntionAnalyzation.h"
#import "NSNumber+ExpressionNumber.h"
@class NumberCoordinate;

#define DEFAULT_EQUATION_BOUNDS_VALUE NIL_VALUE

typedef enum {
    EquationTypeFunction,
    EquationTypeParametric,
    EquationTypePolar,
    EquationTypeImplicit
} EquationType;

@interface Color : NSObject

@property (nonatomic) id uiColor;
@property (nonatomic) id nsColor;
@property (nonatomic) double red;
@property (nonatomic) double green;
@property (nonatomic) double blue;

- (NSString *)name;
- (void)setStroke;
- (BOOL)equalToColor:(Color *)color;

@end

@interface Equation : NSObject

- (BOOL)fast;
+ (Equation *)lineFromPointA:(NumberCoordinate *)a toPointB:(NumberCoordinate *)b;//bounds to stop at these points
- (BOOL)isEqualToEquation:(Equation *)equation;
- (NSString *)functionDescription;
+ (NSString *)variableForType:(EquationType)type;
+ (NSString *)dependentVariableDisplayForType:(EquationType)type;
+ (EquationType)equationTypeForTitle:(NSString *)title;
- (NSDictionary *)archiveCopy;
+ (Equation *)equationForDictionary:(NSDictionary *)dict;
- (id)initWithFunction:(NSString *)function variable:(NSString *)variable;
@property (nonatomic) EquationType type;
@property (nonatomic, strong) NSString *variable;
@property (nonatomic, strong) NSString *functionString;
@property (nonatomic, strong) NSString *functionYString;///parametric only
@property (nonatomic) BOOL graph;
@property (nonatomic) BOOL table;
@property (nonatomic, strong) Function function;
@property (nonatomic, strong) Function functionY;//only if parametric
@property (nonatomic, strong) ImplicitFunction implicitFunction;//only if implicit
@property (nonatomic, strong) RootImplicit implicitValues;

@property (strong, nonatomic) Color * color;

//for domain parameters, NIL_VALUE means default
@property (nonatomic) double minDomain;//ignored in function
@property (nonatomic) double maxDomain;//ignored in function
@property (nonatomic) double domainIncrement;//for functions, this is in pixels per point graphed

@end
