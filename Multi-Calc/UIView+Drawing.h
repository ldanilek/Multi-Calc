//
//  UIView+Drawing.h
//  Multi-Calc
//
//  Created by Lee Danilek on 6/24/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>
typedef UIColor *(^PointColor)(double,double);
typedef BOOL(^ConditionalDraw)(double,double);

@interface UIView (Drawing)

- (void)drawRect:(CGRect)rect withColor:(PointColor)color;

@property (strong, nonatomic) PointColor colorBlock;
- (void)drawRect:(CGRect)rect withColor:(PointColor)pointColor if:(ConditionalDraw)condition irrelevantX:(BOOL)irrelevantX;

@end
