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
    setting.type=YesNO;
    if ([[array objectAtIndex:1] intValue]) setting.type=Number;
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
        case YesNO:
            typeNumber = [NSNumber numberWithInt:0];
            break;
            
        case Number:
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
        setting.value=YES;
        setting.type=YesNO;
    } else if ([title isEqualToString:@"Metric"]) {
        setting.value=YES;
        setting.type=YesNO;
    } else if ([title isEqualToString:@"Variables Enabled"]) {
        setting.value=YES;
        setting.type=YesNO;
    } else if ([title isEqualToString:@"Constants Enabled"]) {
        setting.value=YES;
        setting.type=YesNO;
    } else if ([title isEqualToString:@"Secrets Enabled"]) {
        setting.value=YES;
        setting.type=YesNO;
    } else if ([title isEqualToString:@"Table Increment"]) {
        setting.value=1;
        setting.type=Number;
    } else if ([title isEqualToString:@"Table Minimum"]) {
        setting.value=-10;
        setting.type=Number;
    } else if ([title isEqualToString:@"Table Maximum"]) {
        setting.value=10;
        setting.type=Number;
    } else if ([title isEqualToString:@"Basic Auto-Calculate"]) {
        setting.value=NO;
        setting.type=YesNO;
    } else if ([title isEqualToString:@"Advanced Auto-Calculate"]) {
        setting.value=NO;
        setting.type=YesNO;
    } else if ([title isEqualToString:@"Round Decimal Place"]) {
        setting.value=2;
        setting.type=Number;
    } else if ([title isEqualToString:@"Decimal Place Value"]) {
        setting.value=5;
        setting.type=Number;
    } else if ([title isEqualToString:@"T Min"]) {
        setting.value=-20;
        setting.type=Number;
    } else if ([title isEqualToString:@"T Max"]) {
        setting.value=20;
        setting.type=Number;
    } else if ([title isEqualToString:@"T Increment"]) {
        setting.value=.01;
        setting.type=Number;
    } else if ([title isEqualToString:@"Min θ"]) {
        setting.value=0;
        setting.type=Number;
    } else if ([title isEqualToString:@"Max θ"]) {
        setting.value=M_PI*4;
        setting.type=Number;
    } else if ([title isEqualToString:@"θ Increment"]) {
        setting.value=.01;
        setting.type=Number;
    } else if ([title isEqualToString:@"Scale"]) {
        setting.value=.5;
        setting.type=Number;
    } else if ([title isEqualToString:@"Y Scale"]) {
        setting.value=1;
        setting.type=Number;
    } else if ([title isEqualToString:@"Shake for Settings"]) {
        setting.value=YES;
        setting.type=YesNO;
    } else if ([title isEqualToString:@"Shake Sensitivity"]) {
        setting.value=5;
        setting.type=Number;
    } else if ([title isEqualToString:FRAMESPERSECOND]) {
        setting.value=10;
        setting.type=Number;
    } else if ([title isEqualToString:LIFEBACKGROUNDACTIVATED]) {
        setting.value=1;
        setting.type=YesNO;
    } else if ([title isEqualToString:LIFEWIDTH]) {
        setting.value=60;
        setting.type=Number;
    } else if ([title isEqualToString:LIFEHEIGHT]) {
        setting.value=80;
        setting.type=Number;
    } else if ([title isEqualToString:CONWAYWRAPS]) {
        setting.value=1;
        setting.type=YesNO;
    } else {
        abort();
    }
    [[NSUserDefaults standardUserDefaults] setObject:[self arrayFromSetting:setting] forKey:title];
    return setting;
}

+ (NSArray *)settingTitles
{
    return [NSArray arrayWithObjects:@"Radians", @"Metric", @"Constants Enabled", @"Variables Enabled", @"Secrets Enabled", @"Table Increment", @"Table Maximum", @"Table Minimum", @"Basic Auto-Calculate", @"Advanced Auto-Calculate", @"Round Decimal Place", @"Decimal Place Value", @"T Min", @"T Max", @"T Increment", @"Axes", @"Min θ", @"Max θ", @"θ Increment",  @"Scale", @"Shake for Settings", nil];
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
    int random = randomBetween(0,100);
    NSArray *settingTitles = [self settingTitles];
    for (NSString *setting in settingTitles) {
        random = randomBetween(0,100);
        Setting *fullSetting = [[Setting alloc] init];
        EdittingType type = YesNO;
        if (random<NUMBER_PROB) type=Number;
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
        self.type=YesNO;
        self.value=YES;
        self.name=@"Untitled";
        // Initialization code here.
    }
    
    return self;
}

@end
