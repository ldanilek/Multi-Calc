//
//  MCSubUnit.m
//  Multi-Calc
//
//  Created by Lee Danilek on 6/29/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "MCSubUnit.h"

#define ABBREV_FOR_UNIT @{@"meter":@"m",@"kilogram":@"kg",@"mile":@"mi",@"hour":@"h",@"newton":@"N",@"kilometer":@"km"}

@implementation MCSubUnit

- (void)setFullname:(NSString *)fullname {
    if ([fullname hasSuffix:@"s"]) {
        fullname=[fullname substringToIndex:fullname.length-1];
    }
    _fullname=fullname;
}

@synthesize abbreviation=_abbreviation;

- (NSString *)abbreviation {
    while (!_abbreviation) {//while to break here if not known abbrev
        _abbreviation = ABBREV_FOR_UNIT[self.fullname];
    }
    return _abbreviation;
}

+ (MCSubUnit *)subunitWithName:(NSString *)fullname {
    MCSubUnit *subunit = [[MCSubUnit alloc] init];
    subunit.fullname=fullname;
    return subunit;
}

#define NAME_KEY @"key for name"
#define POWER_KEY @"key for power"

- (id)initWithCoder:(NSCoder *)aDecoder {
    if (self=[self init]) {
        self.fullname=[aDecoder decodeObjectForKey:NAME_KEY];
        self.power=[aDecoder decodeIntegerForKey:POWER_KEY];
    }
    return self;
}

- (void)encodeWithCoder:(NSCoder *)aCoder {
    [aCoder encodeObject:self.fullname forKey:NAME_KEY];
    [aCoder encodeInteger:self.power forKey:POWER_KEY];
}

- (NSUInteger)hash {
    return self.power^[self.fullname hash];
}

- (BOOL)isEqual:(id)object {
    return self==object || ([object isKindOfClass:self.class] && self.power==[object power] && [self.fullname isEqualToString:[object fullname]]);
}

- (id)copyWithZone:(NSZone *)zone {
    MCSubUnit *unit = [MCSubUnit subunitWithName:self.fullname];
    unit.power=self.power;
    return unit;
}

@end
