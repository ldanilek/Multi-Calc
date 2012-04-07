//
//  Setting.h
//  Calculator
//
//  Created by Lee Danilek on 10/7/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "MultiCalcProtocol.h"

#define FRAMESPERSECOND @"Frames Per Second"
#define LIFEBACKGROUNDACTIVATED @"Background Present"
#define LIFEWIDTH @"Life Horizontal Density"
#define LIFEHEIGHT @"Life Vertical Density"
#define CONWAYWRAPS @"Wraps Over Edges"

@interface Setting : NSObject

+ (void)messUpStuff;
+ (Setting *)settingForTitle:(NSString *)title;
+ (void)setSetting:(Setting *)setting;
+ (double)valueForSettingTitle:(NSString *)settingTitle;
+ (void)resetAllSettings;
+ (void)messUpSettings;
@property EdittingType type;
@property double value;
@property (retain) NSString *name;

@end
