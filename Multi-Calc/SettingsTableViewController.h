//
//  SettingsTableViewController.h
//  Calculator
//
//  Created by Lee Danilek on 9/30/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "Setting.h"

@class SettingsTableViewController;
@protocol SavesSettings <NSObject>

- (void)setSetting:(Setting *)setting;
- (Setting *)settingForTitle:(NSString *)title;

@end


@interface SettingsTableViewController : UITableViewController

@property (assign) id <SavesSettings> delegate;
@property (assign) UIViewController *returnTo;
- (IBAction)help;

@end
