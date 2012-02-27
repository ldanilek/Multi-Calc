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

@class SettingsTableViewController;





@interface SettingsTableViewController : UITableViewController //<UISplitViewControllerDelegate>

@property (weak) id <MathematicAnalyzationDelegate> delegate;
@property (weak) UIViewController *returnTo;
- (IBAction)help;

@end
