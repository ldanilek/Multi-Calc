//
//  ConwayDrawView.m
//  Multi-Calc
//
//  Created by Lee Danilek on 3/2/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "ConwayDrawView.h"
#import "ConwayBrain.h"

@interface ConwayDrawView()

@property (nonatomic) double unitHeight;
@property (nonatomic) double unitWidth;

@property (nonatomic, strong) ConwayBrain *brain;

@property (nonatomic, weak) NSTimer *lifeTimer;

@end

@implementation ConwayDrawView

- (void)reLoadLife:(UITapGestureRecognizer *)tapgr {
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
        self.framesPerSecond=framesPerSecond;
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

- (void)elipseX:(double)x y:(double)y alive:(BOOL)currentlyAlive atContext:(CGContextRef)context {
    if (currentlyAlive) {
        UIGraphicsPushContext(context);
        CGContextBeginPath(context);
        [_liveColor setStroke];
        
        CGRect frameRect = CGRectMake(x*_unitWidth, y*_unitHeight, _unitWidth, _unitHeight);
        CGContextAddRect(context, frameRect);
        
        CGContextStrokePath(context);
        UIGraphicsPopContext();
    }
}

@synthesize framesPerSecond=_framesPerSecond;

- (void)stop {
    [self.lifeTimer invalidate];
}

- (void)life:(NSTimer *)timer {
    [self setNeedsDisplay];
}

- (void)go {
    self.lifeTimer = [NSTimer scheduledTimerWithTimeInterval:1/_framesPerSecond target:self selector:@selector(life:) userInfo:nil repeats:YES];
}

// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect
{
    CGContextRef context = UIGraphicsGetCurrentContext();
    CGContextSetLineWidth(context, 2);
    for (unsigned int x=0; x<_width; x++) {
        for (unsigned int y=0; y<_height; y++) {
            [self elipseX:x y:y alive:[self.brain displayAliveX:x Y:y] atContext:context];
        }
    }
    [self.brain update];
    // Drawing code
}


@end
