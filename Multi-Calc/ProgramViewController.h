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

#define PROGRAM_NAME_AREA_UNDER_CURVE @"Area Under a Curve"
#define PROGRAM_NAME_DATA_SET @"Data Set Stats"
#define PROGRAM_NAME_MIN_MAX @"Maxima and Minima"
#define PROGRAM_NAME_ANALYZE_FUNCTION @"Analyze Function"
#define PROGRAM_NAME_CONFIDENCE_INTERVAL @"Confidence Interval"
#define PROGRAM_NAME_HYPOTHESIS_TEST @"Hypothesis Test"

@interface ProgramViewController : UIViewController <UIScrollViewDelegate>

@property (nonatomic) BOOL inputsChanged;

@property (readwrite, nonatomic) NSString *programName;

@property (weak, nonatomic) IBOutlet UIBarButtonItem *leftBarButtonItem;

- (void)setUpInputsAndOutputs;

@property BOOL basic;
@property BOOL convert;
@property BOOL keyboardOnScreen;

@property (nonatomic, strong) NSArray *inputs;
@property (nonatomic, strong) NSArray *outputs;
@property (nonatomic, strong) NSArray *outputTitles;

- (void)setScrollViewSize;

@property (weak, nonatomic) UITextField *firstResponding;

@property (weak) IBOutlet UIWebView *formulaDisplay;

- (IBAction)compute;
- (IBAction)computeFromButton;

- (IBAction)clearInputs:(id)sender;

@property (weak) IBOutlet UIScrollView *inputScrollView;

@property (weak) IBOutlet UIScrollView *outputScrollView;

@property (strong, nonatomic) ProgramBrain  *programBrain;

@property (weak, nonatomic) IBOutlet UIActivityIndicatorView *activityIndicator;

@property (atomic) MCCancel *cancel;

@end
