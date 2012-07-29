//
//  CalculatorViewController.h
//  Calculator
//
//  Created by Lee Danilek on 6/23/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "CalculatorBrain.h"
#import "BasicViewController.h"
#import "CalculatorMenu.h"
#import "GraphView.h"
#import "CalculatorButtonsView.h"
#import "VariablePickerTableViewController.h"
#import "MultiCalcProtocol.h"

#define CURSOR @"|"

@interface CalculatorViewController : UIViewController <UITableViewDelegate, UITableViewDataSource, UIScrollViewDelegate, UITextViewDelegate, VariablePickerPresenterProtocol>

- (void)expressionsChanged;
- (IBAction)backToMenu:(id)sender;
@property BOOL onScreen;

- (IBAction)longTapOnExpression:(UIGestureRecognizer *)sender;

- (void)blink;
- (void)insertCursor;
+ (NSSet *)operationsWhichNeedArgumentBefore;

@property (nonatomic, strong) NSArray *buttonViews;

- (void)operationName:(NSString *)operation;

- (IBAction)pageControlChanged:(UIPageControl *)sender;

@property (strong, nonatomic) CalculatorBrain *brain;

@property (weak, nonatomic) IBOutlet UITableView *expressions;
@property (weak, nonatomic) IBOutlet UITableView *answersTable;
@property (weak, nonatomic) IBOutlet UIScrollView *buttonScrollView;

- (IBAction)digitPressed:(UIButton *)sender;
- (IBAction)operationPressed:(UIButton *)sender;
- (IBAction)modePressed:(UIButton *)sender;

@property (nonatomic, readonly) unsigned int cursorIndex;

- (void)removeCursor;

@property BOOL landscape;

@end

