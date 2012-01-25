//
//  ProgramList.h
//  Programs
//
//  Created by Lee Danilek on 8/2/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "ProgramViewController.h"
#import "CalculatorMenu.h"

@interface ProgramList : UITableViewController

@property BOOL basic;
@property BOOL conversions;
@property (nonatomic, retain) NSArray *programList;
@property (retain) CalculatorMenu * delegate;

@end
