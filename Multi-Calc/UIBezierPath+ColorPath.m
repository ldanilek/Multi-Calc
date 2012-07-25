//
//  UIBezierPath+ColorPath.m
//  Multi-Calc
//
//  Created by Lee Danilek on 7/21/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "UIBezierPath+ColorPath.h"
#import <objc/runtime.h>

@implementation UIBezierPath (ColorPath)

static char const *colorKey = "Color storage key";

- (UIColor *)color {
    UIColor *color = objc_getAssociatedObject(self, colorKey);
    return color;
}

- (void)setColor:(UIColor *)color {
    objc_setAssociatedObject(self, colorKey, color, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (void)colorStroke {
    [self.color setStroke];
    [self colorStroke];//swizzle
}

- (void)colorFill {
    [self.color setFill];
    [self colorFill];
}

@end
