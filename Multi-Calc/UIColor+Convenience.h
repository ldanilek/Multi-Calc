//
//  UIColor+Convenience.h
//  Multi-Calc
//
//  Created by Lee Danilek on 5/4/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//
#ifdef MULTICALC_MAC
#define UIColor NSColor

@interface NSColor (Convenience)

+ (NSColor *)anyColor;
+ (NSColor *)colorForName:(NSString *)colorName;
- (NSString *)name;
- (BOOL)equalToColor:(NSColor *)color;
- (double)red;
- (double)green;
- (double)blue;

@end

#else

#import <UIKit/UIKit.h>

@interface UIColor (Convenience)

+ (UIColor *)anyColor;
+ (UIColor *)colorForName:(NSString *)colorName;
- (NSString *)name;
- (BOOL)equalToColor:(UIColor *)color;
- (double)red;
- (double)green;
- (double)blue;

@end

#endif
