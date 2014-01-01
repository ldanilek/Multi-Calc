//
//  MultiCalcProtocol.h
//  Multi-Calc
//
//  Created by Lee Danilek on 1/25/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "NSString+ConvenienceString.h"

#pragma mark Utility methods

static int randint(int lower, int higher) {
    int range = higher-lower+1;
    int randomNumber = 0;
    if (range>0) {
        randomNumber = rand()%range+lower;
    } else {
        randomNumber = lower;
    }
    return randomNumber;
};

static double uniform(double lower, double higher) {
    double range = higher-lower+1;
    double randomNumber = 0;
    if (range>0) {
        randomNumber = 1.*rand()/RAND_MAX*range+lower;
    } else {
        randomNumber = lower;
    }
    return randomNumber;
};

static void copyString(NSString *stringToCopy) {
    UIPasteboard *pasteboard = [UIPasteboard generalPasteboard];
    pasteboard.string=stringToCopy;
}

static NSString *pasteString(void) {
    UIPasteboard *pasteboard = [UIPasteboard generalPasteboard];
    return pasteboard.string;
}

static BOOL iOS7() {
    return [[[UIDevice currentDevice] systemVersion] intValue]>=7;
}

#import <AudioToolbox/AudioToolbox.h>

#define THETA @"θ"
@class Setting;

typedef enum {
    SettingTypeBoolean,
    SettingTypeNumber
} EdittingType;


typedef enum {
    BaseSwitch,//convert to binary, then back to letters
    Wrap,//wrap around stick, read down
} CodeType;


#define NEGATIVE @""
/*
@protocol SplitViewBarButtonItemPresenterProtocol <NSObject>

@property (nonatomic, strong) UIBarButtonItem *splitViewBarButtonItem;

@end
 */
#pragma mark - Protocols -

@class Equation;

@protocol EditEquationDelegate <NSObject>

- (void)editEquationViewController:(id)editViewController changedEquation:(Equation *)oldEquation toEquation:(Equation *)newEquation;

@end

#pragma mark - Utilities
/*
static void playSound()
{
    SystemSoundID alertSound;
    NSString *soundFilePath = [[NSBundle mainBundle] pathForResource:@"Basso" ofType:@"aiff"];
    NSURL *soundFileURL = [NSURL URLWithString:soundFilePath];  
    AudioServicesCreateSystemSoundID ((__bridge CFURLRef)soundFileURL, &alertSound);
    AudioServicesPlayAlertSound(alertSound);
    AudioServicesDisposeSystemSoundID(alertSound);
}

static void playGoodSound()
{
    SystemSoundID alertSound;
    NSString *soundFilePath = [[NSBundle mainBundle] pathForResource:@"Blow" ofType:@"aiff"];
    NSURL *soundFileURL = [NSURL URLWithString:soundFilePath];  
    AudioServicesCreateSystemSoundID ((__bridge CFURLRef)soundFileURL, &alertSound);
    AudioServicesPlayAlertSound(alertSound);
    AudioServicesDisposeSystemSoundID(alertSound);
}*/
