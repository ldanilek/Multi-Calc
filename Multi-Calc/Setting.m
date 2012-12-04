//
//  Setting.m
//  Calculator
//
//  Created by Lee Danilek on 10/7/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "Setting.h"
#import "Variables.h"

@implementation Setting

@synthesize type=_type;
@synthesize name=_name;
@synthesize value=_value;


+ (Setting *)settingFromArray:(NSArray *)array
{
    Setting *setting = [[Setting alloc] init];
    setting.name=[array objectAtIndex:0];
    setting.type=SettingTypeBoolean;
    if ([(NSNumber *)[array objectAtIndex:1] intValue]) setting.type=SettingTypeNumber;
    setting.value=[[array objectAtIndex:2] doubleValue];
    return setting;
}

+ (NSArray *)arrayFromSetting:(Setting *)setting
{
    NSArray *array = [[NSArray alloc] init];
    array =[array arrayByAddingObject:setting.name];
    EdittingType type = setting.type;
    NSNumber *typeNumber = nil;
    switch (type) {
        case SettingTypeBoolean:
            typeNumber = [NSNumber numberWithInt:0];
            break;
            
        case SettingTypeNumber:
            typeNumber = [NSNumber numberWithInt:1];
            break;
            
        default:
            break;
    }
    array = [array arrayByAddingObject:typeNumber];
    double valueDouble = setting.value;
    NSNumber *value = [NSNumber numberWithDouble:valueDouble];
    array = [array arrayByAddingObject:value];
    return array;
}

+ (Setting *)resetSettingForTitle:(NSString *)title
{
    Setting *setting = [[Setting alloc] init];
    setting.name=title;
    if ([title isEqualToString:@"Radians"]) {
        setting.value=NO;
        setting.type=SettingTypeBoolean;
    } else if ([title isEqualToString:@"Metric"]) {
        setting.value=YES;
        setting.type=SettingTypeBoolean;
    } else if ([title isEqualToString:@"Table Increment"]) {
        setting.value=1;
        setting.type=SettingTypeNumber;
    } else if ([title isEqualToString:@"Table Minimum"]) {
        setting.value=1;//custom input is zero to start with
        setting.type=SettingTypeNumber;
    } else if ([title isEqualToString:@"Table Maximum"]) {
        setting.value=100;
        setting.type=SettingTypeNumber;
    } else if ([title isEqualToString:@"Round Decimal Place"]) {
        setting.value=4;
        setting.type=SettingTypeNumber;
    } else if ([title isEqualToString:@"Decimal Place Value"]) {
        setting.value=7;
        setting.type=SettingTypeNumber;
    } else if ([title isEqualToString:@"T Min"]) {
        setting.value=-20;
        setting.type=SettingTypeNumber;
    } else if ([title isEqualToString:@"T Max"]) {
        setting.value=20;
        setting.type=SettingTypeNumber;
    } else if ([title isEqualToString:@"T Increment"]) {
        setting.value=.01;
        setting.type=SettingTypeNumber;
    } else if ([title isEqualToString:@"Min θ"]) {
        setting.value=0;
        setting.type=SettingTypeNumber;
    } else if ([title isEqualToString:@"Max θ"]) {
        setting.value=M_PI*2;
        setting.type=SettingTypeNumber;
    } else if ([title isEqualToString:@"θ Increment"]) {
        setting.value=.01;
        setting.type=SettingTypeNumber;
    } else if ([title isEqualToString:@"Shake for Settings"]) {
        setting.value=YES;
        setting.type=SettingTypeBoolean;
    } else if ([title isEqualToString:@"Shake Sensitivity"]) {
        setting.value=5;
        setting.type=SettingTypeNumber;
    } else if ([title isEqualToString:LIFEBACKGROUNDACTIVATED]) {
        setting.value=1;
        setting.type=SettingTypeBoolean;
    } else if ([title isEqualToString:CONWAYWRAPS]) {
        setting.value=1;
        setting.type=SettingTypeBoolean;
    } else if ([title equals:@"Reverse Polish Notation"]) {
        setting.value=0;
        setting.type=SettingTypeBoolean;
    } else if ([title isEqualToString:GO_TO_POPULAR_OPTION]) {
        setting.value=1;
        setting.type=SettingTypeBoolean;
    } else if ([title isEqualToString:DISABLE_AUTO_SLEEP]) {
        setting.value=0;
        setting.type=SettingTypeBoolean;
    } else if ([title isEqualToString:GRAPHING3D]) {
        setting.value=0;
        setting.type=SettingTypeBoolean;
    }
    else if ([title isEqualToString:SIG_FIGS_SETTING]) {
        setting.value=0;
        setting.type=SettingTypeBoolean;
    }else {
        abort();
    }
    [[NSUserDefaults standardUserDefaults] setObject:[self arrayFromSetting:setting] forKey:title];
    return setting;
}

+ (NSArray *)settingTitles
{
    return [NSArray arrayWithObjects:@"Radians", @"Metric", @"Table Increment", @"Table Maximum", @"Table Minimum", @"Round Decimal Place", @"Decimal Place Value", @"T Min", @"T Max", @"T Increment", @"Min θ", @"Max θ", @"θ Increment", @"Shake for Settings", LIFEBACKGROUNDACTIVATED, CONWAYWRAPS, @"Reverse Polish Notation", GO_TO_POPULAR_OPTION, DISABLE_AUTO_SLEEP, nil];
}

+ (Setting *)settingForTitle:(NSString *)title
{
    NSArray *settingArray = [[NSUserDefaults standardUserDefaults] objectForKey:title];
    if (!settingArray) {
        return [self resetSettingForTitle:title];
    }
    return [self settingFromArray:settingArray];
}

+ (double)valueForSettingTitle:(NSString *)settingTitle {
    return [self settingForTitle:settingTitle].value;
}

+ (void)setSetting:(Setting *)setting {
    NSString *name =setting.name;
    NSArray *settingArray = [self arrayFromSetting:setting];
    [[NSUserDefaults standardUserDefaults] setObject:settingArray forKey:name];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

#define RESET_SETTINGS 20
#define NUMBER_PROB 70

+ (void)resetAllSettings {
    NSArray *settingTitles = [self settingTitles];
    for (NSString *setting in settingTitles) {
        [self resetSettingForTitle:setting];
    }
}

+ (void)messUpSettings
{
    int (^randomBetween)(int, int) = ^(int lower, int higher) {
        int range = higher-lower+1;
        int randomNumber = 0;
        if (range>0) {
            randomNumber = rand()%range+lower;
        } else {
            randomNumber = lower;
        }
        return randomNumber;
    };
    int random;
    NSArray *settingTitles = [self settingTitles];
    for (NSString *setting in settingTitles) {
        random = randomBetween(0,100);
        Setting *fullSetting = [[Setting alloc] init];
        EdittingType type = SettingTypeBoolean;
        if (random<NUMBER_PROB) type=SettingTypeNumber;
        double value = randomBetween(0,1);
        if (random<NUMBER_PROB) value = randomBetween(-30,30);
        fullSetting.name = setting;
        fullSetting.type = type;
        fullSetting.value = value;
        [self setSetting:fullSetting];
    }
}

+ (void)messUpStuff
{
    [Variables messUpVariables];
    [Variables setPassword];
    [Setting messUpSettings];
}

- (id)init
{
    self = [super init];
    if (self) {
        self.type=SettingTypeBoolean;
        self.value=YES;
        self.name=@"Untitled";
        // Initialization code here.
    }
    
    return self;
}

@end
