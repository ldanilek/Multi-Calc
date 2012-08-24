//
//  CalculatorBrain.h
//  Calculator
//
//  Created by Lee Danilek on 6/23/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "Equation.h"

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

#ifdef __IPHONE_6_0
- (NSDictionary *)exponentAttributes;
- (NSDictionary *)defaultAttributes;
#endif

- (NumberValue *)lastOperand;

- (void)pushOperand:(NumberValue *)operand;

#pragma mark - Matrices
- (unsigned int)matrixCount;
- (void)newMatrix;
- (NSString *)matrixDimensionDisplayAtIndex:(unsigned int)matrixIndex;
- (void)removeMatrixAtIndex:(unsigned int)matrixIndex;
- (void)moveMatrixAtIndex:(unsigned int)fromIndex toIndex:(unsigned int)toIndex;
- (unsigned int)rowCountForMatrix:(unsigned int)matrixIndex;
- (unsigned int)columnCountForMatrix:(unsigned int)matrixIndex;
- (void)setInput:(NSString *)input forRow:(unsigned int)row column:(unsigned int)column inMatrix:(unsigned int)matrixIndex;
- (NSString *)outputForRow:(unsigned int)row column:(unsigned int)column inMatrix:(unsigned int)matrixIndex;
- (NSString *)determinantForMatrix:(unsigned int)matrixIndex;//nil if none

@end
