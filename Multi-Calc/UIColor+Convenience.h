//
//  UIColor+Convenience.h
//  Multi-Calc
//
//  Created by Lee Danilek on 5/4/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface UIColor (Convenience)

+ (UIColor *)anyColor;
+ (UIColor *)colorForName:(NSString *)colorName;
- (NSString *)name;
- (BOOL)equalToColor:(UIColor *)color;

@end
