//
//  CalculatorButton.m
//  Multi-Calc
//
//  Created by Lee Danilek on 6/24/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "CalculatorButton.h"

@implementation CalculatorButton

- (void)setupTapping {
    [self addTarget:self action:@selector(pressDown) forControlEvents:UIControlEventTouchDown];
    [self addTarget:self action:@selector(touchUp) forControlEvents:UIControlEventTouchCancel];
    [self addTarget:self action:@selector(touchUp) forControlEvents:UIControlEventTouchUpInside];
    [self addTarget:self action:@selector(touchUp) forControlEvents:UIControlEventTouchUpOutside];
    [self addTarget:self action:@selector(touchUp) forControlEvents:UIControlEventTouchDragOutside];
    [self performSelector:@selector(storeColor) withObject:nil afterDelay:1];
}

- (void)touchUp {
    self.pressed=NO;
}

- (void)pressDown {
    self.pressed=YES;
}

- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self setupTapping];
        // Initialization code
    }
    return self;
}

- (id)initWithCoder:(NSCoder *)aDecoder {
    if ([super initWithCoder:aDecoder]) {
        [self setupTapping];
    }
    return self;
}

- (void)storeColor {
    self.storedTitleColor=self.titleLabel.textColor;
}

- (void)setPressed:(BOOL)pressed {
    _pressed=pressed;
    if (pressed) {
        [self setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    } else {
        [self setTitleColor:self.storedTitleColor forState:UIControlStateNormal];
    }
    [self setNeedsDisplay];
}
/*
- (void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event {
    self.pressed=YES;
    [super touchesBegan:touches withEvent:event];
}

- (void)touchesCancelled:(NSSet *)touches withEvent:(UIEvent *)event {
    [super touchesCancelled:touches withEvent:event];
    self.pressed=NO;
}

- (void)touchesEnded:(NSSet *)touches withEvent:(UIEvent *)event {
    [super touchesEnded:touches withEvent:event];
    self.pressed=NO;
}

- (void)touchesMoved:(NSSet *)touches withEvent:(UIEvent *)event {
    [super touchesMoved:touches withEvent:event];
    //self.pressed=YES;
}*/

// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect
{
    CGContextRef context = UIGraphicsGetCurrentContext();
    CGContextBeginPath(context);
    // Drawing code
    BOOL(^large)(double) = ^(double number) {
        int difference = number-0;
        if (difference<0) {
            difference*=-1;
        }
        return (BOOL)(difference>10);
    };
    BOOL(^inRoundedRect)(double,double) = ^(double x, double y) {
        BOOL farFromTopLeft = large(x*y);
        BOOL farFromTopRight = large((rect.size.width-x)*y);
        BOOL farFromBottomLeft = large((rect.size.height-y)*x);
        BOOL farFromBottomRight = large((rect.size.height-y)*(rect.size.width-x));
        return (BOOL)(farFromTopLeft&&farFromBottomLeft&&farFromBottomRight&&farFromTopRight);
    };
    [self drawRect:rect withColor:^UIColor *(double x, double y) {
        UIColor *color;
        //at top, yellow, at bottom orange
        double red = 1;
        double blue= 5;
        //between .5 and 1 in range 0-rect.size.height
        double green = .5+((.5/rect.size.height)*y);
        if (self.pressed) {//center brightest
            green = -4/(rect.size.height*rect.size.height)*(y-rect.size.height/2)*(y-rect.size.height/2)+1;
        }
        color=[UIColor colorWithRed:red green:green blue:blue alpha:1];
        
        return color;
    } if:^BOOL(double x, double y) {
        BOOL draw = inRoundedRect(x,y);
        return draw;
    } irrelevantX:YES];
    
    CGContextFillPath(context);
    CGContextStrokePath(context);
}



@end
