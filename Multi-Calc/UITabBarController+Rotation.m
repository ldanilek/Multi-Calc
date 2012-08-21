//
//  UITabBarController+Rotation.m
//  Multi-Calc
//
//  Created by Lee Danilek on 7/6/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "UITabBarController+Rotation.h"

@implementation UITabBarController (Rotation)

- (BOOL)shouldAutorotate {
    return YES;
    //return NO;
}

#ifdef __IPHONE_6_0

- (NSUInteger)supportedInterfaceOrientations {
    //return UIInterfaceOrientationMaskAll;
    return UIInterfaceOrientationMaskAll;
}
#endif


@end
