//
//  Setting.h
//  Calculator
//
//  Created by Lee Danilek on 10/7/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "MultiCalcProtocol.h"

#define LIFEBACKGROUNDACTIVATED @"Background Present"
#define LIFEWIDTH 60
#define LIFEHEIGHT 80
#define CONWAYWRAPS @"Wraps Over Edges"
#define GO_TO_POPULAR_OPTION @"Load Most-Used Calc"
#define DISABLE_AUTO_SLEEP @"Disable Auto-Sleep"
#define GRAPHING3D @"3D Graph"

#define SIG_FIGS_SETTING @"Significant Figures Setting"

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
