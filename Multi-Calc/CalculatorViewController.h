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
#import "ProgramBrain.h"
#import "GraphView.h"
#import "CalculatorButtonsView.h"

typedef enum {
    GraphingCalculatorTypeDefault,
    GraphingCalculatorTypeYEquals,
    GraphingCalculatorTypeGraph,
    GraphingCalculatorTypeList,
    GraphingCalculatorTypeTable
} GraphingCalculatorType;


@protocol memorySave <NSObject>

- (double)valueForSettingTitle:(NSString *)settingTitle;
- (void)setVariable:(NSString *)variable toValue:(double)value;
- (double)variable:(NSString *)variable;
- (void)dismissModalViewControllerAnimated:(BOOL)animated;
- (BOOL)supportsBlocks;
- (double)variable:(NSString *)variable;
- (NSDictionary *)hiddenConstants;
- (void)playSound;
- (void)playGoodSound;

@end

@interface CalculatorViewController : UIViewController <UITableViewDelegate, UITableViewDataSource, UIScrollViewDelegate, UIAlertViewDelegate>
{
    CalculatorBrain *brain;
    double totalProgress;
    double currentProgress;
    //NSTimer *updateTimer;
    NSSet *operationsWhichNeedArgumentBefore;
    //NSString *totalDisplay;
}

@property (retain, nonatomic) IBOutlet UILabel *explanationLabel;


- (void)blinkCursor:(NSTimer *)timer;
- (void)sendMessage:(NSArray *)message;

@property (retain) IBOutlet UITableView *tablesView;
@property (retain, nonatomic) IBOutlet UIProgressView *operationProgressBar;

//- (void)setGraphFrame;
@property (retain) CalculatorButtonsView *firstButtonView;
@property (retain) CalculatorButtonsView *secondButtonView;
@property (retain) CalculatorButtonsView *thirdButtonView;
@property (retain) CalculatorButtonsView *fourthButtonView;

@property (retain) IBOutlet UIView *displayView;

@property (retain) IBOutlet GraphView *graphView;
- (void)operationName:(NSString *)operation;

@property BOOL shouldBlinkCursor;

@property (nonatomic) GraphingCalculatorType type;

@property (retain) IBOutlet UIActivityIndicatorView *spinner;

- (void)updateFunctionValuesAndThen:(void(^)(void))block;
@property (retain, readonly) CalculatorBrain *brain;
@property (retain) id <memorySave> delegate;
@property (retain, nonatomic) NSString *displayHidden;
@property (retain) IBOutlet UILabel *display1;
@property (retain) IBOutlet UILabel *display2;
@property (retain) IBOutlet UILabel *display3;
@property (retain) IBOutlet UILabel *display4;
@property (retain) IBOutlet UILabel *display5;
@property (retain, nonatomic) NSString *display;
@property (retain) IBOutlet UIScrollView *buttonScrollView;
- (IBAction)digitPressed:(UIButton *)sender;
- (IBAction)operationPressed:(UIButton *)sender;
- (IBAction)modePressed:(UIButton *)sender;
- (void)releaseOutlets;
- (void)addToDisplayCharacter:(NSString *)character;

@property int firstLineOfDisplayWithNewEquation;
@property int lastLineOfDisplayWithNewEquation;

- (void)deleteCursor;

@property (retain) IBOutlet UIButton *answerKey;

@property BOOL firstOperationLayoutShowing;

@end

