//
//  main.m
//  Multi-Calc
//
//  Created by Lee Danilek on 1/25/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <Foundation/NSObjCRuntime.h>
#import <objc/message.h>
#import <objc/runtime.h>

#import "MultiCalcAppDelegate.h"
#import "DecimalNumber.h"

static void swizzle(void) {
    //do this to save hours of debugging 6/3/12
    
    Method strokeColor = class_getInstanceMethod([UIBezierPath class], @selector(colorStroke));
    Method stroke = class_getInstanceMethod([UIBezierPath class], @selector(stroke));
    method_exchangeImplementations(strokeColor, stroke);
    
    Method fillColor = class_getInstanceMethod([UIBezierPath class], @selector(colorFill));
    Method fill = class_getInstanceMethod([UIBezierPath class], @selector(fill));
    method_exchangeImplementations(fillColor, fill);
    
    Method oldStringFromNumber = class_getInstanceMethod([NSNumberFormatter class], @selector(stringFromNumber:));
    Method newStringFromNumber = class_getInstanceMethod([NSNumberFormatter class], @selector(filteredStringFromNumber:));
    method_exchangeImplementations(oldStringFromNumber, newStringFromNumber);
    
}

int main(int argc, char *argv[])
{
    swizzle();
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, NSStringFromClass([MultiCalcAppDelegate class]));
    }
}