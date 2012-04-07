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

@interface SettingsTableViewController : UITableViewController <UIPageViewControllerDelegate, UIPageViewControllerDataSource>

@property (nonatomic) int helpView;
- (IBAction)backToMenu:(id)sender;
+ (NSArray *)helpViewControllers;
@property (nonatomic, strong, readonly) NSArray *viewControllers;
@property (nonatomic, weak) IBOutlet UIPageControl *pageControl;

@end
