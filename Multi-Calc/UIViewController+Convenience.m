//
//  UIViewController+Convenience.m
//  Multi-Calc
//
//  Created by Lee Danilek on 5/8/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "UIViewController+Convenience.h"

@implementation UIViewController (Convenience)

- (BOOL)portrait {
    UIDeviceOrientation orientation = [[UIDevice currentDevice] orientation];
    BOOL portrait = (orientation == UIDeviceOrientationPortrait)||(orientation == UIDeviceOrientationFaceDown)||(orientation==UIDeviceOrientationFaceUp)||(orientation==UIDeviceOrientationUnknown);
    return portrait;
}

- (BOOL)upsideDown {
    UIDeviceOrientation orientation = [[UIDevice currentDevice] orientation];
    BOOL portrait = (orientation == UIDeviceOrientationPortraitUpsideDown);
    return portrait;
}

- (void)orientationNotSupportedAlertWithMessage:(NSString *)message {
    UIAlertView *alertView = [[UIAlertView alloc] initWithTitle:@"Orientation not Supported" message:message delegate:self cancelButtonTitle:@"Ok" otherButtonTitles:nil];
    [alertView show];
}

@end
