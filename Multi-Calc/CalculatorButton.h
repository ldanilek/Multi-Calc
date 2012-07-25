//
//  CalculatorButton.h
//  Multi-Calc
//
//  Created by Lee Danilek on 6/24/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "UIView+Drawing.h"

@interface CalculatorButton : UIButton

@property (nonatomic) BOOL pressed;
@property UIColor *storedTitleColor;
@property (nonatomic, strong) NSSet *pathsNotPressed;//for lazy instantiation
@property (nonatomic, strong) NSSet *pathsPressed;//key path object color

@end
