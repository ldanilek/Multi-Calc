//
//  SettingsEditTable.h
//  Calculator
//
//  Created by Lee Danilek on 10/7/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "Setting.h"
#import "MultiCalcProtocol.h"



@interface SettingsEditTable : UITableViewController <UITextFieldDelegate>//SplitViewBarButtonItemPresenterProtocol>

//@property (strong, nonatomic) UIBarButtonItem *splitViewBarButtonItem;
@property (retain) NSDictionary *settingNames;//dictionary with keys section names and objects arrays of row names
@property (assign) id <MathematicAnalyzationDelegate> delegate;
- (IBAction)done;

@end
