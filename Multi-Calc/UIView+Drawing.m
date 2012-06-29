//
//  UIView+Drawing.m
//  Multi-Calc
//
//  Created by Lee Danilek on 6/24/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "UIView+Drawing.h"
#import <objc/runtime.h>

@implementation UIView (Drawing)

static char const *colorBlockKey = "Color block storage key";

- (PointColor)colorBlock {
    PointColor colorBlock = objc_getAssociatedObject(self, colorBlockKey);
    return colorBlock;
}

- (void)setColorBlock:(PointColor)colorBlock {
    objc_setAssociatedObject(self, colorBlockKey, colorBlock, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (void)drawPixelX:(double)x y:(double)y color:(PointColor)pixelColor inContext:(CGContextRef)context {
    UIColor *color = pixelColor(x,y);
    if (color) {
        UIGraphicsPushContext(context);
        CGContextBeginPath(context);
        [color setStroke];
        CGContextAddRect(context, CGRectMake(x, y, .5, .5));
        CGContextStrokePath(context);
        UIGraphicsPopContext();
    }
}

- (void)drawRect:(CGRect)rect withColor:(PointColor)pointColor if:(ConditionalDraw)condition irrelevantX:(BOOL)irrelevantX {
    CGContextRef context= UIGraphicsGetCurrentContext();
    double increment = 1/self.contentScaleFactor;
    CGContextSetLineWidth(context, 1);
    
    
    
    for (double y=0; y<=rect.size.height; y+=increment) {
        UIColor *color = pointColor(self.bounds.size.width/2,y);
        UIGraphicsPushContext(context);
        CGContextBeginPath(context);
        [color setStroke];
        double startX = 0;
        double endX = 0;
        for (double x=0; x<=rect.size.width; x+=increment) {
            if (!startX) {//haven't started yet
                if (condition(x,y)) {
                    startX=x;
                    CGContextMoveToPoint(context, x+.5, y+.5);//move over to stop anti-aliasing
                }
            } else if (!endX) {//hasn't ended yet
                if (!condition(x,y)) {//end
                    endX=x;
                    CGContextAddLineToPoint(context, x+.5, y+.5);
                }
            }
        }
        CGContextStrokePath(context);
        UIGraphicsPopContext();
    }
}

- (void)drawRect:(CGRect)rect withColor:(PointColor)color {
    CGContextRef context= UIGraphicsGetCurrentContext();
    for (double x=0; x<=rect.size.width; x+=.5) {
        for (double y=0; y<=rect.size.height; y+=.5) {
            [self drawPixelX:x y:y color:color inContext:context];
        }
    }
}

@end
