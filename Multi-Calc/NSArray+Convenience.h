//
//  NSArray+Convenience.h
//  Multi-Calc
//
//  Created by Lee Danilek on 3/18/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface NSArray (Convenience)

- (NSArray *)reverseArray;
- (NSArray *)filter:(BOOL(^)(id))predicate;
- (NSArray *)convertToEquations;
- (BOOL)containsObjectWhichPasses:(BOOL(^)(id))block;
- (BOOL)allObjectsPass:(BOOL(^)(id))block;
- (BOOL)allObjectsAreOfClass:(Class)objectClass;
- (id)objectOfClass:(Class)class;
- (NSSet *)set;
- (NSArray *)mixUp;
- (void)performOnObjects:(void(^)(id))action;
- (BOOL)allObjectsConformToProtocol:(Protocol *)protocol;
- (NSArray *)replaceObjectsWith:(id(^)(id))otherObjectSynthesizer;

@end
