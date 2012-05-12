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

#import "NSNumber+ExpressionNumber.h"

@interface NSString (MathematicAnalyzation)

+ (NSString *)displayOfDouble:(double)doubleNumber;
- (NSString *)preRenderForCalculation;
- (NSString *)pad;
- (Vector)analyzeVector;
- (NumberValue)analyzeAngle;
- (BOOL)containsLetters;
- (BOOL)justDouble;
- (BOOL)letterBeforeIsntOperation:(NSString *)string;
- (BOOL)isOperation;
+ (NSString *)displayOfCoordinate:(ThreeD)coordinate;
+ (NSString *)displayOfValue:(NumberValue)value;
+ (NSString *)displayOfVector:(Vector)vector;
+ (NSString *)replacementForValue:(NumberValue)number;
- (ThreeD)analyzePoint;
- (NumberValue)analyzeExpression;
- (NumberValue)analyzeVariableSetter;

- (NSString *)convertBase:(int)base toBase:(int)base;

@end
