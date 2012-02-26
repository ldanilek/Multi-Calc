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

@interface NSString (MathematicAnalyzation)

- (double)analyzeFunctionRadians:(BOOL)radians;
- (double)maybeAnalyzeFunctionRadians:(BOOL)radians;
- (NumberValue)analyzeAngleOutputDefault:(BOOL)outputShouldBeDefault delegate:(id <ProgramBrainDelegateProtocol>)delegate;
- (BOOL)containsLetters;
- (BOOL)justDouble;
- (BOOL)letterBeforeIsntOperation:(NSString *)string;
- (BOOL)isOperation;
+ (NSString *)displayOfValue:(NumberValue)value delegate:(id <ProgramBrainDelegateProtocol>)delegate;
+ (NSString *)displayOfVector:(Vector)vector delegate:(id<ProgramBrainDelegateProtocol>)delegate;
+ (NSString *)replacementForValue:(NumberValue)number delegate:(id <ProgramBrainDelegateProtocol>)delegate;
- (ThreeD)analyzePointDelegate:(id <ProgramBrainDelegateProtocol>)delegate;
- (NumberValue)maybeAnalyzeExpressionDelegate:(id <ProgramBrainDelegateProtocol>)delegate;
- (double)analyzeFunctionWithVariable:(NSString *)variable ofValue:(double)value radians:(BOOL)radians;
- (NumberValue)analyzeExpressionDelegate:(id<ProgramBrainDelegateProtocol>)delegate;
- (NumberValue)analyzeVariableSetterDelegate:(id<ProgramBrainDelegateProtocol>)delegate;

@end
