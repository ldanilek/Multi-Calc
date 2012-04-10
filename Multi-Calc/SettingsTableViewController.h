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
#import "HelpViewController.h"

@class SettingsTableViewController;

@interface SettingsTableViewController : UITableViewController <UIPageViewControllerDelegate, UIPageViewControllerDataSource>

- (IBAction)backToMenu:(id)sender;
@property (nonatomic, weak) IBOutlet UIPageControl *pageControl;

@end
