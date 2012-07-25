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

typedef struct {
    double x;
    double y;
} Cartesian;

typedef struct {
    double r;
    double theta;
} Polar;

@interface CalculatorBrain : NSObject 

@property (strong, nonatomic) NSArray * equations;

@property (nonatomic, readonly) BOOL rpn;

- (void)replaceEquation:(Equation *)equation withEquation:(Equation *)equation;
- (void)storeEquation:(Equation *)equation;
- (void)removeEquation:(Equation *)equation;
- (NSArray *)equationsForType:(EquationType)equationType;//equations
- (NSArray *)allEquations;//equations of dictionaries
- (Cartesian)cartesianCoordinateFromPolarCoordinate:(Polar)polarCoordinate;
- (NSArray *)graphEquations;//equations
- (NSArray *)tableEquations;
- (NSArray *)functionsForParametric:(Equation *)equation;
- (Function)functionForEquation:(NSString *)equation variable:(NSString *)variable;
- (Function)functionForEquation:(Equation *)equation;
- (void)deleteCharacter;

- (void)deleteExpressionIndex:(int)index;
- (int)expressionCount;
- (NSString *)expressionAtIndex:(int)index;
- (NSString *)answerAtIndex:(int)index;
- (NSString *)simplifiedAtIndex:(int)index;
- (NSString *)derivativeAtIndex:(int)index;
- (void)simplifyExpressionAtIndex:(int)index;
- (void)storeAnswerInX:(int)index;

- (BOOL)inconsistentExpressionAtIndex:(int)index;
- (void)differentiateExpressionAtIndex:(int)index;

- (NSString *)expressionToDisplay;
- (int)expressionCursorIndex;

- (void)equalsPressed;
- (void)clearPressed;
- (void)digitPressed:(NSString *)digit;
- (void)stringEntered:(NSString *)string;//editable letter by letter
- (void)operationPressed:(NSString *)operation;

- (void)moveOperandUp:(int)index;
- (void)moveOperandDown:(int)index;

- (void)restorePreviousExpression;
- (void)moveCursorLeft;
- (void)moveCursorRight;

- (NSDictionary *)exponentAttributes;
- (NSDictionary *)defaultAttributes;

- (NumberValue *)lastOperand;

- (void)pushOperand:(NumberValue *)operand;

@end
