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

#define ORIGINAL_LIFE_BACKGROUND @"First Life Version"
#define FRAMESPERSECOND @"Frames Per Second"
#define LIFEBACKGROUNDACTIVATED @"Background Present"
#define LIFEWIDTH @"Life Horizontal Density"
#define LIFEHEIGHT @"Life Vertical Density"
#define CONWAYWRAPS @"Wraps Over Edges"

@class SettingsTableViewController;

@interface SettingsTableViewController : UITableViewController //<UISplitViewControllerDelegate>

@property (weak) id <MathematicAnalyzationDelegate> delegate;
@property (weak) UIViewController *returnTo;
- (IBAction)help;

@end
