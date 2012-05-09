//
//  UIViewController+Convenience.h
//  Multi-Calc
//
//  Created by Lee Danilek on 5/8/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface UIViewController (Convenience)

@property (nonatomic, readonly) BOOL portrait;
@property (nonatomic, readonly) BOOL upsideDown;

- (void)orientationNotSupportedAlertWithMessage:(NSString *)message;

@end
