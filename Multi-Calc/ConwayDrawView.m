//
//  ConwayDrawView.m
//  Multi-Calc
//
//  Created by Lee Danilek on 3/2/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "ConwayDrawView.h"
#import "ConwayBrain.h"
#import "UIBezierPath+ColorPath.h"

@interface ConwayDrawView()

@property (nonatomic) double unitHeight;
@property (nonatomic) double unitWidth;

@property (nonatomic, strong) ConwayBrain *brain;

@property (nonatomic, weak) NSTimer *lifeTimer;

@end

@implementation ConwayDrawView

- (void)reLoadLife {
    [self stop];
    self.brain=nil;
    [self go];
}

@synthesize lifeTimer=_lifeTimer;

@synthesize wraps=_wraps;

@synthesize brain=_brain;

- (ConwayBrain *)brain {
    if (!_brain) {
        _brain=[[ConwayBrain alloc] initWithWidth:self.width height:self.height];
        _brain.wrap=self.wraps;
    }
    return _brain;
}

- (id)initWithFrame:(CGRect)frame width:(unsigned int)width height:(unsigned int)height framesPerSecond:(double)framesPerSecond
{
    self = [super initWithFrame:frame];
    if (self) {
        self.framesPerSecond=framesPerSecond;//100
        self.width=width;
        self.height=height;
        self.unitWidth=frame.size.width/(double)width;
        self.unitHeight=frame.size.height/(double)height;
        // Initialization code
    }
    return self;
}

- (void)setWraps:(BOOL)wraps {
    self.brain.wrap=wraps;
    _wraps=wraps;
}

@synthesize unitWidth=_unitWidth;
@synthesize unitHeight=_unitHeight;

@synthesize width=_width;
@synthesize height=_height;

@synthesize liveColor=_liveColor;

@synthesize framesPerSecond=_framesPerSecond;

- (void)stop {
    [self.lifeTimer invalidate];
}

- (void)life:(NSTimer *)timer {
    [self setNeedsDisplay];
}

- (void)go {
    self.lifeTimer = [NSTimer scheduledTimerWithTimeInterval:1/self.framesPerSecond target:self selector:@selector(life:) userInfo:nil repeats:YES];
}

- (UIBezierPath *)path {
    if (!_path) {
        _path=[UIBezierPath bezierPath];
        _path.color=self.liveColor;
        _path.lineWidth=2;
    }
    return _path;
}

// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect
{
    double width = self.unitWidth;
    double height = self.unitHeight;
    for (unsigned int x=0; x<_width; x++) {
        for (unsigned int y=0; y<_height; y++) {
            if ([self.brain displayAliveX:x Y:y]) {
                [self.path moveToPoint:CGPointMake(x*width, y*height)];
                [self.path addLineToPoint:CGPointMake(x*width+width, y*height)];
                [self.path addLineToPoint:CGPointMake(x*width+width, y*height+height)];
                [self.path addLineToPoint:CGPointMake(x*width, y*height+height)];
                [self.path closePath];
            }
        }
    }
    
    [self.path fill];
    [self.path removeAllPoints];
    
    [self.brain update];//need to do it right after draw
}


@end
