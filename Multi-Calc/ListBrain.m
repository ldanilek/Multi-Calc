//
//  ListBrain.m
//  Multi-Calc
//
//  Created by Lee Danilek on 8/31/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "ListBrain.h"
#import "NumberValue.h"
#import "NSString+MathematicAnalyzation.h"

@interface ListBrain ()

@property (nonatomic, strong) NSArray *lists;

@end

@implementation ListBrain

- (unsigned int)listLengthAtIndex:(unsigned int)index {
    NumberList *list = [self.lists objectAtIndex:index];
    return list.length;
}

#define LISTS_KEY @"List key"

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
    NumberList *list = [[NumberList alloc] initWithLength:1];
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
    NumberList *list = [self.lists objectAtIndex:listIndex];
    [list deleteIndex:index];
    self.lists=self.lists;
}

- (void)moveListAtIndex:(unsigned int)fromIndex toIndex:(unsigned int)toIndex {
    NSMutableArray *mutableLists = [self.lists mutableCopy];
    if (fromIndex>mutableLists.count-1) {
        fromIndex=mutableLists.count-1;
    }
    NumberList *movingList = [mutableLists objectAtIndex:fromIndex];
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
        
        for (NumberList *list in lists) {
            if (!list.name.length) {
                list.name=[self nextAvailableName];
            }
        }
    }
    
    return _lists;
}

- (NSString *)outputForIndex:(unsigned int)index inList:(unsigned int)listIndex {
    NumberList *list = [self.lists objectAtIndex:listIndex];
    NumberValue *value = [list valueAtIndex:index];
    return [value display];
}

- (void)input:(NSString *)string atIndex:(unsigned int)index inList:(unsigned int)listIndex {
    NumberList *list = [self.lists objectAtIndex:listIndex];
    NumberValue *newValue = [string analyzeExpression];
    [list setValue:newValue atIndex:index];
    self.lists=self.lists;
}

- (void)newValueForList:(unsigned int)index {
    NumberList *list = [self.lists objectAtIndex:index];
    [list appendObject];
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
    for (NumberList *list in self.lists) {
        NSString *titleTaken = list.name;
        [toChooseFrom removeObject:titleTaken];
    }
    if (toChooseFrom.count) {
        return [toChooseFrom objectAtIndex:0];
    } else {
        return @"List";
    }
}

- (unsigned int)listCount {
    return self.lists.count;
}

- (NSString *)medianForList:(unsigned int)listIndex {
    NumberValue *median = [[self.lists objectAtIndex:listIndex] median];
    return [median display];
}

- (NSString *)modeForList:(unsigned int)listIndex {
    NSSet *modes = [[self.lists objectAtIndex:listIndex] modes];
    NSMutableString *modeDisplay = [NSMutableString string];
    for (NumberValue *mode in modes) {
        [modeDisplay appendString:[mode display]];
        [modeDisplay appendString:@", "];
    }
    [modeDisplay replaceCharactersInRange:NSMakeRange(modeDisplay.length-2, 2) withString:@""];
    NSString *display = [modeDisplay copy];
    return display;
}

- (NSString *)arithmeticMeanForList:(unsigned int)listIndex {
    NumberValue *mean = [[self.lists objectAtIndex:listIndex] arithmeticMean];
    return [mean display];
}

- (NSString *)geometricMeanForList:(unsigned int)listIndex {
    NumberValue *geomean = [[self.lists objectAtIndex:listIndex] geometricMean];
    return [geomean display];
}

- (NSString *)harmonicMeanForList:(unsigned int)listIndex {
    NumberValue *harmonicMean = [[self.lists objectAtIndex:listIndex] harmonicMean];
    return [harmonicMean display];
}

- (NSString *)sumForList:(unsigned int)listIndex {
    NumberValue *sum = [[self.lists objectAtIndex:listIndex] sum];
    return [sum display];
}

- (NSString *)populationStandardDeviationForList:(unsigned int)listIndex {
    NumberValue *sd = [[self.lists objectAtIndex:listIndex] populationStandardDeviation];
    return [sd display];
}

- (NSString *)sampleStandardDeviationForList:(unsigned int)listIndex {
    NumberValue *sd = [[self.lists objectAtIndex:listIndex] sampleStandardDeviation];
    return [sd display];
}

@end
