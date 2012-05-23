//
//  SettingsTableViewController.h
//  Calculator
//
//  Created by Lee Danilek on 9/30/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "Setting.h"
#import "MultiCalcProtocol.h"
#import "AppHelpViewController.h"

@class SettingsTableViewController;

@interface SettingsTableViewController : UITableViewController <UIPageViewControllerDelegate, UIPageViewControllerDataSource>

- (IBAction)help:(id)sender;
- (IBAction)backToMenu:(id)sender;
@property (nonatomic, weak) UIPageControl *helpPageIdentifier;
@property BOOL transitioning;

@end
