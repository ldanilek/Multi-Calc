//
//  UIColor+Convenience.m
//  Multi-Calc
//
//  Created by Lee Danilek on 5/4/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "UIColor+Convenience.h"

#import "NSArray+Convenience.h"

#ifdef MULTICALC_MAC

+ (NSColor *)anyColor {
    NSSet *allColors = [self colors];
    NSColor *color = [allColors anyObject];
    return color;
}

+ (NSSet *)colors {
    NSArray *allColors = [[self colorNames] allValues];
    allColors =[allColors mixUp];
    return [allColors set];
}

+ (NSDictionary *)colorNames {
    return [NSDictionary dictionaryWithObjectsAndKeys:[UIColor blueColor], @"Blue", [NSColor redColor], @"Red", [NSColor purpleColor], @"Purple", [NSColor greenColor], @"Green", [NSColor orangeColor], @"Orange", [NSColor yellowColor], @"Yellow", [NSColor blackColor], @"Black", [NSColor grayColor], @"Gray", nil];
}

+ (UIColor *)colorForName:(NSString *)colorName {
    if ([[[NSColor colorNames] allKeys] containsObject:colorName]) {
        return [[NSColor colorNames] objectForKey:colorName];
    } else {
        NSLog(@"Unrecognized Color");
        return [NSColor blackColor];
    }
}

- (NSString *)name {
    if ([[NSColor colorNames] allKeysForObject:self].count) {
        return [[[NSColor colorNames] allKeysForObject:self] lastObject];
    } else {
        return @"Black";
    }
}

- (double)red {
    float red;
    [self getRed:&red green:NULL blue:NULL alpha:NULL];
    return red;
}

- (double)green {
    float green;
    [self getRed:NULL green:&green blue:NULL alpha:NULL];
    return green;
}

- (double)blue {
    float blue;
    [self getRed:NULL green:NULL blue:&blue alpha:NULL];
    return blue;
}

- (BOOL)equalToColor:(UIColor *)color {
    return ([self red]==[color red])&&([self green]==[color green])&&([self blue]==[color blue]);
}

#else

@implementation UIColor (Convenience)


+ (UIColor *)anyColor {
    NSSet *allColors = [self colors];
    NSArray *arrayOfColors = [allColors allObjects];
    int randomIndex = rand()%arrayOfColors.count;
    UIColor *color = [arrayOfColors objectAtIndex:randomIndex];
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

- (double)red {
    float red;
    [self getRed:&red green:NULL blue:NULL alpha:NULL];
    return red;
}

- (double)green {
    float green;
    [self getRed:NULL green:&green blue:NULL alpha:NULL];
    return green;
}

- (double)blue {
    float blue;
    [self getRed:NULL green:NULL blue:&blue alpha:NULL];
    return blue;
}

- (BOOL)equalToColor:(UIColor *)color {
    return ([self red]==[color red])&&([self green]==[color green])&&([self blue]==[color blue]);
}

@end

#endif
