//
//  TableViewController.h
//  Multi-Calc
//
//  Created by Lee Danilek on 3/21/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>
@class CalculatorBrain;

@interface TableViewController : UIViewController

- (IBAction)menu:(id)sender;
- (IBAction)refresh:(id)sender;
@property (weak, nonatomic) IBOutlet UIScrollView *tablesScrollView;
@property (strong, nonatomic) NSArray *tableViews;
@property (strong, nonatomic) NSArray *equations;
@property (strong, nonatomic) CalculatorBrain *brain;
@property (nonatomic, readonly) int length;
@property (nonatomic) double min;
@property (nonatomic) double max;
@property (nonatomic) double increment;
@property (nonatomic) double customIndependent;

@property (nonatomic, strong) UITextField *customInputField;

@end
