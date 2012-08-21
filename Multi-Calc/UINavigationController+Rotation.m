//
//  UINavigationController+Rotation.m
//  Multi-Calc
//
//  Created by Lee Danilek on 7/7/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "UINavigationController+Rotation.h"

@implementation UINavigationController (Rotation)

- (BOOL)shouldAutorotate {
    return YES;
}

#ifdef __IPHONE_6_0

- (NSUInteger)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskAll;
}

#endif

@end
