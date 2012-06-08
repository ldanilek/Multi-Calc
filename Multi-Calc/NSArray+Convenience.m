//
//  NSArray+Convenience.m
//  Multi-Calc
//
//  Created by Lee Danilek on 3/18/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "NSArray+Convenience.h"
#import "Equation.h"
#import "NSString+ConvenienceString.h"

@implementation NSArray (Convenience)

- (BOOL)allObjectsConformToProtocol:(Protocol *)protocol {
    return [self allObjectsPass:^(id object){
        return [object conformsToProtocol:protocol];
    }];
}

- (NSArray *)replaceObjectsWith:(id (^)(id))otherObjectSynthesizer {
    NSMutableArray *copy = [NSMutableArray arrayWithCapacity:self.count];
    for (id object in self) {
        id otherObject = otherObjectSynthesizer(object);
        if (otherObject)[copy addObject:otherObject];
    }
    return [copy copy];
}

- (NSArray *)reverseArray {
    NSMutableArray *array = [NSMutableArray arrayWithCapacity:self.count];
    for (id object in [self reverseObjectEnumerator]) {
        [array addObject:object];
    }
    return [array copy];
}

- (NSArray *)mixUp {
    NSArray *mixed = [self sortedArrayWithOptions:NSSortConcurrent usingComparator:^(id obj1, id obj2) {
        if ([[obj1 description] length]>rand()%([[obj1 description] length]*2)) {
            return NSOrderedAscending;
        } else if ([[obj1 description] length]>rand()%([[obj2 description] length]*2)) {
            return NSOrderedDescending;
        } else {
            return NSOrderedSame;
        }
    }];
    return mixed;
}

- (NSSet *)set {
    return [NSSet setWithArray:self];
}

- (id)objectOfClass:(Class)class {
    NSSet *objectsOfClass = [[self filter:^(id arrayobject) {
        return [arrayobject isKindOfClass:class];
    }] set];
    return [objectsOfClass anyObject];
}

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

- (void)performOnObjects:(void (^)(id))action {
    for (id object in self) {
        action(object);
    }
}

- (BOOL)allObjectsAreOfClass:(Class)objectClass {
    return [self allObjectsPass:^BOOL(id object) {
        return [object isKindOfClass:objectClass];
    }];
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
