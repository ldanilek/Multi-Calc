//
//  CalculatorBrain.h
//  Calculator
//
//  Created by Lee Danilek on 6/23/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "NSString+MathematicAnalyzation.h"
#import "NSString+FuntionAnalyzation.h"
#import "Equation.h"
#import "MultiCalcProtocol.h"

#define COMPUTEFUNCTIONTOTALPROGRESS @"Compute Function total Progress"
#define COMPUTEFUNCTIONSTARTPROCESS @"Compute Function start process"
#define FUNCTIONTOTALKEY @"key for function total"
#define NEXTFUNCTIONPROCESSKEY @"key for next process in function"

@interface CalculatorBrain : NSObject 

- (void)storeEquation:(Equation *)equation;
- (void)removeEquation:(Equation *)equation;
- (NSArray *)equations;//equations
- (NSArray *)equationsForType:(EquationType)equationType;//equations
- (NSArray *)allEquations;//equations of dictionaries
- (Cartesian)cartesianCoordinateFromPolarCoordinate:(Polar)polarCoordinate;
- (NSArray *)graphEquations;//equations
- (NSArray *)tableEquations;
- (NSArray *)functionsForParametric:(Equation *)equation;
- (Function)functionForEquation:(NSString *)equation variable:(NSString *)variable;
- (Function)functionForEquation:(Equation *)equation;
@property BOOL radians;
@property (weak) id <MathematicAnalyzationDelegate> delegate;
@property (retain, nonatomic) NSMutableArray *functions;
@property NumberValue operand;
- (NumberValue)computeExpression:(NSString *)expression;
@property int nestedParenthesis;
- (void)deleteCharacter:(NSString *)character;

@end
