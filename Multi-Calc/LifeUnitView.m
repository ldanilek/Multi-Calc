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
/*
- (void)setAlive:(BOOL)newAlive
{
    _black=newAlive;
    if (_black) {
        self.backgroundColor=[UIColor colorWithRed:0 green:0 blue:0 alpha:.3];
    } else {
        self.backgroundColor=[UIColor clearColor];
    }
}*/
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
        self.backgroundColor=[UIColor colorWithRed:0 green:0 blue:0 alpha:.3];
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
