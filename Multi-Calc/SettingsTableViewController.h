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

#define FRAMESPERSECOND @"Frames Per Second"
#define LIFEBACKGROUNDACTIVATED @"Background Present"
#define LIFEWIDTH @"Life Horizontal Density"
#define LIFEHEIGHT @"Life Vertical Density"
#define CONWAYWRAPS @"Wraps Over Edges"

@class SettingsTableViewController;

@interface SettingsTableViewController : UITableViewController <UIPageViewControllerDelegate, UIPageViewControllerDataSource>

@property (nonatomic) int helpView;
@property (weak) id <MathematicAnalyzationDelegate> delegate;
- (IBAction)backToMenu:(id)sender;
+ (NSArray *)helpViewControllers;
@property (nonatomic, strong, readonly) NSArray *viewControllers;
@property (nonatomic, weak) IBOutlet UIPageControl *pageControl;

@end
