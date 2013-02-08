//
//  MatrixBrain.h
//  Multi-Calc
//
//  Created by Lee Danilek on 8/25/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface MatrixBrain : NSObject

- (unsigned int)matrixCount;
- (void)newMatrix;
- (NSString *)matrixDisplayAtIndex:(unsigned int)matrixIndex;
- (void)removeMatrixAtIndex:(unsigned int)matrixIndex;
- (void)moveMatrixAtIndex:(unsigned int)fromIndex toIndex:(unsigned int)toIndex;
- (unsigned int)rowCountForMatrix:(unsigned int)matrixIndex;
- (unsigned int)columnCountForMatrix:(unsigned int)matrixIndex;
- (void)setInput:(NSString *)input forRow:(unsigned int)row column:(unsigned int)column inMatrix:(unsigned int)matrixIndex;
- (NSString *)outputForRow:(unsigned int)row column:(unsigned int)column inMatrix:(unsigned int)matrixIndex;
- (NSString *)determinantForMatrix:(unsigned int)matrixIndex;//nil if none
- (NSString *)nameOfMatrix:(unsigned int)matrixIndex;

- (NSArray *)matrixNamesForMultiplyingBy:(unsigned int)matrixIndex;
- (NSArray *)matrixNamesForAddingTo:(unsigned int)matrixIndex;

- (void)multiplyMatrix:(unsigned int)matrix byMatrix:(unsigned int)otherMatrixPicked;
- (void)multiplyMatrix:(unsigned int)matrixIndex byScalarInput:(NSString *)scalarInput;
- (void)addMatrix:(unsigned int)matrixIndex toPickedMatrix:(unsigned int)otherMatrixPicked;

- (void)removeMatrix:(unsigned int)matrixIndex row:(unsigned int)rowIndex;
- (void)removeMatrix:(unsigned int)matrixIndex column:(unsigned int)columnIndex;

//more options
- (BOOL)canCofactorMatrix:(unsigned int)matrixIndex;
- (BOOL)canInvertMatrix:(unsigned int)matrixIndex;
- (BOOL)canSolveAugmentedMatrix:(unsigned int)matrixIndex;
- (BOOL)canAdjointMatrix:(unsigned int)matrixIndex;

- (void)transposeMatrix:(unsigned int)matrixIndex;
- (void)cofactorMatrix:(unsigned int)matrixIndex;
- (void)invertMatrix:(unsigned int)matrixIndex;
- (void)solveAugmentedMatrix:(unsigned int)matrixIndex;
- (void)adjointMatrix:(unsigned int)matrixIndex;

@end
