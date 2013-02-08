//
//  ConwayBrain.m
//  Multi-Calc
//
//  Created by Lee Danilek on 3/2/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "ConwayBrain.h"

@interface ConwayBrain()

@property (strong, nonatomic) NSMutableArray *lifeValues;//array x y (Booleans reading left to right top to bottom like a book)
@property (strong, nonatomic) NSMutableArray *neighborCounts;//array of ints indicating neighbor counts

@end

@implementation ConwayBrain

- (void)setGeneration:(unsigned int)generation {
    while (_generation<self.generation) {
        [self update];
    }
    _generation = generation;
}

@synthesize height=_height;
@synthesize width=_width;

- (id)initWithWidth:(unsigned short)width height:(unsigned short)height {
    if (self=[super init]) {
        self.width=width;
        self.height=height;
        self.lifeValues = [[NSMutableArray alloc] initWithCapacity:width*height];
        for (int coord=0; coord<width*height; coord++) {
            [self.lifeValues addObject:[NSNumber numberWithBool:rand()%2]];
        }
    }
    return self;
}

@synthesize lifeValues=_lifeValues;
@synthesize neighborCounts=_neighborCounts;

- (BOOL)livingAtX:(int)x Y:(int)y {
    int index=[self indexForX:x y:y];
    return [[_lifeValues objectAtIndex:index] boolValue];
}

- (BOOL)displayAliveX:(short)x Y:(short)y {
    return [self livingAtX:x Y:y];
}

- (unsigned short)indexForX:(short)x y:(short)y {
    return y*_width+x;
}

- (void)coordForIndex:(unsigned short)index x:(short *)x y:(short *)y {
    *x = index%_width;
    *y = index/_width;
}

static int wrapMod(short x, short n) {
    int mod = x % n;
    while (mod<0) {
        mod+=n;
    }
    return mod;
}

- (void)update {
    
    self.generation++;
    
    _neighborCounts = [NSMutableArray arrayWithCapacity:_width*_height];
    for (int coord=0; coord<_width*_height; coord++) {
        if ([[_lifeValues objectAtIndex:coord] boolValue]) {
            short x;
            short y;
            [self coordForIndex:coord x:&x y:&y];
            short up = wrapMod(y-1, _height);
            short down = wrapMod(y+1, _height);
            short left = wrapMod(x-1, _width);
            short right = wrapMod(x+1, _width);
            
            [self incrementNeighborCountAtX:left y:up];
            [self incrementNeighborCountAtX:x y:up];
            [self incrementNeighborCountAtX:right y:up];
            [self incrementNeighborCountAtX:left y:y];
            [self incrementNeighborCountAtX:right y:y];
            [self incrementNeighborCountAtX:left y:down];
            [self incrementNeighborCountAtX:x y:down];
            [self incrementNeighborCountAtX:right y:down];
        }
    }
    
    NSNumber *dead = [NSNumber numberWithBool:NO];
    NSNumber *alive = [NSNumber numberWithBool:YES];
    
    for (int coord = 0; coord<_width*_height; coord++) {
        if (_neighborCounts.count>coord) {
            unsigned short neighbors = [[_neighborCounts objectAtIndex:coord] unsignedShortValue];
            if (neighbors<=1 || neighbors>=4) {
                [_lifeValues replaceObjectAtIndex:coord withObject:dead];
            } else if (neighbors==3) {
                [_lifeValues replaceObjectAtIndex:coord withObject:alive];
            }
        }
    }
}

- (void)incrementNeighborCountAtX:(short)x y:(short)y {
    int index = [self indexForX:x y:y];
    while (index>=[_neighborCounts count]) {
        [_neighborCounts addObject:[NSNumber numberWithUnsignedShort:0]];
    }
    NSNumber *current = [_neighborCounts objectAtIndex:index];
    NSNumber *new = [NSNumber numberWithUnsignedShort:[current unsignedShortValue]+1];
    [_neighborCounts replaceObjectAtIndex:index withObject:new];
}

@end