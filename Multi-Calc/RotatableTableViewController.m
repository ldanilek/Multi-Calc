//
//  RotatableTableViewController.m
//  Multi-Calc
//
//  Created by Lee Danilek on 2/19/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import "RotatableTableViewController.h"


@implementation RotatableTableViewController

- (id)initWithStyle:(UITableViewStyle)style delegate:(id<UITableViewDelegate, UITableViewDataSource>)delegate
{
    self = [super initWithStyle:style];
    if (self) {
        self.tableView.delegate=delegate;
        self.tableView.dataSource=delegate;
        // Custom initialization
    }
    return self;
}

- (void)didReceiveMemoryWarning
{
    // Releases the view if it doesn't have a superview.
    [super didReceiveMemoryWarning];
    
    // Release any cached data, images, etc that aren't in use.
}

#pragma mark - View lifecycle

- (void)viewDidLoad
{
    [super viewDidLoad];
}

- (void)viewDidUnload
{
    [super viewDidUnload];
}

- (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
}

- (void)viewDidAppear:(BOOL)animated
{
    [super viewDidAppear:animated];
}

- (void)viewWillDisappear:(BOOL)animated
{
    [super viewWillDisappear:animated];
}

- (void)viewDidDisappear:(BOOL)animated
{
    [super viewDidDisappear:animated];
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    return YES;
}

@end
