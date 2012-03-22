//
//  NSArray+Convenience.m
//  Multi-Calc
//
//  Created by Lee Danilek on 3/18/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "NSArray+Convenience.h"
#import "Equation.h"

@implementation NSArray (Convenience)

- (BOOL)allObjectsPass:(BOOL (^)(id))block {
    NSArray *filtered = [self filter:block];
    return [self isEqualToArray:filtered];
}

- (BOOL)containsObjectWhichPasses:(BOOL (^)(id))block {
    NSArray *filtered = [self filter:block];
    return filtered.count;
}

- (NSArray *)convertToEquations {
    NSMutableArray *array = [NSMutableArray arrayWithCapacity:self.count];
    for (NSDictionary *dict in self) {
        [array addObject:[Equation equationForDictionary:dict]];
    }
    return [array copy];
}

- (NSArray *)filter:(BOOL (^)(id))predicate {
    NSMutableArray *filtered = [NSMutableArray arrayWithCapacity:self.count];
    for (id object in self) {
        if (predicate(object)) {
            [filtered addObject:object];
        }
    }
    return [filtered copy];
}

@end
