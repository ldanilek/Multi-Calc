//
//  LifeUnitView.m
//  Life Patterns
//
//  Created by Lee Danilek on 12/11/11.
//  Copyright (c) 2011 Hanover High School. All rights reserved.
//

#import "LifeUnitView.h"

@implementation LifeUnitView

@synthesize alive=_black;

- (NSString *)description {
    return [NSString stringWithFormat:@"Life with point:%@, alive:%d", NSStringFromCGPoint(self.frame.origin), (int)self.alive];
}

- (void)setAlive:(BOOL)alive {
    _black=alive;
    self.hidden=!alive;
}

- (BOOL)alive {
    return _black;
}

- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor=[UIColor colorWithRed:0 green:0 blue:.3 alpha:1];
        // Initialization code
    }
    return self;
}

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect
{
    // Drawing code
}
*/

@end
