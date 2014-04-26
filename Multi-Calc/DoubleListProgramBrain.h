//
//  DoubleListProgramBrain.h
//  Multi-Calc
//
//  Created by Lee Danilek on 4/26/14.
//  Copyright (c) 2014 Ship Shape. All rights reserved.
//

#import "ProgramBrain.h"

@interface DoubleListProgramBrain : ProgramBrain

- (unsigned int)listCount;
- (void)newList;
- (NSString *)listDisplayAtIndex:(unsigned int)index;
- (void)deleteList:(unsigned int)index;
- (unsigned int)listLengthAtIndex:(unsigned int)index;
- (NSString *)outputForIndex:(unsigned int)index inList:(unsigned int)listIndex;
- (NSString *)output2ForIndex:(unsigned int)index inList:(unsigned int)listIndex;
- (void)newValueForList:(unsigned int)index;
- (void)input:(NSString *)string atIndex:(unsigned int)index inList:(unsigned int)listIndex;
- (void)input2:(NSString *)string atIndex:(unsigned int)index inList:(unsigned int)listIndex;
- (void)deleteIndex:(unsigned int)index inList:(unsigned int)listIndex;
- (void)moveListAtIndex:(unsigned int)fromIndex toIndex:(unsigned int)toIndex;

- (NSString *)slopeForList:(unsigned int)listIndex;
- (NSString *)interceptForList:(unsigned int)listIndex;
- (NSString *)correlationForList:(unsigned int)listIndex;
- (NSString *)chiSquaredGOFForList:(unsigned int)listIndex;
- (NSString *)probGOFForList:(unsigned int)listIndex;

@end
