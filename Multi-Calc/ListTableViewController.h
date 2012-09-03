//
//  ListTableViewController.h
//  Multi-Calc
//
//  Created by Lee Danilek on 8/31/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>
@class ListBrain;

@interface ListTableViewController : UITableViewController

@property (nonatomic, strong) ListBrain *brain;

@end
