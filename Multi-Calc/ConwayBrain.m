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

@property (strong, nonatomic) NSArray *lifeValues;//array x with objects arrays y with objects bool numbers
@property (strong, nonatomic) NSArray *updatingLifeValues;

@end

@implementation ConwayBrain

@synthesize height=_height;
@synthesize width=_width;

- (id)initWithWidth:(unsigned int)width height:(unsigned int)height {
    if (self=[super init]) {
        self.width=width;
        self.height=height;
        NSMutableArray *mutableX=[[NSMutableArray alloc] initWithCapacity:width];
        for (int x=0; x<width; x++) {
            NSMutableArray *mutableY = [[NSMutableArray alloc] initWithCapacity:height];
            for (int y=0; y<height; y++) {
                [mutableY addObject:[NSNumber numberWithBool:rand()%2]];
            }
            [mutableX addObject:mutableY];
        }
        self.lifeValues=[mutableX copy];
        self.updatingLifeValues=[mutableX copy];
    }
    return self;
}

@synthesize lifeValues=_lifeValues;
@synthesize updatingLifeValues=_updatingLifeValues;

- (BOOL)isAliveX:(int)x Y:(int)y {
    if (x<0) {
        x=self.width;
    } else if (x>self.width) {
        x=0;
    }
    if (y<0) {
        y=self.height;
    } else if (y>self.height) {
        y=0;
    }
    
    return [[[_lifeValues objectAtIndex:x] objectAtIndex:y] boolValue];
}

- (BOOL)displayAliveX:(int)x Y:(int)y {
    return [[[_updatingLifeValues objectAtIndex:x] objectAtIndex:y] boolValue];
}

- (BOOL)usedToBeAliveX:(int)x Y:(int)y {
    return [[[_lifeValues objectAtIndex:x] objectAtIndex:y] boolValue];
}

- (void)update {
    self.lifeValues=[_updatingLifeValues copy];
    NSMutableArray *xArray = [_updatingLifeValues mutableCopy];
    for (int x=0; x<_width; x++) {
        NSMutableArray *yArray = [[xArray objectAtIndex:x] mutableCopy];
        for (int y=0; y<_height; y++) {
            [yArray replaceObjectAtIndex:y withObject:[NSNumber numberWithBool:[self unitShouldBeAliveAtX:x Y:y]]];
        }
        [xArray replaceObjectAtIndex:x withObject:[yArray copy]];
    }
    self.updatingLifeValues=[xArray copy];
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