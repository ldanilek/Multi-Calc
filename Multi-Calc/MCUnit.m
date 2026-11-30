//
//  MCUnit.m
//  Multi-Calc
//
//  Created by Lee Danilek on 6/29/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "MCUnit.h"

static NSString *DisplayForSubUnits(NSSet *subUnits) {
    NSMutableArray<NSString *> *abbreviations = [NSMutableArray arrayWithCapacity:subUnits.count];
    for (MCSubUnit *subUnit in subUnits) {
        [abbreviations addObject:subUnit.abbreviation];
    }
    [abbreviations sortUsingComparator:^NSComparisonResult(NSString *first, NSString *second) {
        return [first compare:second options:NSLiteralSearch];
    }];
    return [abbreviations componentsJoinedByString:@""];
}

@implementation MCUnit

- (NSString *)display {
    NSString *numerator = DisplayForSubUnits(self.numerator);
    NSString *denominator = DisplayForSubUnits(self.denominator);
    numerator = numerator.length ? numerator : @"1";
    return denominator.length ? [NSString stringWithFormat:@"%@/%@", numerator, denominator] : numerator;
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
