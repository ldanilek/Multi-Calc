//
//  NSString+MathematicAnalyzation.h
//  Multi-Calc
//
//  Created by Lee Danilek on 2/25/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "MultiCalcProtocol.h"
#import "Setting.h"
#import "NSString+ConvenienceString.h"

#define ANALYZEINPUTTOTAL @"notification name analyze input total"
#define TOTALPROCESSCOUNTKEY @"key for total process count"
#define ANALYZEINPUTSTARTING @"notification name analyze input starting process"
#define CURRENTPROCESSKEY @"key for current process"

#define STORE @"→"
#define DEGREE @"°"

#import "NumberValue.h"

#define ANALYZEEXPRESSION @"Analyze expression key"
#define ANALYZESIMPLIFIED @"Analyze simplified key"
#define ANALYZEANSWER @"Analyze answer key"
#define ANALYZEDERIVATIVE @"Analyze derivative key"
#define ANALYZEANTIDERIVATIVE @"Analyze antiderivatve key"
#define ANALYZEFUNCTION @"Analyze function key"
#define ANALYZEROOTS @"Analyze roots key"
#define ANALYZESLOPE @"Analyze slope key"

@interface NSString (MathematicAnalyzation)

+ (NSString *)displayOfDouble:(double)doubleNumber;
- (NSString *)preRenderForCalculation;
- (NSString *)pad;
- (NumberVector *)analyzeVector;
- (NumberAngle *)analyzeAngle;
- (BOOL)containsLetters;
- (BOOL)justDouble;
- (BOOL)letterBeforeIsntOperation:(NSString *)string;
- (BOOL)isOperation;
- (NumberCoordinate *)analyzePoint;
- (NumberValue *)analyzeExpression;
- (NumberValue *)analyzeVariableSetter;
- (NSDictionary *)analyze;//actually mutable. don't copy immediately, still being added to

- (NSString *)convertBase:(int)base toBase:(int)base;

- (NSString *)variable;

@end
