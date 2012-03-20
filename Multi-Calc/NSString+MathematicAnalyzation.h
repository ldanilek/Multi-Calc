//
//  NSString+MathematicAnalyzation.h
//  Multi-Calc
//
//  Created by Lee Danilek on 2/25/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "MultiCalcProtocol.h"
#import "NSString+ConvenienceString.h"

#define ANALYZEINPUTTOTAL @"notification name analyze input total"
#define TOTALPROCESSCOUNTKEY @"key for total process count"
#define ANALYZEINPUTSTARTING @"notification name analyze input starting process"
#define CURRENTPROCESSKEY @"key for current process"

#define STORE @"→"

@interface NSString (MathematicAnalyzation)

- (NSString *)pad;
- (Vector)analyzeVectorDelegate:(id <MathematicAnalyzationDelegate>)delegate;
//- (double)analyzeFunctionRadians:(BOOL)radians;
//- (double)maybeAnalyzeFunctionRadians:(BOOL)radians;
- (NumberValue)analyzeAngleOutputDefault:(BOOL)outputShouldBeDefault delegate:(id <MathematicAnalyzationDelegate>)delegate;
- (BOOL)containsLetters;
- (BOOL)justDouble;
- (BOOL)letterBeforeIsntOperation:(NSString *)string;
- (BOOL)isOperation;
+ (NSString *)displayOfValue:(NumberValue)value delegate:(id <MathematicAnalyzationDelegate>)delegate;
+ (NSString *)displayOfVector:(Vector)vector delegate:(id<MathematicAnalyzationDelegate>)delegate;
+ (NSString *)replacementForValue:(NumberValue)number delegate:(id <MathematicAnalyzationDelegate>)delegate;
- (ThreeD)analyzePointDelegate:(id <MathematicAnalyzationDelegate>)delegate;
- (NumberValue)analyzeExpressionDelegate:(id <MathematicAnalyzationDelegate>)delegate;
//- (double)analyzeFunctionWithVariable:(NSString *)variable ofValue:(double)value radians:(BOOL)radians;
- (NumberValue)analyzeVariableSetterDelegate:(id<MathematicAnalyzationDelegate>)delegate;

@end
