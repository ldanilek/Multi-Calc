//
//  UIColor+Convenience.m
//  Multi-Calc
//
//  Created by Lee Danilek on 5/4/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "UIColor+Convenience.h"

#import "NSArray+Convenience.h"

@implementation UIColor (Convenience)


+ (UIColor *)anyColor {
    NSSet *allColors = [self colors];
    UIColor *color = [allColors anyObject];
    return color;
}

+ (NSSet *)colors {
    NSArray *allColors = [[self colorNames] allValues];
    allColors =[allColors mixUp];
    return [allColors set];
}

+ (NSDictionary *)colorNames {
    return [NSDictionary dictionaryWithObjectsAndKeys:[UIColor blueColor], @"Blue", [UIColor redColor], @"Red", [UIColor purpleColor], @"Purple", [UIColor greenColor], @"Green", [UIColor orangeColor], @"Orange", [UIColor yellowColor], @"Yellow", [UIColor blackColor], @"Black", [UIColor grayColor], @"Gray", nil];
}

+ (UIColor *)colorForName:(NSString *)colorName {
    if ([[[UIColor colorNames] allKeys] containsObject:colorName]) {
        return [[UIColor colorNames] objectForKey:colorName];
    } else {
        NSLog(@"Unrecognized Color");
        return [UIColor blackColor];
    }
}

- (NSString *)name {
    if ([[UIColor colorNames] allKeysForObject:self].count) {
        return [[[UIColor colorNames] allKeysForObject:self] lastObject];
    } else {
        return @"Black";
    }
}

@end
