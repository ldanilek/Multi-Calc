//
//  EditEquationSettingViewController.h
//  Multi-Calc
//
//  Created by Lee Danilek on 3/18/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "Equation.h"
#import "MultiCalcProtocol.h"

@interface EditEquationSettingViewController : UIViewController <UITableViewDelegate, UITableViewDataSource>

@property (nonatomic, weak) id <EditEquationDelegate> delegate;
@property (weak, nonatomic) IBOutlet UISegmentedControl *colorPicker;
@property (nonatomic, strong) Equation *equationToEdit;
@property (nonatomic, strong) Equation *changedEquation;
- (IBAction)done:(id)sender;
- (IBAction)cancel:(id)sender;
- (IBAction)colorChanged:(UISegmentedControl *)sender;

@end
