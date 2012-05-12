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

#define DIVIDEBYZEROERROR @"Divide By Zero"
#define BLANKINPUTERROR @"No Input"
#define OVERFLOWERROR @"Overflow"
#define COMPLEXERROR @"Complex Error"
#define DOMAINERROR @"Domain Error"
#define INVALIDINPUT @"Invalid Input"

#define PASTEBOARD_NAME @"Multi-Calc Pasteboard"

#import <AudioToolbox/AudioToolbox.h>

#define THETA @"θ"



@class Setting;

typedef enum {
    YesNO,
    Number
} EdittingType;



typedef enum {
    BaseSwitch,//convert to binary, then back to letters
    Wrap,//wrap around stick, read down
} CodeType;



#import "NSNumber+ExpressionNumber.h"



#define NEGATIVE @"@%!"
/*
@protocol SplitViewBarButtonItemPresenterProtocol <NSObject>

@property (nonatomic, strong) UIBarButtonItem *splitViewBarButtonItem;

@end
 */
#pragma mark - Protocols -

@protocol ProgramBrainProtocol <NSObject>

@required
@property (retain, nonatomic) NSArray *inputs;//strings
@property (retain, nonatomic) NSArray *outputs;//strings
@property (nonatomic, strong, readonly) NSArray *inputTitles;
@property (nonatomic, strong, readonly) NSArray *outputTitles;
@property (retain, nonatomic, readonly) NSString *formula;
@property (retain, nonatomic, readonly) NSString *name;//Must be short (navigation controller)
@property (retain, nonatomic, readonly) NSArray *quikComputingValues;
@property (nonatomic, readonly) BOOL onlyOneInput;

- (void)compute;

@end

@protocol MenuProtocol <NSObject>

- (void)playSound;
- (void)playGoodSound;

@end

@class Equation;

@protocol EditEquationDelegate <NSObject>

- (void)editEquationViewController:(id)editViewController changedEquation:(Equation *)oldEquation toEquation:(Equation *)newEquation;

@end

#pragma mark - Utilities
static void vibrate()
{
    AudioServicesPlaySystemSound (kSystemSoundID_Vibrate);
}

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
}
