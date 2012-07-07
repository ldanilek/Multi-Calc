//
//  ProgramList.h
//  Programs
//
//  Created by Lee Danilek on 8/2/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "ProgramViewController.h"
#import "MultiCalcProtocol.h"

@interface ProgramList : UITableViewController

@property BOOL practical;
@property BOOL conversions;
@property (retain, nonatomic) NSArray *programList;
@property (strong, nonatomic) NSArray *sectionNames;
- (IBAction)menu;

@end
