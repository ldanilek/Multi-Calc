//
//  ConwayBrain.m
//  Multi-Calc
//
//  Created by Lee Danilek on 3/2/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "ConwayBrain.h"

@interface ConwayBrain()

- (BOOL)unitShouldBeAliveAtX:(int)x Y:(int)y;
- (BOOL)isAliveX:(int)x Y:(int)y;

@property (strong, nonatomic) NSMutableArray *lifeValues;//array x y (Booleans reading left to right top to bototm like a book
@property (strong, nonatomic) NSMutableArray *updatingLifeValues;

@end

@implementation ConwayBrain

@synthesize height=_height;
@synthesize width=_width;

- (id)initWithWidth:(unsigned int)width height:(unsigned int)height {
    if (self=[super init]) {
        self.width=width;
        self.height=height;
        NSMutableArray *mutable=[[NSMutableArray alloc] initWithCapacity:width*height];
        for (int coord=0; coord<width*height; coord++) {
            [mutable addObject:[NSNumber numberWithBool:rand()%2]];
        }
        self.lifeValues=[mutable mutableCopy];
        self.updatingLifeValues=[mutable mutableCopy];
    }
    return self;
}
@synthesize wrap=_wrap;

@synthesize lifeValues=_lifeValues;
@synthesize updatingLifeValues=_updatingLifeValues;

- (NSNumber *)lifeValuesX:(int)x Y:(int)y {
    int index=y*_width+x;
    return [_lifeValues objectAtIndex:index];
}

- (BOOL)isAliveX:(int)x Y:(int)y {
    if (_wrap) {
        if (x<0) {
            x=self.width-1;
        } else if (x>=self.width) {
            x=0;
        }
        if (y<0) {
            y=self.height-1;
        } else if (y>=self.height) {
            y=0;
        }
    } else {
        if (x<0) {
            return NO;
        } else if (x>=self.width) {
            return NO;
        }
        if (y<0) {
            return NO;
        } else if (y>=self.height) {
            return NO;
        }
    }
    
    return [[self lifeValuesX:x Y:y] boolValue];
}

- (BOOL)displayAliveX:(int)x Y:(int)y {
    return [[self lifeValuesX:x Y:y] boolValue];
}
- (void)update {
    for (int coord=0; coord<_width*_height; coord++) {
        int y=floor(coord/_width);
        int x=coord-y*_width;
        [_updatingLifeValues replaceObjectAtIndex:coord withObject:[NSNumber numberWithBool:[self unitShouldBeAliveAtX:x Y:y]]];
    }
    self.lifeValues=[self.updatingLifeValues mutableCopy];
}

- (BOOL)unitShouldBeAliveAtX:(int)x Y:(int)y {
    
    int surrounding = 0;
    
    if ([self isAliveX:x-1 Y:y-1])surrounding++;
    if ([self isAliveX:x Y:y-1])surrounding++;
    if ([self isAliveX:x+1 Y:y-1])surrounding++;
    if ([self isAliveX:x-1 Y:y])surrounding++;
    if (surrounding==4) return NO;
    if ([self isAliveX:x+1 Y:y])surrounding++;
    if (surrounding==4) return NO;
    if ([self isAliveX:x-1 Y:y+1])surrounding++;
    if (surrounding==4) return NO;
    
    BOOL currentUnitAlive = [self isAliveX:x Y:y];
    
    if (currentUnitAlive) {
        if ([self isAliveX:x Y:y+1])surrounding++;
        if (surrounding==0) return NO;
        if (surrounding==4) return NO;
        if ([self isAliveX:x+1 Y:y+1])surrounding++;
        if (surrounding==1) return NO;
        if (surrounding==4) return NO;
        return YES;
    } else {
        if (surrounding==0) return NO;
        if ([self isAliveX:x Y:y+1])surrounding++;
        if (surrounding==1) return NO;
        if (surrounding==4) return NO;
        if ([self isAliveX:x+1 Y:y+1])surrounding++;
        if (surrounding==3) return YES;
        return NO;
    }
    NSLog(@"Something went wrong");
    [NSException raise:NSInvalidSendPortException format:@"Hi there!"];
}

@end