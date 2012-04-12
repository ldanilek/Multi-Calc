//
//  Equation.h
//  Multi-Calc
//
//  Created by Lee Danilek on 3/17/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "NSString+FuntionAnalyzation.h"
#import "MultiCalcProtocol.h"

typedef enum {
    EquationTypeFunction,
    EquationTypeParametric,
    EquationTypePolar
} EquationType;

@interface Equation : NSObject

+ (Equation *)lineFromPointA:(Cartesian)a toPointB:(Cartesian)b;

+ (UIColor *)anyColor;
+ (UIColor *)colorForName:(NSString *)colorName;
+ (NSString *)nameForColor:(UIColor *)color;
- (NSString *)functionDescription;
+ (NSString *)variableForType:(EquationType)type;
+ (NSString *)dependentVariableForType:(EquationType)type;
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
@property (nonatomic, strong) Function functionY;
@property (nonatomic, strong) UIColor *color;
//for domain parameters, NIL_VALUE means default
@property (nonatomic) double minDomain;//ignored in function
@property (nonatomic) double maxDomain;//ignored in function
@property (nonatomic) double domainIncrement;//for functions, this is in pixels per point graphed

@end
