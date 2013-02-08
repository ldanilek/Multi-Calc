//
//  UIView+Drawing.m
//  Multi-Calc
//
//  Created by Lee Danilek on 6/24/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//
#import "UIBezierPath+ColorPath.h"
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

- (UIBezierPath *)pixelX:(double)x y:(double)y color:(PointColor)pixelColor {
    UIColor *color = pixelColor(x,y);
    UIBezierPath *path;
    if (color) {
        path=[UIBezierPath bezierPathWithRect:CGRectMake(x, y, 1/self.contentScaleFactor, 1/self.contentScaleFactor)];
        path.color=color;
    }
    return path;
}

- (NSSet *)rect:(CGRect)rect withColor:(PointColor)pointColor if:(ConditionalDraw)condition {
    NSMutableSet *paths = [NSMutableSet set];
    double increment = 1/self.contentScaleFactor;
    
    for (double y=0; y<=rect.size.height; y+=increment) {
        UIColor *color = pointColor(self.bounds.size.width/2,y);
        UIBezierPath *line = [UIBezierPath bezierPath];
        line.color=color;
        [line setLineWidth:increment];
        double startX = 0;
        double endX = 0;
        for (double x=0; x<=rect.size.width; x+=increment) {
            if (!startX) {//haven't started yet
                if (condition(x,y)) {
                    startX=x;
                    [line moveToPoint:CGPointMake(x+.5, y+increment/2)];//move over to stop anti-aliasing
                }
            } else if (!endX) {//hasn't ended yet
                if (!condition(x,y)) {//end
                    endX=x;
                    [line addLineToPoint:CGPointMake(x+.5, y+increment/2)];
                }
            }
        }
        [paths addObject:line];
    }
    return [paths copy];
}

- (NSArray *)rect:(CGRect)rect withColor:(PointColor)color {
    NSMutableArray *pixels = [NSMutableArray array];
    for (double x=0; x<=rect.size.width; x+=.5) {
        for (double y=0; y<=rect.size.height; y+=.5) {
            [pixels addObject:[self pixelX:x y:y color:color]];
        }
    }
    return [pixels copy];
}

- (void)translate:(CGPoint)translation {
    CGRect frame = self.frame;
    frame.origin.x+=translation.x;
    frame.origin.y+=translation.y;
    self.frame=frame;
}

- (void)setSize:(CGSize)size {
    CGRect frame = self.frame;
    frame.size=size;
    self.frame=frame;
}

- (void)changeSize:(CGSize)sizeChange {
    CGRect frame = self.frame;
    frame.size.height+=sizeChange.height;
    frame.size.width+=sizeChange.width;
    self.frame=frame;
}

- (CGSize)bottomRight {
    return CGSizeMake(self.frame.origin.x+self.frame.size.width, self.frame.origin.y+self.frame.size.height);
}

@end
