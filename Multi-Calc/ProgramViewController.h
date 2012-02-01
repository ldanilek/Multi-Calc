//
//  ProgramViewController.h
//  Programs
//
//  Created by Lee Danilek on 8/2/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "PythagoreanBrain.h"
#import "QuadraticFormulaBrain.h"
#import "CosinesBrain.h"
#import "LogBaseChangeBrain.h"
#import "RootsBrain.h"
#import "DistanceBrain.h"
#import "FactorBrain.h"
#import "RandomBrain.h"
#import "System3EquationsBrain.h"
#import "System2EquationsBrain.h"
#import "RootsToFunctionBrain.h"
#import "TemperatureConvert.h"
#import "SpeedConvert.h"
#import "LengthConvert.h"
#import "TimeConvert.h"
#import "GravityBrain.h"
#import "RateBrain.h"
#import "BaseConvert.h"
#import "PermutComboBrain.h"
#import "SetBrain.h"
#import "CodeBrain.h"
#import "WeightConvert.h"
#import "PressureConvert.h"

#import "ProgramQuikCalc.h"




@protocol hasInputs <NSObject>

@required
@property (retain, nonatomic) NSMutableArray *inputs;//strings
@property (retain, nonatomic) NSMutableArray *outputs;//strings
@property (retain, nonatomic, readonly) NSString *formula;
@property (retain, nonatomic, readonly) NSString *name;//Must be short (navigation controller)

- (void)compute;


@optional
@property (readonly, nonatomic) BOOL onlyOneInput;//only in convert
@property (retain, nonatomic) UIView *customView;
- (NSArray *)inputBoxes;
- (NSArray *)outputBoxes;
- (NSArray *)inputTitleBoxes;
- (NSArray *)outputTitleBoxes;



@end

@protocol customViewProtocol <NSObject>

@required
@property (retain, nonatomic) NSArray *inputArray;//array of 

@end

@interface ProgramViewController : UIViewController <UIScrollViewDelegate, UITextFieldDelegate, UIAlertViewDelegate> {
    BOOL shouldAutoUpdate;
    BOOL onlyInputs;
}

@property (weak) id <ProgramBrainDelegateProtocol, DurationConvertDelegateProtocol>calculationDelegate;

@property (retain) IBOutlet UIButton *storeButton;
//@property (weak) id <ProgramBrainDelegateProtocol> calculateDelegate;

- (BOOL)sameInputsOutputs;
- (void)checkSameInputsOutputs;

- (void)setUpInputsAndOutputs;

@property BOOL basic;
@property BOOL convert;
@property BOOL scrollViewIsShort;
@property BOOL keyboardOnScreen;

- (NSArray *)inputTitles;
- (NSArray *)inputs;
- (NSArray *)outputTitles;
- (NSArray *)outputLabels;

- (void)setScrollViewSize;

- (IBAction)buttonClicked:(UIButton *)sender;

@property (retain) UITextField *firstResponding;

- (void)move:(UIView *)view down:(double)distance;

@property (retain) IBOutlet UIActivityIndicatorView *spinner;

@property BOOL supportsBlocks;

@property (retain) IBOutlet UITextView *formulaDisplay;

- (void)compute;

@property (retain) IBOutlet UIScrollView *scrollView;
@property (retain) IBOutlet UIView *viewToScroll;

@property (retain) IBOutlet UITextField *input1;
@property (retain) IBOutlet UITextField *input2;
@property (retain) IBOutlet UITextField *input3;
@property (retain) IBOutlet UITextField *input4;
@property (retain) IBOutlet UITextField *input5;
@property (retain) IBOutlet UITextField *input6;
@property (retain) IBOutlet UITextField *input7;
@property (retain) IBOutlet UITextField *input8;
@property (retain) IBOutlet UITextField *input9;
@property (retain) IBOutlet UITextField *input10;
@property (retain) IBOutlet UITextField *input11;
@property (retain) IBOutlet UITextField *input12;
@property (retain) IBOutlet UITextField *input13;
@property (retain) IBOutlet UITextField *input14;
@property (retain) IBOutlet UITextField *input15;
@property (retain) IBOutlet UITextField *input16;
@property (retain) IBOutlet UITextField *input17;
@property (retain) IBOutlet UITextField *input18;
@property (retain) IBOutlet UITextField *input19;
@property (retain) IBOutlet UITextField *input20;

@property (retain) IBOutlet UILabel *inputTitle1;
@property (retain) IBOutlet UILabel *inputTitle2;
@property (retain) IBOutlet UILabel *inputTitle3;
@property (retain) IBOutlet UILabel *inputTitle4;
@property (retain) IBOutlet UILabel *inputTitle5;
@property (retain) IBOutlet UILabel *inputTitle6;
@property (retain) IBOutlet UILabel *inputTitle7;
@property (retain) IBOutlet UILabel *inputTitle8;
@property (retain) IBOutlet UILabel *inputTitle9;
@property (retain) IBOutlet UILabel *inputTitle10;
@property (retain) IBOutlet UILabel *inputTitle11;
@property (retain) IBOutlet UILabel *inputTitle12;
@property (retain) IBOutlet UILabel *inputTitle13;
@property (retain) IBOutlet UILabel *inputTitle14;
@property (retain) IBOutlet UILabel *inputTitle15;
@property (retain) IBOutlet UILabel *inputTitle16;
@property (retain) IBOutlet UILabel *inputTitle17;
@property (retain) IBOutlet UILabel *inputTitle18;
@property (retain) IBOutlet UILabel *inputTitle19;
@property (retain) IBOutlet UILabel *inputTitle20;


@property (retain) IBOutlet UILabel *output1;
@property (retain) IBOutlet UILabel *output2;
@property (retain) IBOutlet UILabel *output3;
@property (retain) IBOutlet UILabel *output4;
@property (retain) IBOutlet UILabel *output5;
@property (retain) IBOutlet UILabel *output6;
@property (retain) IBOutlet UILabel *output7;
@property (retain) IBOutlet UILabel *output8;
@property (retain) IBOutlet UILabel *output9;
@property (retain) IBOutlet UILabel *output10;
@property (retain) IBOutlet UILabel *output11;
@property (retain) IBOutlet UILabel *output12;
@property (retain) IBOutlet UILabel *output13;
@property (retain) IBOutlet UILabel *output14;
@property (retain) IBOutlet UILabel *output15;
@property (retain) IBOutlet UILabel *output16;
@property (retain) IBOutlet UILabel *output17;
@property (retain) IBOutlet UILabel *output18;
@property (retain) IBOutlet UILabel *output19;
@property (retain) IBOutlet UILabel *output20;

@property (retain) IBOutlet UILabel *outputTitle1;
@property (retain) IBOutlet UILabel *outputTitle2;
@property (retain) IBOutlet UILabel *outputTitle3;
@property (retain) IBOutlet UILabel *outputTitle4;
@property (retain) IBOutlet UILabel *outputTitle5;
@property (retain) IBOutlet UILabel *outputTitle6;
@property (retain) IBOutlet UILabel *outputTitle7;
@property (retain) IBOutlet UILabel *outputTitle8;
@property (retain) IBOutlet UILabel *outputTitle9;
@property (retain) IBOutlet UILabel *outputTitle10;
@property (retain) IBOutlet UILabel *outputTitle11;
@property (retain) IBOutlet UILabel *outputTitle12;
@property (retain) IBOutlet UILabel *outputTitle13;
@property (retain) IBOutlet UILabel *outputTitle14;
@property (retain) IBOutlet UILabel *outputTitle15;
@property (retain) IBOutlet UILabel *outputTitle16;
@property (retain) IBOutlet UILabel *outputTitle17;
@property (retain) IBOutlet UILabel *outputTitle18;
@property (retain) IBOutlet UILabel *outputTitle19;
@property (retain) IBOutlet UILabel *outputTitle20;



@property (retain) ProgramBrain  <hasInputs> *programBrain;
- (id)initWithProgramName:(NSString *)programName delegate:(id <DurationConvertDelegateProtocol, ProgramBrainDelegateProtocol>)delegate;

@end
