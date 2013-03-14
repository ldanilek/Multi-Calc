//
//  MatrixBrain.m
//  Multi-Calc
//
//  Created by Lee Danilek on 8/25/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "MatrixBrain.h"
#import "NumberValue.h"
#import "NSString+MathematicAnalyzation.h"

@interface MatrixBrain ()

@property (strong, nonatomic) NSArray *matrices;

@end

@implementation MatrixBrain

- (void)removeMatrix:(unsigned int)matrixIndex column:(unsigned int)columnIndex {
    NumberMatrix *matrix = [self.matrices objectAtIndex:matrixIndex];
    [matrix deleteColumn:columnIndex];
    self.matrices=self.matrices;
}

- (void)removeMatrix:(unsigned int)matrixIndex row:(unsigned int)rowIndex {
    NumberMatrix *matrix = [self.matrices objectAtIndex:matrixIndex];
    [matrix deleteRow:rowIndex];
    self.matrices=self.matrices;
}

- (BOOL)goodScalar:(NSString *)input {
    NumberValue *value = [input analyzeExpression];
    if (value.error) {
        return NO;
    }
    NumberValue *abs = [value absoluteValue];
    double valueDouble = abs.value;
    return (BOOL)valueDouble;
}

- (BOOL)canSolveAugmentedMatrix:(unsigned int)matrixIndex {
    NumberMatrix *matrix = [self.matrices objectAtIndex:matrixIndex];
    NumberMatrix *solved = [matrix solvedAugmentedMatrix];
    return solved!=nil;
}

- (BOOL)canAdjointMatrix:(unsigned int)matrixIndex {
    NumberMatrix *matrix = [self.matrices objectAtIndex:matrixIndex];
    NumberMatrix *adjoint = [matrix adjoint];
    return adjoint!=nil;
}

- (BOOL)canInvertMatrix:(unsigned int)matrixIndex {
    NumberMatrix *matrix = [self.matrices objectAtIndex:matrixIndex];
    NumberMatrix *inverse = [matrix inverse];
    return inverse!=nil;
}

- (BOOL)canCofactorMatrix:(unsigned int)matrixIndex {
    NumberMatrix *matrix = [self.matrices objectAtIndex:matrixIndex];
    NumberMatrix *cofactor = [matrix cofactorMatrix];
    return cofactor!=nil;
}

- (void)transposeMatrix:(unsigned int)matrixIndex {
    NumberMatrix *matrix = [self.matrices objectAtIndex:matrixIndex];
    NumberMatrix *transpose = [matrix transpose];
    self.matrices = [self.matrices arrayByAddingObject:transpose];
}

- (void)solveAugmentedMatrix:(unsigned int)matrixIndex {
    NumberMatrix *matrix = [self.matrices objectAtIndex:matrixIndex];
    NumberMatrix *solved = [matrix solvedAugmentedMatrix];
    self.matrices=[self.matrices arrayByAddingObject:solved];
}

- (void)adjointMatrix:(unsigned int)matrixIndex {
    NumberMatrix *matrix = [self.matrices objectAtIndex:matrixIndex];
    NumberMatrix *adjoint = [matrix adjoint];
    self.matrices=[self.matrices arrayByAddingObject:adjoint];
}

- (void)invertMatrix:(unsigned int)matrixIndex {
    NumberMatrix *matrix = [self.matrices objectAtIndex:matrixIndex];
    NumberMatrix *inverse = [matrix inverse];
    self.matrices=[self.matrices arrayByAddingObject:inverse];
}

- (void)cofactorMatrix:(unsigned int)matrixIndex {
    NumberMatrix *matrix = [self.matrices objectAtIndex:matrixIndex];
    NumberMatrix *cofactor = [matrix cofactorMatrix];
    self.matrices=[self.matrices arrayByAddingObject:cofactor];
}




- (void)multiplyMatrix:(unsigned int)matrixIndex byScalarInput:(NSString *)scalarInput {
    NumberMatrix *matrix = [self.matrices objectAtIndex:matrixIndex];
    NumberValue *scalar = [scalarInput analyzeExpression];
    NumberMatrix *multiplied = [matrix scalarMultiply:scalar];
    self.matrices = [self.matrices arrayByAddingObject:multiplied];
}

- (void)multiplyMatrix:(unsigned int)matrixIndex byMatrix:(unsigned int)otherMatrixPickedIndex {
    NumberMatrix *matrix = [self.matrices objectAtIndex:matrixIndex];
    NSArray *otherMatrices = [self matricesToMultiplyBy:matrix];
    NumberMatrix *otherMatrix = [otherMatrices objectAtIndex:otherMatrixPickedIndex];
    NumberMatrix *multiplied = [matrix multiplyBy:otherMatrix];
    self.matrices = [self.matrices arrayByAddingObject:multiplied];
}

- (void)addMatrix:(unsigned int)matrixIndex toPickedMatrix:(unsigned int)otherMatrixPicked {
    NumberMatrix *firstMatrix = [self.matrices objectAtIndex:matrixIndex];
    NSArray *otherMatrices = [self matricesToAddTo:firstMatrix];
    NumberMatrix *otherMatrix = [otherMatrices objectAtIndex:otherMatrixPicked];
    NumberMatrix *sum = [firstMatrix addMatrix:otherMatrix];
    self.matrices=[self.matrices arrayByAddingObject:sum];
}

- (NSArray *)matricesToMultiplyBy:(NumberMatrix *)matrix {
    NSMutableArray *mutableMatrices=[NSMutableArray arrayWithCapacity:self.matrices.count-1];
    for (NumberMatrix *otherMatrix in self.matrices) {
        NumberMatrix *multiply = [matrix multiplyBy:otherMatrix];
        if (multiply) {
            if (![otherMatrix isEqual:matrix]) {
                [mutableMatrices addObject:otherMatrix];
            }
        }
    }
    return [mutableMatrices copy];
}

- (NSArray *)matricesToAddTo:(NumberMatrix *)matrix {
    NSMutableArray *mutableMatrices=[NSMutableArray arrayWithCapacity:self.matrices.count-1];
    for (NumberMatrix *otherMatrix in self.matrices) {
        NumberMatrix *add = [matrix addMatrix:otherMatrix];
        if (add) {
            if (![otherMatrix isEqual:matrix]) {
                [mutableMatrices addObject:otherMatrix];
            }
        }
    }
    return [mutableMatrices copy];
}

#define MATRICES_KEY @"Matrices!"

- (NSArray *)matrices {
    if (!_matrices) {
        //NSString *path = [[NSBundle mainBundle] pathForResource:@"Matrices" ofType:@"plist"];
        NSArray *matrices;
        //matrices = [NSKeyedUnarchiver unarchiveObjectWithFile:path];
        NSData *data = [[NSUserDefaults standardUserDefaults] dataForKey:MATRICES_KEY];
        if (data) {
            matrices = [NSKeyedUnarchiver unarchiveObjectWithData:data];
            if (!matrices) {
                matrices = [NSArray array];
            }
        } else {
            matrices = [NSArray array];
        }
        
        
        _matrices=matrices;
        
        for (NumberMatrix *matrix in matrices) {
            if (!matrix.name.length) {
                matrix.name=[self nextAvailableName];
            }
        }
    }
    
    return _matrices;
}

- (void)removeMatrixAtIndex:(unsigned int)matrixIndex {
    NSMutableArray *mutableMatrices = [self.matrices mutableCopy];
    [mutableMatrices removeObjectAtIndex:matrixIndex];
    self.matrices=[mutableMatrices copy];
}

- (void)moveMatrixAtIndex:(unsigned int)fromIndex toIndex:(unsigned int)toIndex {
    NSMutableArray *mutableMatrices = [self.matrices mutableCopy];
    if (fromIndex>mutableMatrices.count-1) {
        fromIndex=mutableMatrices.count-1;
    }
    id matrix = [mutableMatrices objectAtIndex:fromIndex];
    [mutableMatrices removeObjectAtIndex:fromIndex];
    //toIndex might be past the range of the matrix array, if a matrix has been dragged below "New Matrix" cell.
    if (toIndex>mutableMatrices.count) {
        toIndex=mutableMatrices.count;
    }
    [mutableMatrices insertObject:matrix atIndex:toIndex];
    self.matrices=[mutableMatrices copy];
}

@synthesize matrices=_matrices;

- (void)setMatrices:(NSArray *)matrices {
    _matrices=matrices;
    //NSString *path = [[NSBundle mainBundle] pathForResource:@"Matrices" ofType:@"plist"];
    //BOOL worked = [NSKeyedArchiver archiveRootObject:matrices toFile:path];
    NSData *data = [NSKeyedArchiver archivedDataWithRootObject:matrices];
    [[NSUserDefaults standardUserDefaults] setObject:data forKey:MATRICES_KEY];
    BOOL worked = [[NSUserDefaults standardUserDefaults] synchronize];
    assert(worked);
}

- (unsigned int)matrixCount {
    return [self.matrices count];
}

#define DEFAULT_COLUMN_COUNT 1
#define DEFAULT_ROW_COUNT 1

- (NSString *)nextAvailableName {
    NSArray *uppercaseLetters = @[@"A", @"B", @"C", @"D", @"E", @"F", @"G", @"H", @"I", @"J", @"K", @"L", @"M", @"N", @"O", @"P", @"Q", @"R", @"S", @"T", @"U", @"V", @"W", @"X", @"Y", @"Z"];
    NSMutableArray *toChooseFrom = [uppercaseLetters mutableCopy];
    for (int n=0; n<=100; n++) {
        NSString *nString = [NSString stringWithFormat:@"%d", n];
        [toChooseFrom addObject:nString];
    }
    for (NumberMatrix *matrix in self.matrices) {
        NSString *titleTaken = matrix.name;
        [toChooseFrom removeObject:titleTaken];
    }
    if (toChooseFrom.count) {
        return [toChooseFrom objectAtIndex:0];
    } else {
        return @"";
    }
}

- (void)newMatrix {
    NumberMatrix *matrix = [[NumberMatrix alloc] initWithColumns:DEFAULT_COLUMN_COUNT rows:DEFAULT_ROW_COUNT];
    matrix.name=[self nextAvailableName];
    self.matrices=[self.matrices arrayByAddingObject:matrix];
}

- (NSString *)matrixDisplayAtIndex:(unsigned int)matrixIndex {
    NumberMatrix *matrix = [self.matrices objectAtIndex:matrixIndex];
    NSString *display = [NSString stringWithFormat:@"[%@]: %d x %d", matrix.name, matrix.rows, matrix.columns];
    return display;
}

- (NSString *)nameOfMatrix:(unsigned int)matrixIndex {
    if (self.matrices.count==matrixIndex) {
        [self newMatrix];
    }
    NumberMatrix *matrix = [self.matrices objectAtIndex:matrixIndex];
    return [NSString stringWithFormat:@"[%@]",matrix.name];
}

- (unsigned int)rowCountForMatrix:(unsigned int)matrixIndex {
    if (self.matrices.count==matrixIndex) {
        [self newMatrix];
    }
    NumberMatrix *matrix = [self.matrices objectAtIndex:matrixIndex];
    return matrix.rows;
}

- (unsigned int)columnCountForMatrix:(unsigned int)matrixIndex {
    NumberMatrix *matrix = [self.matrices objectAtIndex:matrixIndex];
    return matrix.columns;
}

- (void)setInput:(NSString *)input forRow:(unsigned int)row column:(unsigned int)column inMatrix:(unsigned int)matrixIndex {
    NumberMatrix *matrix = [self.matrices objectAtIndex:matrixIndex];
    if (row>[self rowCountForMatrix:matrixIndex]) {
        [matrix appendRow];
    }
    if (column>[self columnCountForMatrix:matrixIndex]) {
        [matrix appendColumn];
    }
    NumberValue *newValue = [input analyzeExpression];
    [matrix setValue:newValue atColumn:column row:row];
    self.matrices=self.matrices;
}

- (NSString *)outputForRow:(unsigned int)row column:(unsigned int)column inMatrix:(unsigned int)matrixIndex {
    NumberMatrix *matrix = [self.matrices objectAtIndex:matrixIndex];
    if (row>[self rowCountForMatrix:matrixIndex]) {
        return nil;
    }
    if (column>[self columnCountForMatrix:matrixIndex]) {
        return nil;
    }
    NumberValue *value = [matrix valueAtColumn:column row:row];
    NSString *display = [value display];
    return display;
}

- (NSString *)determinantForMatrix:(unsigned int)matrixIndex {
    NumberValue *determinant = [[self.matrices objectAtIndex:matrixIndex] determinant];
    return [determinant display];
}

- (NSArray *)matrixNamesForMultiplyingBy:(unsigned int)matrixIndex {
    NSMutableArray *mutableNames=[NSMutableArray array];
    NumberMatrix *matrix = [self.matrices objectAtIndex:matrixIndex];
    NSArray *matricesToMultiply = [self matricesToMultiplyBy:matrix];
    for (NumberMatrix *otherMatrix in matricesToMultiply) {
        [mutableNames addObject:[NSString stringWithFormat:@"[%@]", otherMatrix.name]];
    }
    return [mutableNames copy];
}

- (NSArray *)matrixNamesForAddingTo:(unsigned int)matrixIndex {
    NSMutableArray *mutableNames=[NSMutableArray array];
    NumberMatrix *matrix = [self.matrices objectAtIndex:matrixIndex];
    NSArray *matricesToMultiply = [self matricesToAddTo:matrix];
    for (NumberMatrix *otherMatrix in matricesToMultiply) {
        [mutableNames addObject:[NSString stringWithFormat:@"[%@]", otherMatrix.name]];
    }
    return [mutableNames copy];
}

@end
