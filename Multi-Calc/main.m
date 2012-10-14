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
    Method addDecimalSwizzled = class_getInstanceMethod([NSDecimalNumber class],@selector(addDecimal:));
    Method oldAddDecimal = class_getInstanceMethod([NSDecimalNumber class],@selector(decimalNumberByAdding:));
    method_exchangeImplementations(addDecimalSwizzled,oldAddDecimal);
    Method subtractDecimalSwizzled = class_getInstanceMethod([NSDecimalNumber class], @selector(subtractDecimal:));
    Method oldSubtract = class_getInstanceMethod([NSDecimalNumber class], @selector(decimalNumberBySubtracting:));
    method_exchangeImplementations(subtractDecimalSwizzled, oldSubtract);
    Method multiplyNew = class_getInstanceMethod([NSDecimalNumber class], @selector(decimalNumberByMultiplyingBy:));
    Method multiplyOld = class_getInstanceMethod([NSDecimalNumber class], @selector(multiplyDecimal:));
    method_exchangeImplementations(multiplyNew, multiplyOld);
    Method newDivide = class_getInstanceMethod([NSDecimalNumber class], @selector(divideDecimal:));
    Method oldDivide = class_getInstanceMethod([NSDecimalNumber class], @selector(decimalNumberByDividingBy:));
    method_exchangeImplementations(newDivide, oldDivide);
    Method newPower = class_getInstanceMethod([NSDecimalNumber class], @selector(powerDecimal:));
    Method oldPower = class_getInstanceMethod([NSDecimalNumber class], @selector(decimalNumberByRaisingToPower:));
    method_exchangeImplementations(newPower, oldPower);
    Method oldZero = class_getClassMethod([NSDecimalNumber class], @selector(zero));
    Method newZero = class_getClassMethod([NSDecimalNumber class], @selector(zeroSwizzle));
    method_exchangeImplementations(oldZero, newZero);
    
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