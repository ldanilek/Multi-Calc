//
//  MatrixViewController.h
//  Multi-Calc
//
//  Created by Lee Danilek on 8/23/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>
@class MatrixBrain;

@protocol MatrixPicker;

@protocol MatrixPickerDataSource <NSObject>

- (unsigned int)matrixCount;
- (NSString *)nameOfMatrixAtIndex:(unsigned int)index;

- (void)cancel;
- (void)matrixPicker:(id <MatrixPicker>)picker pickedMatrixAtIndex:(unsigned int)index;

@end

@protocol MatrixPicker <NSObject>

@property (nonatomic, weak) id <MatrixPickerDataSource> dataSource;

@end

@interface MatrixViewController : UIViewController <UITextFieldDelegate, MatrixPickerDataSource>

@property (nonatomic, strong) MatrixBrain *brain;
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

@property (nonatomic, strong) NSArray *rowDeleteButtons;
@property (nonatomic, strong) NSArray *columnDeleteButtons;

- (IBAction)moreOptions:(UIButton *)sender;

@end
