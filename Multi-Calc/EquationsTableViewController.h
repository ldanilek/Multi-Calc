//
//  EquationsTableViewController.h
//  Multi-Calc
//
//  Created by Lee Danilek on 3/17/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "MultiCalcProtocol.h"

@interface EquationsTableViewController : UITableViewController <GrapherProtocol>
- (IBAction)backToMenu:(id)sender;

@end
