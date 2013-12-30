//
//  MCUnit.m
//  Multi-Calc
//
//  Created by Lee Danilek on 6/29/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "MCUnit.h"

@implementation MCUnit

- (NSString *)display {
    NSMutableString *numerator = [NSMutableString string];
    for (MCSubUnit *sub in self.numerator) {
        [numerator appendString:[sub abbreviation]];
    }
    if (!numerator.length) {
        numerator=(NSMutableString *)@"1";
    }
    NSMutableString *denominator = [NSMutableString string];
    for (MCSubUnit *sub in self.denominator) {
        [denominator appendString:[sub abbreviation]];
    }
    if (!denominator.length) {
        return numerator;
    }
    return [numerator stringByAppendingString:[@"/" stringByAppendingString:denominator]];
}

- (id)initWithNumerator:(NSSet *)numerator denominator:(NSSet *)denominator {
    if (self=[self init]) {
        self.numerator=numerator;
        self.denominator=denominator;
    }
    return self;
}

#define NUMERATOR_KEY @"numerator"
#define DENOMINATOR_KEY @"denominator"

- (id)initWithCoder:(NSCoder *)aDecoder {
    if (self=[self init]) {
        self.numerator = [aDecoder decodeObjectForKey:NUMERATOR_KEY];
        self.denominator = [aDecoder decodeObjectForKey:DENOMINATOR_KEY];
    }
    return self;
}

- (void)encodeWithCoder:(NSCoder *)aCoder {
    [aCoder encodeObject:self.numerator forKey:NUMERATOR_KEY];
    [aCoder encodeObject:self.denominator forKey:DENOMINATOR_KEY];
}

- (NSUInteger)hash {
    return [self.denominator hash]^[self.numerator hash];
}

- (BOOL)isEqual:(id)object {
    return self==object || ([object isKindOfClass:self.class] && [self.numerator isEqualToSet:[object numerator]] && [self.denominator isEqualToSet:[object denominator]]);
}

- (id)copyWithZone:(NSZone *)zone {
    return [[MCUnit alloc] initWithNumerator:self.numerator denominator:self.denominator];
}

@end
