//
//  MatrixViewController.h
//  Multi-Calc
//
//  Created by Lee Danilek on 8/23/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>
@class CalculatorBrain;

@interface MatrixViewController : UIViewController <UITextFieldDelegate>

@property (nonatomic, strong) CalculatorBrain *brain;
@property (nonatomic) unsigned int matrixIndex;
@property (nonatomic, strong) NSMutableArray *textFieldRows;//mutable array of mutable arrays of text fields

@property (nonatomic, weak, readonly) UIView *leftBorder;
@property (nonatomic, weak, readonly) UIView *rightBorder;
@property (nonatomic, weak, readonly) UIView *topLeftBorder;
@property (nonatomic, weak, readonly) UIView *topRightBorder;
@property (nonatomic, weak, readonly) UIView *bottomLeftBorder;
@property (nonatomic, weak, readonly) UIView *bottomRightBorder;

@property (nonatomic) unsigned int rows;
@property (nonatomic) unsigned int columns;

@property (nonatomic, weak) IBOutlet UIScrollView *scrollView;
@property (nonatomic, weak) IBOutlet UILabel *determinantLabel;

@end
