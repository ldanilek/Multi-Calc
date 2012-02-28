//
//  CalculatorBrain.h
//  Calculator
//
//  Created by Lee Danilek on 6/23/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "NSString+MathematicAnalyzation.h"
#import "MultiCalcProtocol.h"

#define COMPUTEFUNCTIONTOTALPROGRESS @"Compute Function total Progress"
#define COMPUTEFUNCTIONSTARTPROCESS @"Compute Function start process"
#define FUNCTIONTOTALKEY @"key for function total"
#define NEXTFUNCTIONPROCESSKEY @"key for next process in function"

@interface CalculatorBrain : NSObject 

@property (strong, nonatomic) NSString *variableName;
- (void)deleteAllFunctionValues;
@property BOOL radians;
- (void)setVariable;
@property (weak) id <MathematicAnalyzationDelegate> delegate;
- (void)functionIsMissing:(int)function xValue:(double)x;
@property (retain, nonatomic) NSMutableArray *parametricValues;
@property (retain, nonatomic) NSMutableArray *functionValues;//only function, not para or polar
@property (retain, nonatomic) NSMutableArray *polarValues;
- (int)usefulFunctions;
- (id)functionValues:(int)function;
@property (retain, nonatomic) NSMutableArray *functions;
@property (retain, nonatomic) NSMutableArray *functionNames;
@property SEL selectorToCallOnEnter;
@property NumberValue operand;
- (NumberValue)computeExpression:(NSString *)expression;
@property int nestedParenthesis;
- (void)deleteCharacter:(NSString *)character;
- (double)function:(int)function forX:(double)x;
- (void)computeFunction:(int)function starting:(double)min ending:(double)max step:(double)xStep;
@property double tableXStep;
@property double startingTableX;
@property unsigned int tableFunction;
@property BOOL parametric;
@property BOOL polar;
- (void)compute:(int)function starting:(double)min ending:(double)max step:(double)xStep;


@end
