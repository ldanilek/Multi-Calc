//
//  RotatableTableViewController.h
//  Multi-Calc
//
//  Created by Lee Danilek on 2/19/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface RotatableTableViewController : UITableViewController

- (id)initWithStyle:(UITableViewStyle)style delegate:(id <UITableViewDelegate, UITableViewDataSource>)delegate;

@end
