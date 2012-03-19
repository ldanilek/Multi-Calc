//
//  EditEquationSettingViewController.h
//  Multi-Calc
//
//  Created by Lee Danilek on 3/18/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "Equation.h"

@class EditEquationSettingViewController;

@protocol EditEquationSettingsDelegate <NSObject>

- (void)editEquationSettingViewController:(EditEquationSettingViewController *)editequationsettingviewcontroller changedEquation:(Equation *)oldEquation toEquation:(Equation *)newEquation;

@end

@interface EditEquationSettingViewController : UIViewController <UITableViewDelegate, UITableViewDataSource>

@property (nonatomic, weak) id <EditEquationSettingsDelegate> delegate;
@property (nonatomic, strong) Equation *equationToEdit;
@property (nonatomic, strong) Equation *changedEquation;
- (IBAction)done:(id)sender;
- (IBAction)cancel:(id)sender;

@end
