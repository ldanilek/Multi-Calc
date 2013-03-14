//
//  ListBrain.h
//  Multi-Calc
//
//  Created by Lee Danilek on 8/31/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface ListBrain : NSObject

- (unsigned int)listCount;
- (void)newList;
- (NSString *)listDisplayAtIndex:(unsigned int)index;
- (void)deleteList:(unsigned int)index;
- (unsigned int)listLengthAtIndex:(unsigned int)index;
- (NSString *)outputForIndex:(unsigned int)index inList:(unsigned int)listIndex;
- (void)newValueForList:(unsigned int)index;
- (void)input:(NSString *)string atIndex:(unsigned int)index inList:(unsigned int)listIndex;
- (void)deleteIndex:(unsigned int)index inList:(unsigned int)listIndex;
- (void)moveListAtIndex:(unsigned int)fromIndex toIndex:(unsigned int)toIndex;

- (NSString *)medianForList:(unsigned int)listIndex;
- (NSString *)modeForList:(unsigned int)listIndex;
- (NSString *)arithmeticMeanForList:(unsigned int)listIndex;
- (NSString *)geometricMeanForList:(unsigned int)listIndex;
- (NSString *)harmonicMeanForList:(unsigned int)listIndex;
- (NSString *)sumForList:(unsigned int)listIndex;
- (NSString *)populationStandardDeviationForList:(unsigned int)listIndex;
- (NSString *)sampleStandardDeviationForList:(unsigned int)listIndex;

@end
