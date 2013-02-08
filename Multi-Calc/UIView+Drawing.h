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

- (NSArray *)rect:(CGRect)rect withColor:(PointColor)color;

@property (strong, nonatomic) PointColor colorBlock;
- (NSSet *)rect:(CGRect)rect withColor:(PointColor)pointColor if:(ConditionalDraw)condition;//x irrelevant, vertical gradient. paths as keys, colors as objects

- (void)translate:(CGPoint)translation;
- (void)changeSize:(CGSize)sizeChange;
- (void)setSize:(CGSize)size;

- (CGSize)bottomRight;

@end
