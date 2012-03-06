//
//  ProgramViewController.h
//  Programs
//
//  Created by Lee Danilek on 8/2/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <UIKit/UIKit.h>

#import "ProgramQuikCalc.h"
#import "ProgramBrains.h"

@interface ProgramViewController : UIViewController <UIScrollViewDelegate> {
    BOOL shouldAutoUpdate;
    BOOL onlyInputs;
    BOOL shouldCalculate;
}

@property (weak) id <MathematicAnalyzationDelegate, DurationConvertDelegateProtocol>calculationDelegate;

- (void)setUpInputsAndOutputs;

@property BOOL basic;
@property BOOL convert;
@property BOOL keyboardOnScreen;

@property (nonatomic, strong) NSArray *inputs;
@property (nonatomic, strong) NSArray *outputs;
@property (nonatomic, strong) NSArray *outputTitles;

- (void)setScrollViewSize;

@property (retain) UITextField *firstResponding;

@property (retain) IBOutlet UIWebView *formulaDisplay;

- (IBAction)compute;
- (IBAction)computeFromButton;

- (IBAction)clearInputs:(id)sender;

@property (retain) IBOutlet UIScrollView *scrollView;
@property (retain) IBOutlet UIView *viewToScroll;

@property (strong) ProgramBrain  *programBrain;
- (id)initWithProgramName:(NSString *)programName delegate:(id <DurationConvertDelegateProtocol, MathematicAnalyzationDelegate>)delegate;

@end
