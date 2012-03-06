//
//  ConwayDrawView.h
//  Multi-Calc
//
//  Created by Lee Danilek on 3/2/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface ConwayDrawView : UIView

@property (nonatomic) BOOL wraps;
@property (nonatomic) unsigned int width;
@property (nonatomic) unsigned int height;
@property (nonatomic) double framesPerSecond;
- (void)stop;
- (void)go;
- (id)initWithFrame:(CGRect)frame width:(unsigned int)width height:(unsigned int)height framesPerSecond:(double)framesPerSecond;

@property (nonatomic, strong) UIColor *deadColor;
@property (nonatomic, strong) UIColor *liveColor;

@end
