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
#import "MultiCalcProtocol.h"

#define CURSOR @"|"

#define ALLDONE @"All processes complete"
#define GENERALPROCESSINFORMATION @"General progress information"
#define GENERALINFO @"GeneralProgressinfo"

@interface CalculatorViewController : UIViewController <UITableViewDelegate, UITableViewDataSource, UIScrollViewDelegate, UIAlertViewDelegate>
{
    CalculatorBrain *brain;
    //NSTimer *updateTimer;
    UIColor *defaultDisplayColor;
    //NSString *totalDisplay;
}
- (void)blink;
- (void)insertCursor;

@property (strong, nonatomic) NSString *expressionToCompute;
+ (NSSet *)operationsWhichNeedArgumentBefore;

@property (weak, nonatomic) IBOutlet UILabel *explanationLabel;

@property (weak, nonatomic) IBOutletCollection(UIButton) NSArray *buttonsAboveGraph;

@property (weak) IBOutlet UITableView *tablesView;
@property (weak, nonatomic) IBOutlet UIProgressView *operationProgressBar;

@property (weak) CalculatorButtonsView *firstButtonView;
@property (weak) CalculatorButtonsView *secondButtonView;
@property (weak) CalculatorButtonsView *thirdButtonView;
@property (weak) CalculatorButtonsView *fourthButtonView;

@property (weak) IBOutlet UIView *displayView;

@property (weak) IBOutlet GraphView *graphView;
- (void)operationName:(NSString *)operation;

@property (nonatomic) GraphingCalculatorType type;
- (void)updateFunctionValuesAndThen:(void(^)(void))block;
@property (strong, readonly) CalculatorBrain *brain;
@property (weak) id <CalculatorViewControllerDelegateProtocol,ProgramBrainDelegateProtocol> delegate;
@property (weak, nonatomic) IBOutlet UILabel *display1;
@property (weak, nonatomic) IBOutlet UILabel *display2;
@property (weak, nonatomic) IBOutlet UILabel *display3;
@property (weak, nonatomic) IBOutlet UILabel *display4;
@property (weak, nonatomic) IBOutlet UILabel *display5;
@property (weak, nonatomic) IBOutlet UIScrollView *buttonScrollView;
- (IBAction)digitPressed:(UIButton *)sender;
- (IBAction)operationPressed:(UIButton *)sender;
- (IBAction)modePressed:(UIButton *)sender;
- (void)addToDisplayCharacter:(NSString *)character;

@property (nonatomic) unsigned int cursorLine;
@property (nonatomic) unsigned int cursorIndex;
@property (nonatomic) unsigned int expressionCursorIndex;

- (void)removeCursor;

@property (weak) IBOutlet UIButton *answerKey;
@property BOOL firstOperationLayoutShowing;

@end

