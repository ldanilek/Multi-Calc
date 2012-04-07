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
#import "GraphView.h"

@interface ProgramViewController : UIViewController <UIScrollViewDelegate> {
    BOOL shouldAutoUpdate;
    BOOL onlyInputs;
    BOOL shouldCalculate;
}

@property (weak, nonatomic) IBOutlet UIBarButtonItem *leftBarButtonItem;

- (void)setUpInputsAndOutputs;

@property BOOL basic;
@property BOOL convert;
@property BOOL keyboardOnScreen;

@property (nonatomic, strong) NSArray *inputs;
@property (nonatomic, strong) NSArray *outputs;
@property (nonatomic, strong) NSArray *outputTitles;

- (void)setScrollViewSize;

@property (weak) UITextField *firstResponding;

@property (weak) IBOutlet UIWebView *formulaDisplay;

- (IBAction)compute;
- (IBAction)computeFromButton;

- (IBAction)clearInputs:(id)sender;

@property (weak) IBOutlet UIScrollView *scrollView;
@property (weak) IBOutlet UIView *viewToScroll;

@property (strong, nonatomic) ProgramBrain  *programBrain;
- (id)initWithProgramName:(NSString *)programName;

@end
