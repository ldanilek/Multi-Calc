//
//  RotatableTableViewController.h
//  Multi-Calc
//
//  Created by Lee Danilek on 2/19/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import <UIKit/UIKit.h>
@class VariablePickerTableViewController;

@protocol VariablePickerPresenterProtocol <NSObject>//to present must implement protocol

- (void)variablePicker:(VariablePickerTableViewController *)variablePicker pickedVariableOrConstant:(NSString *)variableOrConstant withValue:(NSString *)variableValue;

@end

@interface VariablePickerTableViewController : UIViewController

@property (weak) id <VariablePickerPresenterProtocol> delegate;

@end
