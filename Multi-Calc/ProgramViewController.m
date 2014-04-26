//
//  ProgramViewController.m
//  Programs
//
//  Created by Lee Danilek on 8/2/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "ProgramViewController.h"
#import "WebViewController.h"
#import "GraphViewController.h"
#import "NSArray+Convenience.h"
#import "Variables.h"
#import "MCCancel.h"

@interface ProgramViewController() <UIActionSheetDelegate, UIAlertViewDelegate, UITextFieldDelegate>

- (void)resetFrames;
@property (weak, nonatomic) IBOutlet UIProgressView *progressBar;
@property (nonatomic) int firstRespondingIndex;

@property (atomic) int computationIndex;//must be threadsafe, this will be checked from other threads to see if the computation a queue is running is the most recent

@end

@implementation ProgramViewController

@synthesize programBrain=_programBrain;
@synthesize progressBar;

- (NSString *)programName {
    return self.programBrain.name;
}

- (void)setProgramName:(NSString *)programName {
    if ([programName isEqualToString:@"Pythagorean Theorem"]){
        self.programBrain = [[PythagoreanBrain alloc] init];
    } else if ([programName isEqualToString:@"Quadratic Formula"]){
        self.programBrain = [[QuadraticFormulaBrain alloc] init];
    } else if ([programName isEqualToString:@"Solve Triangle"]){
        self.programBrain = [[CosinesBrain alloc] init];
    } else if ([programName isEqualToString:@"Logarithmic Base Change"]){
        self.programBrain = [[LogBaseChangeBrain alloc] init];
    } else if ([programName isEqualToString:@"Rational Roots"]){
        self.programBrain = [[RootsBrain alloc] init];
    } else if ([programName isEqualToString:@"Distance"]){
        self.programBrain = [[DistanceBrain alloc] init];
    } else if ([programName isEqualToString:@"Common Factors"]) {
        self.programBrain = [[FactorBrain alloc] init];
    } else if ([programName isEqualToString:@"Random Number"]) {
        self.programBrain = [[RandomBrain alloc] init];
    } else if ([programName isEqualToString:@"System of Three Equations"]) {
        self.programBrain = [[System3EquationsBrain alloc] init];
    } else if ([programName isEqualToString:@"System of Two Equations"]) {
        self.programBrain = [[System2EquationsBrain alloc] init];
    } else if ([programName isEqualToString:@"Function from Roots"]) {
        self.programBrain = [[RootsToFunctionBrain alloc] init];
    } else if ([programName isEqualToString:@"Temperature"]) {
        self.programBrain = [[TemperatureConvert alloc] init];
    } else if ([programName isEqualToString:@"Speed"]) {
        self.programBrain = [[SpeedConvert alloc] init];
    } else if ([programName isEqualToString:@"Length"]) {
        self.programBrain = [[LengthConvert alloc] init];
    } else if ([programName isEqualToString:@"Duration"]) {
        self.programBrain = [[TimeConvert alloc] init];
    } else if ([programName isEqualToString:@"Free Fall"]) {
        self.programBrain = [[GravityBrain alloc] init];
    } else if ([programName isEqualToString:@"Work / Rate"]) {
        self.programBrain = [[RateBrain alloc] init];
    } else if ([programName isEqualToString:@"Base"]) {
        self.programBrain = [[BaseConvert alloc] init];
    } else if ([programName isEqualToString:@"Combinatorics"]) {
        self.programBrain = [[PermutComboBrain alloc] init];
    } else if ([programName isEqualToString:PROGRAM_NAME_DATA_SET]) {
        self.programBrain = [[SetBrain alloc] init];
    } else if ([programName isEqualToString:@"Code"]) {
        self.programBrain = [[CodeBrain alloc] init];
    } else if ([programName isEqualToString:@"Weight"]) {
        self.programBrain = [[WeightConvert alloc] init];
    } else if ([programName isEqualToString:@"Pressure"]) {
        self.programBrain = [[PressureConvert alloc] init];
    } else if ([programName isEqualToString:@"Polygon Area"]) {
        self.programBrain = [[PolygonAreaBrain alloc] init];
    } else if ([programName isEqualToString:@"Plane"]) {
        self.programBrain = [[PlaneBrain alloc] init];
    } else if ([programName isEqualToString:@"Conics"]) {
        self.programBrain = [[ConicBrain alloc] init];
    } else if ([programName equals:@"Monomial Roots"]) {
        self.programBrain = [[MonomialRootsBrain alloc] init];
    } else if ([programName equals:@"Function Roots"]) {
        self.programBrain = [[FunctionRootsBrain alloc] init];
    } else if ([programName equals:@"Investment"]) {
        self.programBrain = [[InvestmentBrain alloc] init];
    } else if ([programName equals:@"Sequences"]) {
        self.programBrain = [[SequencesBrain alloc] init];
    } else if ([programName equals:@"Polynomial Estimate"]) {
        self.programBrain = [[PolynomialBrain alloc] init];
    } else if ([programName equals:@"Volume"]) {
        self.programBrain = [[VolumeBrain alloc] init];
    } else if ([programName equals:@"Slope"]) {
        self.programBrain = [[SlopeBrain alloc] init];
    } else if ([programName equals:PROGRAM_NAME_AREA_UNDER_CURVE]) {
        self.programBrain = [[CurveAreaBrain alloc] init];
    } else if ([programName equals:PROGRAM_NAME_MIN_MAX]) {
        self.programBrain = [[MaxMinBrain alloc] init];
    } else if ([programName equals:PROGRAM_NAME_ANALYZE_FUNCTION]) {
        self.programBrain = [[FunctionAnalyzeBrain alloc] init];
    } else if ([programName equals:PROGRAM_NAME_CONFIDENCE_INTERVAL]) {
        self.programBrain = [[ConfidenceIntervalBrain alloc] init];
    } else if ([programName equals:PROGRAM_NAME_HYPOTHESIS_TEST]) {
        self.programBrain = [[HypothesisTestBrain alloc] init];
    } else {
        NSLog(@"Unrecognized program name %@", programName);
        abort();
    }
}

- (NSArray *)graphEquations {
    if (self.inputsChanged) {
        [self.programBrain compute];
    }
    return [self.programBrain equationsForGraphing];
}

- (IBAction)graphEquation {
    
    NSArray *equations = [self graphEquations];
    if (equations) {
        NSLog(@"Graph %@ Equations:%@", self.title, equations);
        GraphViewController *graphViewController = [[GraphViewController alloc] init];
        graphViewController.title=self.programName;
        [self.navigationController pushViewController:graphViewController animated:YES];
    }
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [self resetFrames];
    [self.inputScrollView flashScrollIndicators];
    [self.outputScrollView flashScrollIndicators];
}

- (CGRect)formulaFrameIPad:(BOOL)iPad keyboardUp:(BOOL)keyboard portrait:(BOOL)portrait
{
    CGRect final = self.formulaDisplay.frame;
    final.origin.x = 0;
    //double screenHeight = [[UIScreen mainScreen] bounds].size.height;
    double screenWidth = [[UIScreen mainScreen] bounds].size.width;
    if (!portrait) {
        screenWidth = [[UIScreen mainScreen] bounds].size.height;
        //screenHeight = [[UIScreen mainScreen] bounds].size.width;
    }
    final.size.width=screenWidth;
    CGRect scrollViewFrame = [self inputScrollViewFrameIPad:iPad keyboardUp:keyboard portrait:portrait];
    final.origin.y=scrollViewFrame.size.height+scrollViewFrame.origin.y;
    UIToolbar *toolbar = [self.view.subviews objectOfClass:[UIToolbar class]];
    double toolbarHeight = toolbar.bounds.size.height;
    final.size.height=self.view.bounds.size.height-final.origin.y-toolbarHeight;
    return final;
}

- (CGRect)inputScrollViewFrameIPad:(BOOL)iPad keyboardUp:(BOOL)keyboard portrait:(BOOL)portrait
{
    if ([self.programBrain customLayout]) {
        CGRect final = self.inputScrollView.frame;
        final.origin.x = 0;
        if (portrait) {
            final.size.width=[[UIScreen mainScreen] bounds].size.width;
        } else {
            final.size.width=[[UIScreen mainScreen] bounds].size.height;
        }
        final.origin.y=0;
        if (iPad) {
            if (portrait) {
                if (keyboard) {
                    final.size.height=700;
                } else {
                    final.size.height=550;
                }
            } else {
                if (keyboard) {
                    final.size.height=350;
                } else {
                    final.size.height=400;
                }
            }
        } else {//phone
            if (portrait) {
                if (keyboard) {
                    final.size.height=200;
                } else {
                    final.size.height=215;
                }
            } else {//landscape
                if (keyboard) {
                    final.size.height=105;
                } else {
                    final.size.height=150;
                }      
            }
        }
        return final;
    } else {
        CGRect final = self.inputScrollView.frame;
        final.origin.x = 0;
        final.size.width=[[self.inputs lastObject] frame].origin.x+[[self.inputs lastObject] frame].size.width + 5;
        final.origin.y=0;
        if (iPad) {
            if (portrait) {
                if (keyboard) {
                    final.size.height=700;
                } else {
                    final.size.height=550;
                }
            } else {
                if (keyboard) {
                    final.size.height=350;
                } else {
                    final.size.height=400;
                }
            }
        } else {//phone
            if (portrait) {
                if (keyboard) {
                    final.size.height=200;
                } else {
                    final.size.height=215;
                }
            } else {//landscape
                if (keyboard) {
                    final.size.height=105;
                } else {
                    final.size.height=150;
                }      
            }
        }
        return final;
    }
    
}

- (CGRect)outputScrollViewFrameIPad:(BOOL)iPad keyboardUp:(BOOL)keyboard portrait:(BOOL)portrait
{
    if ([self.programBrain customLayout]) {
        return CGRectZero;
    }
    CGRect final = self.outputScrollView.frame;
    CGRect inputScrollViewFrame = self.inputScrollView.frame;
    final.origin.x = inputScrollViewFrame.origin.x+inputScrollViewFrame.size.width;
    if (portrait) {
        final.size.width=[[UIScreen mainScreen] bounds].size.width-inputScrollViewFrame.size.width;
    } else {
        final.size.width=[[UIScreen mainScreen] bounds].size.height-inputScrollViewFrame.size.width;
    }
    final.origin.y=0;
    if (iPad) {
        if (portrait) {
            if (keyboard) {
                final.size.height=700;
            } else {
                final.size.height=550;
            }
        } else {
            if (keyboard) {
                final.size.height=350;
            } else {
                final.size.height=400;
            }
        }
    } else {//phone
        if (portrait) {
            if (keyboard) {
                final.size.height=200;
            } else {
                final.size.height=215;
            }
        } else {//landscape
            if (keyboard) {
                final.size.height=105;
            } else {
                final.size.height=150;
            }
        }
    }
    return final;
}

@synthesize leftBarButtonItem;

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if ([@"Quik Calc" equals:segue.identifier]) {
        ProgramQuikCalc *calc = segue.destinationViewController;
        calc.variableTitles=[self.programBrain quikComputingTitles];
        calc.variableValues = [self.programBrain quikComputingValues];
    }
}

- (IBAction)saveToX:(UITapGestureRecognizer *)tap
{
    CGPoint pointInSelf = [tap locationInView:self.view];
    UILabel *output;
    for (UILabel *maybeOutput in self.outputs) {
        CGPoint pointInOutput = [self.view convertPoint:pointInSelf toView:maybeOutput];
        if (CGRectContainsPoint(maybeOutput.bounds, pointInOutput)) {
            output = maybeOutput;
        }
    }
    if (!output) {
        return;
    }
    
    [self getRidOfKeyboard];
    NSString *setter = [output text];
    UIActionSheet *alert = [[UIActionSheet alloc] initWithTitle:setter delegate:self cancelButtonTitle:@"Cancel" destructiveButtonTitle:nil otherButtonTitles:@"Copy", @"Store in X", @"Store in Variable", nil];
    if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM()) {
        [alert showFromRect:output.frame inView:self.view animated:YES];
    } else {
        [alert showInView:self.view];
    }
}

- (void)actionSheet:(UIActionSheet *)actionSheet clickedButtonAtIndex:(NSInteger)buttonIndex {
    if (buttonIndex!=[actionSheet cancelButtonIndex]) {
        NSString *toStore = actionSheet.title;
        NSString *buttonTitle = [actionSheet buttonTitleAtIndex:buttonIndex];
        if ([buttonTitle isEqualToString:@"Copy"]) {
            copyString(toStore);
        } else if ([buttonTitle isEqualToString:@"Store in X"]) {
            [Variables setVariable:@"X" toValue:[toStore analyzeExpression]];
        } else if ([buttonTitle containsString:@"Variable"]) {
            UIAlertView *nameOfVariable = [[UIAlertView alloc] initWithTitle:@"Input Variable Name" message:[NSString stringWithFormat:@"Where to store '%@'", toStore] delegate:self cancelButtonTitle:@"Cancel" otherButtonTitles:@"Store", nil];//if change message, change interpretation below
            nameOfVariable.alertViewStyle=UIAlertViewStylePlainTextInput;
            [nameOfVariable show];
        }
    }
}

- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex {
    if (buttonIndex!=[alertView cancelButtonIndex]) {
        NSString *toStore = [[alertView.message substringFromIndex:16] deleteLastCharacter];
        NSString *variableName = [alertView textFieldAtIndex:0].text;
        [Variables setVariable:variableName toValue:[toStore analyzeExpression]];
    }
}

- (BOOL)alertViewShouldEnableFirstOtherButton:(UIAlertView *)alertView {
    return [alertView textFieldAtIndex:0].text.length;
}

@synthesize convert;

- (IBAction)buttonClicked:(UIButton *)sender
{
    [NSObject cancelPreviousPerformRequestsWithTarget:self];
    self.firstResponding.text = [self.firstResponding.text stringByAppendingString:sender.titleLabel.text];
}

- (BOOL)landscape
{
    return ([[UIApplication sharedApplication] statusBarOrientation]==UIInterfaceOrientationLandscapeLeft)||([[UIApplication sharedApplication] statusBarOrientation]==UIInterfaceOrientationLandscapeRight);
}

- (void)extraButtonTapped:(UIButton *)extraButton {
    self.firstResponding.text=[self.firstResponding.text stringByAppendingString:extraButton.titleLabel.text];
}

- (CGRect)accessoryViewFrame {
    return CGRectMake(10, 0, 310, 30);
}

- (BOOL)textFieldShouldBeginEditing:(UITextField *)textField
{
    self.firstResponding=textField;
    if ([textField.text isEqualToString:@"0"]) {
        [textField setText:[NSString string]];
    }
    if (self.navigationController.navigationBar.barStyle==UIBarStyleDefault) {
        textField.keyboardAppearance=UIKeyboardAppearanceDefault;
    } else {
        textField.keyboardAppearance=UIKeyboardAppearanceAlert;
    }
    if ([[self.inputs lastObject] isEqual:textField]||self.programBrain.onlyOneInput) {
        textField.returnKeyType=UIReturnKeyDone;
    } else {
        textField.returnKeyType=UIReturnKeyNext;
    }
    
    self.keyboardOnScreen=YES;
    [self resetFrames];
    
    return YES;
}

- (void)resetFrames {
    [self setinputFrames];
    [self loadOutputs];
    [self loadOutputTitles];
    [self loadFormula];
    [self setScrollerFrame];
}

- (void)setinputFrames {
    for (UITextField *inputTextField in self.inputs) {
        inputTextField.frame=[self.programBrain frameForType:ProgramViewTypeInput index:[self.inputs indexOfObject:inputTextField] iPad:UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM() orientationPortrait:[self portrait]];
    }
    [self setScrollViewSize];
}

- (BOOL)sameRect:(CGRect)first as:(CGRect)second {
    return (first.size.width==second.size.width)&&(first.size.height==second.size.height)&&(first.origin.x==second.origin.x)&&(first.origin.y==second.origin.y);
}

- (void)loadInputs {
    [[NSNotificationCenter defaultCenter] removeObserver:self name:UITextFieldTextDidChangeNotification object:nil];
    while (self.inputs.count<self.programBrain.inputs.count) {//need more
        self.inputs=[self.inputs arrayByAddingObject:[self newInput]];
    }
    while (self.inputs.count<self.programBrain.inputs.count) {
        self.inputs=[self.inputs subarrayWithRange:NSMakeRange(0, self.inputs.count-1)];
    }
    UIFont *font = [[self.outputTitles lastObject] font];
    if (UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad) {
        font = [UIFont systemFontOfSize:36];
    }
    for (int n=0; n<self.inputs.count; n++) {
        UITextField *inputField = [self.inputs objectAtIndex:n];
        CGRect newFrame=[self.programBrain frameForType:ProgramViewTypeInput index:n iPad:UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM() orientationPortrait:[self portrait]];
        if (![self sameRect:inputField.frame as:newFrame]) {
            [UIView animateWithDuration:.5 delay:0 options:UIViewAnimationOptionAllowUserInteraction|UIViewAnimationOptionBeginFromCurrentState animations:^{
                inputField.frame=newFrame;
            }completion:nil];
        }
        if (![inputField isEqual:self.firstResponding]) {
            inputField.text=[self.programBrain.inputs objectAtIndex:n];
            inputField.placeholder=[self.programBrain.inputTitles objectAtIndex:n];
            inputField.font=font;
            inputField.keyboardType=UIKeyboardTypeNumbersAndPunctuation;
            inputField.textColor=[UIColor blackColor];
            inputField.backgroundColor=[UIColor whiteColor];
            inputField.secureTextEntry=NO;
            inputField.clearButtonMode=UITextFieldViewModeWhileEditing;
            inputField.clearsOnBeginEditing = NO;
            inputField.autocapitalizationType=UITextAutocapitalizationTypeNone;
            inputField.autocorrectionType=UITextAutocorrectionTypeNo;
            inputField.borderStyle=UITextBorderStyleRoundedRect;
        }
        inputField.delegate=self;
        
        if ((n==self.inputs.count-1)||self.programBrain.onlyOneInput) {
            inputField.returnKeyType=UIReturnKeyDone;
        } else {
            inputField.returnKeyType=UIReturnKeyNext;
        }
        
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyPressed) name:UITextFieldTextDidChangeNotification object:inputField];
    }
}

- (void)keyPressed {
    self.inputsChanged=YES;
    if (self.programBrain.autoCalculate) {
        [self compute];
    }
}

- (void)loadOutputs {
    [self.outputs makeObjectsPerformSelector:@selector(removeFromSuperview)];
    self.outputs=nil;
    NSMutableArray *newOutputs = [[NSMutableArray alloc] initWithCapacity:self.programBrain.outputs.count];
    for (int n=0; n<self.programBrain.outputs.count; n++) {
        UILabel *outputLabel=[[UILabel alloc] initWithFrame:[self.programBrain frameForType:ProgramViewTypeOutput index:n iPad:UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad orientationPortrait:[self portrait]]];
        outputLabel.text=[self.programBrain.outputs objectAtIndex:n];
        outputLabel.backgroundColor=[UIColor clearColor];
        outputLabel.textColor=[UIColor whiteColor];
        outputLabel.textAlignment=UITextAlignmentLeft;
        [newOutputs addObject:outputLabel];
    }
    self.outputs=[newOutputs copy];
    UIView *superView = self.outputScrollView;
    if ([self.programBrain customLayout]) {
        superView=self.inputScrollView;
    }
    for (UILabel *output in self.outputs) {
        [superView addSubview:output];
    }
}

- (void)loadSubviewsFromBrain {//all subviews
    [self loadInputs];
    [self setScrollViewSize];
    [self loadFromBrain];
}

- (void)loadFromBrain {
    [self setScrollerFrame];
    [self loadOutputs];
    [self loadOutputTitles];
    [self setScrollViewSize];//sets content size
    [self loadFormula];
    [self setScrollViewSize];
}

- (BOOL)portrait {
    return self.interfaceOrientation==UIInterfaceOrientationPortrait||self.interfaceOrientation==UIInterfaceOrientationPortraitUpsideDown;
}

- (void)loadOutputTitles {
    if (self.programBrain.outputTitles.count!=self.outputTitles.count) {
        [self.outputTitles makeObjectsPerformSelector:@selector(removeFromSuperview)];
        self.outputTitles=nil;
    }
    for (int n=0; n<self.outputTitles.count; n++) {
        UILabel *outputTitleLabel = [self.outputTitles objectAtIndex:n];
        outputTitleLabel.frame=[self.programBrain frameForType:ProgramViewTypeOutputTitle index:n iPad:UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad orientationPortrait:[self portrait]];
        outputTitleLabel.text=[self.programBrain.outputTitles objectAtIndex:n];
        outputTitleLabel.backgroundColor=[UIColor clearColor];
        outputTitleLabel.textColor=[UIColor whiteColor];
        if (self.programBrain.onlyOneInput) {
            outputTitleLabel.textAlignment=UITextAlignmentLeft;
        } else {
            outputTitleLabel.textAlignment=UITextAlignmentRight;
        }
    }
}

- (void)loadFormula {
    self.formulaDisplay.frame=[self formulaFrameIPad:UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad keyboardUp:self.keyboardOnScreen portrait:self.interfaceOrientation==UIInterfaceOrientationPortrait||self.interfaceOrientation==UIInterfaceOrientationPortraitUpsideDown];
    [self setFormulaText:self.programBrain.formula];
}

- (void)setScrollerFrame {//also sets progress bar
    self.inputScrollView.frame=[self inputScrollViewFrameIPad:UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad keyboardUp:self.keyboardOnScreen portrait:self.interfaceOrientation==UIInterfaceOrientationPortrait||self.interfaceOrientation==UIInterfaceOrientationPortraitUpsideDown];
    self.outputScrollView.frame=[self outputScrollViewFrameIPad:UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad keyboardUp:self.keyboardOnScreen portrait:self.interfaceOrientation==UIInterfaceOrientationPortrait||self.interfaceOrientation==UIInterfaceOrientationPortraitUpsideDown];
    self.progressBar.frame=self.outputScrollView.frame;
}

- (BOOL)textFieldShouldEndEditing:(UITextField *)textField
{
    self.keyboardOnScreen=NO;
    return YES;
}

- (void)textFieldDidBeginEditing:(UITextField *)textField 
{
    self.firstResponding=textField;
    self.keyboardOnScreen=YES;
}

- (void)textFieldDidEndEditing:(UITextField *)textField
{
    if (!self.programBrain.onlyOneInput) {
        self.keyboardOnScreen=NO;
        self.firstResponding.keyboardType=UIKeyboardTypeNumbersAndPunctuation;
        [self performSelector:@selector(setFirstResponding:) withObject:nil afterDelay:.1];
    }
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField
{
    [textField resignFirstResponder];
    if (textField.returnKeyType==UIReturnKeyNext) {
        UITextField *next = [self.inputs objectAtIndex:[self.inputs indexOfObject:textField]+1];
        [next becomeFirstResponder];
        return NO;
    } else {
        self.keyboardOnScreen=NO;
        [self compute];
    }
    return YES;
}
@synthesize basic;

- (void)getRidOfKeyboard
{
    for (UILabel *input in self.inputs) {
        [input resignFirstResponder];
    }
}

- (void)setFormulaText:(NSString *)html {
    NSString *fullString = [[@"<html><head><link rel=\"stylesheet\" type=\"text/css\" href=\"ProgramFormula.css\" /></head><body>" stringByAppendingString:html] stringByAppendingString:@"</body></html>"];
    if (self.basic&&!self.convert) {
        fullString = [fullString stringByReplacingOccurrencesOfString:@"ProgramFormula.css" withString:@"ProgramBasicFormula.css"];
    }
    NSString *basePath=[[NSBundle mainBundle] bundlePath];
    NSURL *baseURL = [NSURL fileURLWithPath:basePath];
    self.formulaDisplay.backgroundColor=self.view.backgroundColor;
    [self.formulaDisplay loadHTMLString:fullString baseURL:baseURL];
}

- (void)computeFromButton
{
    [self getRidOfKeyboard];
    [self compute];
}

- (void)allComputingDone {
    [self.outputScrollView flashScrollIndicators];
    [self.formulaDisplay.scrollView flashScrollIndicators];
    self.progressBar.hidden=YES;
    self.progressBar.progress=0;
    [self.activityIndicator stopAnimating];
}

- (void)steveJobs {
    [[UIApplication sharedApplication] setStatusBarStyle:UIStatusBarStyleBlackOpaque];
    WebViewController *controller = [[WebViewController alloc] init];
    controller.fileName=@"SteveJobs.html";
    controller.title=@"Steve Jobs";
    UINavigationController *navcon = [[UINavigationController alloc] initWithRootViewController:controller];
    navcon.navigationBar.barStyle=UIBarStyleBlackTranslucent;
    controller.navigationItem.leftBarButtonItem= [[UIBarButtonItem alloc] initWithTitle:@"Done" style:UIBarButtonItemStyleDone target:self action:@selector(dismissModalViewControllerAnimated:)];
    [self presentModalViewController:navcon animated:YES];
}

- (void)dismissModalViewControllerAnimated:(BOOL)animated {
    [super dismissModalViewControllerAnimated:YES];
}

- (void)convertComputeDisplay {
    NSMutableArray *programInputs= [NSMutableArray arrayWithCapacity:self.inputs.count];
    for (UITextField *input in self.inputs) {
        if ([input isEqual:self.firstResponding]) {
            [programInputs addObject:input.text];
        } else {
            [programInputs addObject:[NSString string]];
        }
    }
    __weak ProgramViewController *weakSelf=self;
    
    void(^computation)(MCCancel *) = ^(MCCancel *cancel){
        weakSelf.programBrain.inputs=[programInputs copy];
        [weakSelf.programBrain compute:cancel];
    };
    void(^updater)(void) = ^(void) {
        if (weakSelf.firstResponding.text.length) {
            for (int n=0; n<self.programBrain.inputs.count; n++) {
                UITextField *input = [self.inputs objectAtIndex:n];
                if (![self.firstResponding isEqual:input]) {
                    input.text=[self.programBrain.inputs objectAtIndex:n];
                }
            }
            [weakSelf loadFromBrain];
        }
    };
    [self performComputation:computation slow:nil andThenUpdateUIWith:updater];
}

//compute with computation first, then update ui then slowcomputation, then update ui again
- (void)performComputation:(void(^)(MCCancel *))computation slow:(void(^)(MCCancel *))slowComputation andThenUpdateUIWith:(void(^)(void))updater {
    self.cancel.cancelled=YES;//cancel all previous operations
    NSOperationQueue *queue = [[NSOperationQueue alloc] init];
    self.computationIndex++;//ui will only be updated if no new computation has been called since computation started
    int computationIndex = self.computationIndex;
    __weak ProgramViewController * weakSelf = self;
    
    MCCancel *cancel = [[MCCancel alloc] init];
    cancel.cancelled=NO;
    self.cancel=cancel;
    
    void(^combinedBlock)(void) = ^(void) {
        computation(cancel);
        if (weakSelf.computationIndex==computationIndex) {
            if (slowComputation) {//update, then do slow computation, then update again
                [[NSOperationQueue mainQueue] addOperationWithBlock:^{
                    updater();
                    [queue addOperationWithBlock:^{
                        slowComputation(cancel);
                        if (weakSelf.computationIndex==computationIndex) {
                            [[NSOperationQueue mainQueue] addOperationWithBlock:updater];
                        }
                    }];
                }];
            }
            else {//just update
                [[NSOperationQueue mainQueue] addOperationWithBlock:updater];
            }
        }
    };
    [queue addOperationWithBlock:combinedBlock];
}

- (void)compute
{
    self.inputsChanged=NO;
    if ([self.inputs containsObjectWhichPasses:^(UITextField *input) {
        NSString *manipulated = [[input.text lowercaseString] deleteSubstring:@" "];
        BOOL steve = [manipulated containsString:@"steve"];
        BOOL jobs = [manipulated containsString:@"jobs"];
        BOOL oneOrOther = steve||jobs;
        return oneOrOther;
    }]) {
        [self getRidOfKeyboard];
        [self steveJobs];
        return;
    }
    if (self.convert) {
        if (self.programBrain.onlyOneInput) {
            [self convertComputeDisplay];
            return;
        }
    }
    if (!self.programBrain.autoCalculate) [self getRidOfKeyboard];
    NSMutableArray *newInputs = [NSMutableArray arrayWithCapacity:self.programBrain.inputs.count];
    for (UILabel *input in self.inputs) {
        [newInputs addObject:input.text];
    }
    self.programBrain.inputs=[newInputs copy];
    [self setFormulaText:self.programBrain.formula];
    self.title = self.programBrain.name;
    
    void(^updateUIBlock)(void) = ^{
        [self loadSubviewsFromBrain];
        [self allComputingDone];
    };

    void(^computeBlock)(MCCancel *) = ^(MCCancel *cancel){
        [self.programBrain compute:cancel];
    };
    
    void(^slowCompute)(MCCancel *) = ^(MCCancel *cancel) {
        [self.programBrain slowCompute:cancel];
    };
    
    [self performComputation:computeBlock slow:slowCompute andThenUpdateUIWith:updateUIBlock];
    [self.activityIndicator startAnimating];
}

@synthesize inputs=_inputs;
@synthesize outputs=_outputs;
@synthesize outputTitles=_outputTitles;

- (void)theKeyboardAppeared:(NSNotification *)notification
{
    self.keyboardOnScreen=YES;
    [self resetFrames];
}

- (void)theKeyboardDisappeared:(NSNotification *)notification
{
    self.keyboardOnScreen=NO;
    [self resetFrames];
    self.inputScrollView.contentOffset=CGPointZero;
}

#pragma mark - View lifecycle

- (void)viewDidLayoutSubviews {
    [self resetFrames];
}

- (void)setUpInputsAndOutputs
{
    [self loadInputs];
    [self loadOutputTitles];
    [self loadOutputs];
}

- (void)setScrollViewSize
{
    double lowestPoint = 0;
    double rightMostPoint = 0;
    for (UITextField *field in self.inputs) {
        double fieldLowestPoint = field.frame.size.height+field.frame.origin.y;
        double fieldRightMostPoint = field.frame.size.width+field.frame.origin.x;
        if (fieldLowestPoint > lowestPoint) {
            lowestPoint=fieldLowestPoint;
        }
        if (fieldRightMostPoint > rightMostPoint) {
            rightMostPoint=fieldRightMostPoint;
        }
    }
    self.inputScrollView.contentSize=CGSizeMake(rightMostPoint, lowestPoint);
    rightMostPoint=0;
    lowestPoint=0;
    for (UILabel *output in self.outputs) {
        double outputLowestPoint = output.frame.size.height+output.frame.origin.y;
        double outputRightMostPoint = output.frame.size.width+output.frame.origin.x;
        if (outputLowestPoint > lowestPoint) {
            lowestPoint = outputLowestPoint;
        }
        if (outputRightMostPoint > rightMostPoint) {
            rightMostPoint = outputRightMostPoint;
        }
    }
    for (UILabel *outputTitle in self.outputTitles) {
        double outputTitleLowestPoint = outputTitle.frame.size.height+outputTitle.frame.origin.y;
        double outputTitleRightMostPoint = outputTitle.frame.size.width+outputTitle.frame.origin.x;
        if (outputTitleLowestPoint > lowestPoint) {
            lowestPoint = outputTitleLowestPoint;
        }
        if (outputTitleRightMostPoint > rightMostPoint) {
            rightMostPoint = outputTitleRightMostPoint;
        }
    }
    self.outputScrollView.contentSize = CGSizeMake(rightMostPoint, lowestPoint);
    
    if ([self.programBrain customLayout]) {
        double lowestPoint = 0;
        double rightMostPoint = 0;
        for (UITextField *field in self.inputs) {
            double fieldLowestPoint = field.frame.size.height+field.frame.origin.y;
            double fieldRightMostPoint = field.frame.size.width+field.frame.origin.x;
            if (fieldLowestPoint > lowestPoint) {
                lowestPoint=fieldLowestPoint;
            }
            if (fieldRightMostPoint > rightMostPoint) {
                rightMostPoint=fieldRightMostPoint;
            }
        }
        for (UILabel *output in self.outputs) {
            double outputLowestPoint = output.frame.size.height+output.frame.origin.y;
            double outputRightMostPoint = output.frame.size.width+output.frame.origin.x;
            if (outputLowestPoint > lowestPoint) {
                lowestPoint = outputLowestPoint;
            }
            if (outputRightMostPoint > rightMostPoint) {
                rightMostPoint = outputRightMostPoint;
            }
        }
        for (UILabel *outputTitle in self.outputTitles) {
            double outputTitleLowestPoint = outputTitle.frame.size.height+outputTitle.frame.origin.y;
            double outputTitleRightMostPoint = outputTitle.frame.size.width+outputTitle.frame.origin.x;
            if (outputTitleLowestPoint > lowestPoint) {
                lowestPoint = outputTitleLowestPoint;
            }
            if (outputTitleRightMostPoint > rightMostPoint) {
                rightMostPoint = outputTitleRightMostPoint;
            }
        }
        self.inputScrollView.contentSize = CGSizeMake(rightMostPoint, lowestPoint);
    }
    [self.inputScrollView flashScrollIndicators];
    [self.outputScrollView flashScrollIndicators];
}

- (NSArray *)outputTitles {
    if (!_outputTitles) {
        NSMutableArray *array = [NSMutableArray arrayWithCapacity:self.programBrain.outputTitles.count];
        for (int n=0; n<self.programBrain.outputTitles.count; n++) {
            UILabel *outputTitle = [[UILabel alloc] init];
            outputTitle.text=[self.programBrain.outputTitles objectAtIndex:n];
            [array addObject:outputTitle];
        }
        _outputTitles=[NSArray arrayWithArray:array];
        UIView *superView = self.outputScrollView;
        if ([self.programBrain customLayout]) {
            superView=self.inputScrollView;
        }
        for (UILabel *outputTitle in _outputTitles) {
            [superView addSubview:outputTitle];
        }
    }
    return _outputTitles;
}

- (UITextField *)newInput {
    UITextField *input = [[UITextField alloc] init];
    input.delegate=self;
    [self.inputScrollView addSubview:input];
    return input;
}

- (NSArray *)inputs {
    if (!_inputs) {
        NSMutableArray *array = [NSMutableArray arrayWithCapacity:self.programBrain.inputs.count];
        for (int n=0; n<self.programBrain.inputs.count; n++) {
            [array addObject:[self newInput]];
        }
        _inputs=[array copy];
    }
    return _inputs;
}

- (NSArray *)outputs {
    if (!_outputs) {
        NSMutableArray *array = [NSMutableArray arrayWithCapacity:self.programBrain.outputs.count];
        for (int n=0; n<self.programBrain.outputs.count; n++) {
            UILabel *output = [[UILabel alloc] init];
            [array addObject:output];
        }
        _outputs = [NSArray arrayWithArray:array];
        UIView *superView = self.outputScrollView;
        if ([self.programBrain customLayout]) {
            superView=self.inputScrollView;
        }
        for (UILabel *output in _outputs) {
            [superView addSubview:output];
        }
    }
    return _outputs;
}
- (void)move:(UIView *)view down:(double)distance
{
    view.frame = CGRectMake(view.frame.origin.x, view.frame.origin.y+distance, view.frame.size.width, view.frame.size.height);
}

- (void)viewDidDisappear:(BOOL)animated {
    [self.programBrain storeValues];
    self.cancel.cancelled=YES;
    [super viewDidDisappear:animated];
}

- (void)viewDidLoad
{
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(theKeyboardAppeared:) name:UIKeyboardDidShowNotification object:self.view.window];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(theKeyboardDisappeared:) name:UIKeyboardDidHideNotification object:self.view.window];
    [super viewDidLoad];
    
    if (self.programBrain.graph) {
        self.leftBarButtonItem.target=self;
        self.leftBarButtonItem.action=@selector(graphEquation);
        self.leftBarButtonItem.title=@"Graph";
    }
    [self setUpInputsAndOutputs];
    [self setScrollViewSize];
    [self setFormulaText:self.programBrain.formula];
    self.title = self.programBrain.name;
    [self allComputingDone];
    self.keyboardOnScreen=NO;
    [self resetFrames];
    if (self.navigationController.navigationBar.barStyle==UIBarStyleDefault) {
        self.view.backgroundColor=[UIColor colorWithRed:0 green:0 blue:.9 alpha:1];
        [UIApplication sharedApplication].statusBarStyle=UIStatusBarStyleDefault;
    } else {
        [UIApplication sharedApplication].statusBarStyle=UIStatusBarStyleBlackOpaque;
    }
    
    if (!self.programBrain.onlyOneInput){
        UITapGestureRecognizer *tapSaveToX = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(saveToX:)];
        [[[self.outputs lastObject] superview] addGestureRecognizer:tapSaveToX];
    }
    
    UIBarButtonItem *barButton = [[UIBarButtonItem alloc] initWithTitle:@"Compute" style:UIBarButtonItemStyleDone target:self action:@selector(computeFromButton)];
    self.navigationItem.rightBarButtonItem=barButton;
}

@synthesize keyboardOnScreen=_keyboardOnScreen;

- (IBAction)clearInputs:(id)sender {
    for (UITextField *field in self.inputs) {
        field.text=@"";
    }
}

- (void)releaseStuff
{
    self.inputs=nil;
    self.outputs=nil;
    self.outputTitles=nil;
    self.formulaDisplay = nil;
    self.programBrain=nil;
}

- (void)viewDidUnload
{
    [self releaseStuff];
    [self setProgressBar:nil];
    leftBarButtonItem = nil;
    [self setLeftBarButtonItem:nil];
    [super viewDidUnload];
}

- (void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [self releaseStuff];
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    return YES;
}

@end
