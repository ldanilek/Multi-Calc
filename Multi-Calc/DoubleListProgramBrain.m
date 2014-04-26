//
//  DoubleListProgramBrain.m
//  Multi-Calc
//
//  Created by Lee Danilek on 4/26/14.
//  Copyright (c) 2014 Ship Shape. All rights reserved.
//

#import "DoubleListProgramBrain.h"
#import "NumberValue.h"

@interface DoubleListProgramBrain ()

@property (strong, nonatomic) NSArray *lists;

@end

@implementation DoubleListProgramBrain

- (NSString *)correlationForList:(unsigned int)listIndex {
    NumberValue *number = [self.lists[listIndex] correlation];
    return [number display];
}

- (NSString *)probGOFForList:(unsigned int)listIndex {
    double value = [self.lists[listIndex] probAssumingNullHypothesisGOF];
    return [NSString displayOfDouble:value];
}

- (NSString *)chiSquaredGOFForList:(unsigned int)listIndex {
    NumberValue *value = [self.lists[listIndex] goodnessOfFit];
    return [value display];
}

- (NSString *)slopeForList:(unsigned int)listIndex {
    NumberValue *slope = [self.lists[listIndex] slope];
    return [slope display];
}

- (NSString *)interceptForList:(unsigned int)listIndex {
    NumberValue *intercept = [self.lists[listIndex] intercept];
    return [intercept display];
}

- (unsigned int)listLengthAtIndex:(unsigned int)index {
    NumberDoubleList *list = [self.lists objectAtIndex:index];
    return list.length;
}

#define LISTS_KEY @"Double Lists key"

@synthesize lists=_lists;

- (void)deleteList:(unsigned int)index {
    NSMutableArray *lists = [self.lists mutableCopy];
    [lists removeObjectAtIndex:index];
    self.lists=[lists copy];
}

- (NSString *)listDisplayAtIndex:(unsigned int)index {
    id list = [self.lists objectAtIndex:index];
    return [NSString stringWithFormat:@"List %@: %d term%@", [list name], (int)[list count], @[@"",@"s"][[list count]>1]];
}

- (void)newList {
    NumberDoubleList *list = [[NumberDoubleList alloc] initWithLength:1];
    list.name=[self nextAvailableName];
    self.lists=[self.lists arrayByAddingObject:list];
}

- (NumberValue *)defaultValue {
    NumberValue *value = [NumberValue value:0];
    return value;
}

- (void)setLists:(NSArray *)lists {
    _lists=lists;
    NSData *data = [NSKeyedArchiver archivedDataWithRootObject:lists];
    [[NSUserDefaults standardUserDefaults] setObject:data forKey:LISTS_KEY];
    BOOL worked = [[NSUserDefaults standardUserDefaults] synchronize];
    assert(worked);
}

- (void)deleteIndex:(unsigned int)index inList:(unsigned int)listIndex {
    NumberDoubleList *list = [self.lists objectAtIndex:listIndex];
    [list deleteIndex:index];
    self.lists=self.lists;
}

- (void)moveListAtIndex:(unsigned int)fromIndex toIndex:(unsigned int)toIndex {
    NSMutableArray *mutableLists = [self.lists mutableCopy];
    if (fromIndex>mutableLists.count-1) {
        fromIndex=mutableLists.count-1;
    }
    NumberDoubleList *movingList = [mutableLists objectAtIndex:fromIndex];
    [mutableLists removeObjectAtIndex:fromIndex];
    if (toIndex>mutableLists.count) {
        toIndex=mutableLists.count;
    }
    [mutableLists insertObject:movingList atIndex:toIndex];
    self.lists=[mutableLists copy];
}

- (NSArray *)lists {
    if (!_lists) {
        NSArray *lists;
        NSData *data = [[NSUserDefaults standardUserDefaults] dataForKey:LISTS_KEY];
        if (data) {
            lists = [NSKeyedUnarchiver unarchiveObjectWithData:data];
            if (!lists) {
                lists = [NSArray array];
            }
        } else {
            lists = [NSArray array];
        }
        
        _lists=lists;
        
        for (NumberDoubleList *list in lists) {
            if (!list.name.length) {
                list.name=[self nextAvailableName];
            }
        }
    }
    
    return _lists;
}

- (NSString *)outputForIndex:(unsigned int)index inList:(unsigned int)listIndex {
    NumberDoubleList *list = [self.lists objectAtIndex:listIndex];
    NumberValue *value = [list firstValueAtIndex:index secondValue:NULL];
    return [value display];
}

- (NSString *)output2ForIndex:(unsigned int)index inList:(unsigned int)listIndex {
    NumberDoubleList *list = [self.lists objectAtIndex:listIndex];
    NumberValue *value;
    [list firstValueAtIndex:index secondValue:&value];
    return [value display];
}

- (void)input:(NSString *)string atIndex:(unsigned int)index inList:(unsigned int)listIndex {
    NumberDoubleList *list = [self.lists objectAtIndex:listIndex];
    NumberValue *newValue = [string analyzeExpression];
    NumberValue *value;
    [list firstValueAtIndex:index secondValue:&value];
    [list setValues:newValue :value atIndex:index];
    self.lists=self.lists;
}

- (void)input2:(NSString *)string atIndex:(unsigned int)index inList:(unsigned int)listIndex {
    NumberDoubleList *list = [self.lists objectAtIndex:listIndex];
    NumberValue *newValue = [string analyzeExpression];
    [list setValues:[list firstValueAtIndex:index secondValue:NULL] :newValue atIndex:index];
    self.lists=self.lists;
}

- (void)newValueForList:(unsigned int)index {
    NumberDoubleList *list = [self.lists objectAtIndex:index];
    [list appendObjects];
    self.lists=self.lists;
}

- (NSString *)nextAvailableName {
    NSArray *uppercaseLetters = @[@"A", @"B", @"C", @"D", @"E", @"F", @"G", @"H", @"I", @"J", @"K", @"L", @"M", @"N", @"O", @"P", @"Q", @"R", @"S", @"T", @"U", @"V", @"W", @"X", @"Y", @"Z"];
    NSMutableArray *toChooseFrom = [NSMutableArray array];
    for (int n=1; n<=100; n++) {
        NSString *nString = [NSString stringWithFormat:@"%d", n];
        [toChooseFrom addObject:nString];
    }
    [toChooseFrom addObjectsFromArray:uppercaseLetters];
    for (NumberDoubleList *list in self.lists) {
        NSString *titleTaken = list.name;
        [toChooseFrom removeObject:titleTaken];
    }
    if (toChooseFrom.count) {
        return [toChooseFrom objectAtIndex:0];
    } else {
        return @"Double List";
    }
}

- (unsigned int)listCount {
    return self.lists.count;
}

@end
