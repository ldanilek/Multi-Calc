//
//  SettingsEditTable.h
//  Calculator
//
//  Created by Lee Danilek on 10/7/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "Setting.h"

@protocol SettingGetterSetter <NSObject>

- (void)setSetting:(Setting *)setting;
- (Setting *)settingForTitle:(NSString *)title;

@end

@interface SettingsEditTable : UITableViewController <UITextFieldDelegate>

@property (retain) NSDictionary *settingNames;//dictionary with keys section names and objects arrays of row names
@property (assign) id <SettingGetterSetter> delegate;

@end
