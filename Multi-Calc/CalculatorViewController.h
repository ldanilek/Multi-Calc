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
#import "MultiCalcProtocol.h"

#define CURSOR @"|"

@interface CalculatorViewController : UIViewController <UITableViewDelegate, UITableViewDataSource, UIScrollViewDelegate, UITextViewDelegate>
- (IBAction)backToMenu:(id)sender;

@property (nonatomic, strong)NSArray *expressionsAndAnswers;
- (void)blink;
- (void)insertCursor;
+ (NSSet *)operationsWhichNeedArgumentBefore;


@property (nonatomic, strong) NSArray *buttonViews;

- (void)operationName:(NSString *)operation;

@property (strong, readonly) CalculatorBrain *brain;
@property (weak) id <CalculatorViewControllerDelegateProtocol,MathematicAnalyzationDelegate> delegate;

@property (weak, nonatomic) IBOutlet UITableView *expressions;
@property (weak, nonatomic) IBOutlet UIScrollView *buttonScrollView;

- (IBAction)digitPressed:(UIButton *)sender;
- (IBAction)operationPressed:(UIButton *)sender;
- (IBAction)modePressed:(UIButton *)sender;

- (void)addToDisplayCharacter:(NSString *)character;

@property (nonatomic) unsigned int cursorIndex;

- (void)removeCursor;

@property (weak) IBOutlet UIButton *answerKey;
@property BOOL firstOperationLayoutShowing;

@end

