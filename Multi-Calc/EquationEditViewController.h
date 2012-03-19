//
//  EquationEditViewController.h
//  Multi-Calc
//
//  Created by Lee Danilek on 3/18/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "Equation.h"

@interface EquationEditViewController : UIViewController

@property (nonatomic, strong) Equation *equationToEdit;
@property (nonatomic, strong) Equation *changedEquation;
@property (nonatomic, strong) NSArray *buttonViews;
@property (weak, nonatomic) IBOutlet UIScrollView *buttonScrollView;
@property (weak, nonatomic) IBOutlet UITextView *equationTextView;
@property (weak, nonatomic) IBOutlet UILabel *yEqualsLabel;
@property (nonatomic) BOOL firstOperationLayoutShowing;

@end
