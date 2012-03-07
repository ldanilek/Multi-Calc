//
//  ProgramViewController.m
//  Programs
//
//  Created by Lee Danilek on 8/2/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "ProgramViewController.h"

@interface ProgramViewController() <UIAlertViewDelegate, UITextFieldDelegate>

- (void)resetFrames;
- (CGRect)scrollViewFrameIPad:(BOOL)iPad keyboardUp:(BOOL)keyboard portrait:(BOOL)portrait navigationBarWhite:(BOOL)white;
@property (weak, nonatomic) IBOutlet UIProgressView *progressBar;

@end

@implementation ProgramViewController
@synthesize progressBar;

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [self resetFrames];
    [self.scrollView flashScrollIndicators];
}

- (CGRect)formulaFrameIPad:(BOOL)iPad keyboardUp:(BOOL)keyboard portrait:(BOOL)portrait
{
    CGRect final = self.formulaDisplay.frame;
    final.origin.x = 10;
    if (portrait) {
        final.size.width=[[UIScreen mainScreen] bounds].size.width-20;
    } else {
        final.size.width=[[UIScreen mainScreen] bounds].size.height-20;
    }
    if (iPad) {
        if (portrait) {
            final.size.height=400;
            if (keyboard) {
                final.origin.y=800;
            } else {
                final.origin.y=600;
            }
        } else {;
            final.size.height=300;
            if (keyboard) {
                final.origin.y=600;
            } else {
                final.origin.y=500;
            }
        }
    } else {//phone
        if (portrait) {
            final.size.height=160;
            if (keyboard) {
                final.origin.y = 300;
            } else {
                final.origin.y = 260;
            }
        } else {;
            final.size.height=90;
            if (keyboard) {
                final.origin.y=200;
            } else {
                final.origin.y=185;
            }
        }
    }
    return final;
}

- (CGRect)scrollViewFrameIPad:(BOOL)iPad keyboardUp:(BOOL)keyboard portrait:(BOOL)portrait navigationBarWhite:(BOOL)white
{
    CGRect final = self.scrollView.frame;
    final.origin.x = 0;
    if (portrait) {
        final.size.width=[[UIScreen mainScreen] bounds].size.width;
    } else {
        final.size.width=[[UIScreen mainScreen] bounds].size.height;
    }
    if (white) {
        final.origin.y=0;
    } else {
        if (portrait) {
            if (iPad) {
                final.origin.y=45;
            } else {
                final.origin.y=45;
            }
        } else {
            if (iPad) {
                final.origin.y=45;
            } else {
                final.origin.y=33;
            }
            
        }
    }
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

@synthesize calculationDelegate = _calculationDelegate;

- (NSArray *)outputsAndInputs {
    NSMutableArray *array = [[NSMutableArray alloc] init];
    if (!onlyInputs) {
        for (UILabel *outputLabel in self.outputTitles) {
            if (outputLabel.text) {
                [array addObject:outputLabel.text];
            }
            
        }
    }
    for (UITextField *inputLabel in self.inputs) {
        if (inputLabel.placeholder!=@"") {
            [array addObject:inputLabel.text];
        }
        
    }
    return [array copy];
}

- (NSArray *)outputsAndInputValues {
    NSMutableArray *array = [[NSMutableArray alloc] init];
    if (!onlyInputs) {
        for (UILabel *outputLabel in self.outputs) {
            [array addObject:outputLabel.text];
        }
    }
    for (UILabel *inputLabel in self.inputs) {
        [array addObject:inputLabel.text];
    }
    return [array copy];
}

- (void)modifyQuikCalc:(ProgramQuikCalc *)calc
{
    calc.view.backgroundColor=[UIColor colorWithRed:0 green:0 blue:0 alpha:.6];
    calc.outputsAndInputsToUse=[self outputsAndInputValues];
    calc.orderedListOutputInputTitles=[self outputsAndInputs];
    calc.delegate=self;
    calc.calculateDelegate = self.programBrain.delegate;
}

- (IBAction)quikCalc:(id)sender
{
    ProgramQuikCalc *quikCalc = [[ProgramQuikCalc alloc] init];
    [self modifyQuikCalc:quikCalc];
    [self presentModalViewController:quikCalc animated:YES];
}

- (IBAction)saveToAns:(UITapGestureRecognizer *)tap
{
    CGPoint point = [tap locationInView:self.scrollView];
    UILabel *outputLabelTappedOn = nil;
    for (UILabel *output in self.outputs) {
        if (CGRectContainsPoint(output.frame, point)) {
            outputLabelTappedOn=output;
        }
    }
    
    if (outputLabelTappedOn) {
        NSString *setter = [outputLabelTappedOn.text stringByAppendingString:@"→Ans?"];
        UIAlertView *alert = [[UIAlertView alloc] initWithTitle:@"Set Answer" message:setter delegate:self cancelButtonTitle:@"Cancel" otherButtonTitles:@"OK", nil];
        [alert show];
    }
}

- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex {
    if (buttonIndex!=[alertView cancelButtonIndex]) {
        [alertView.message analyzeVariableSetterDelegate:self.calculationDelegate];
    }
}

@synthesize firstResponding;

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
    /*if (!onlyInputs) {//for store button (gets in the way)
        UIView *accessoryView = [[UIView alloc] initWithFrame:[self accessoryViewFrame]];
        accessoryView.backgroundColor=[UIColor lightGrayColor];
        accessoryView.alpha=.2;
        UIButton *storeButton = [UIButton buttonWithType:UIButtonTypeRoundedRect];
        storeButton.frame=CGRectMake(0, 0, 80, 30);
        //storeButton.backgroundColor=[UIColor yellowColor];
        [storeButton setTitle:STORE forState:UIControlStateNormal];
        [storeButton addTarget:self action:@selector(extraButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
        [accessoryView addSubview:storeButton];
        textField.inputAccessoryView=accessoryView;
    }*/
    if (self.navigationController.navigationBar.barStyle==UIBarStyleDefault) {
        textField.keyboardAppearance=UIKeyboardAppearanceDefault;
    } else {
        textField.keyboardAppearance=UIKeyboardAppearanceAlert;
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
        inputTextField.frame=[self.programBrain frameForType:input index:[self.inputs indexOfObject:inputTextField] iPad:UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM() orientationPortrait:[self portrait] convert:onlyInputs];
    }
}

- (BOOL)sameRect:(CGRect)first as:(CGRect)second {
    return (first.size.width==second.size.width)&&(first.size.height==second.size.height)&&(first.origin.x==second.origin.x)&&(first.origin.y==second.origin.y);
}

- (void)loadInputs {
    if (self.inputs.count!=self.programBrain.inputs.count) {
        [self.inputs makeObjectsPerformSelector:@selector(removeFromSuperview)];
        self.inputs=nil;
    }
    UIFont *font = [[self.outputTitles lastObject] font];
    if (UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad) {
        font = [UIFont fontWithName:@"Name?" size:36];
    }
    for (int n=0; n<self.inputs.count; n++) {
        UITextField *inputField = [self.inputs objectAtIndex:n];
        CGRect newFrame=[self.programBrain frameForType:input index:n iPad:UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM() orientationPortrait:[self portrait] convert:onlyInputs];
        if (![self sameRect:inputField.frame as:newFrame]) {
            [UIView animateWithDuration:.5 delay:0 options:UIViewAnimationOptionAllowUserInteraction|UIViewAnimationOptionBeginFromCurrentState animations:^{
                inputField.frame=newFrame;
            }completion:nil];
        }
        inputField.text=[self.programBrain.inputs objectAtIndex:n];
        inputField.placeholder=[self.programBrain.inputTitles objectAtIndex:n];
        inputField.font=font;
        inputField.keyboardType=UIKeyboardTypeNumbersAndPunctuation;
        inputField.textColor=[UIColor blackColor];
        inputField.backgroundColor=[UIColor whiteColor];
        inputField.delegate=self;
        inputField.borderStyle=UITextBorderStyleRoundedRect;
        
        inputField.clearButtonMode=UITextFieldViewModeWhileEditing;
        inputField.clearsOnBeginEditing = NO;
        inputField.autocapitalizationType=UITextAutocapitalizationTypeNone;
        inputField.autocorrectionType=UITextAutocorrectionTypeNo;
        inputField.returnKeyType=UIReturnKeyDone;
        inputField.secureTextEntry=NO;
        
    }
}

- (void)loadOutputs {
    [self.outputs makeObjectsPerformSelector:@selector(removeFromSuperview)];
    self.outputs=nil;
    NSMutableArray *newOutputs = [[NSMutableArray alloc] initWithCapacity:self.programBrain.outputs.count];
    for (int n=0; n<self.programBrain.outputs.count; n++) {
        UILabel *outputLabel=[[UILabel alloc] initWithFrame:[self.programBrain frameForType:output index:n iPad:UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad orientationPortrait:[self portrait] convert:onlyInputs]];
        outputLabel.text=[self.programBrain.outputs objectAtIndex:n];
        outputLabel.backgroundColor=[UIColor clearColor];
        outputLabel.textColor=[UIColor whiteColor];
        [newOutputs addObject:outputLabel];
    }
    self.outputs=[newOutputs copy];
    for (UILabel *output in self.outputs) {
        [self.viewToScroll addSubview:output];
    }
}

- (void)loadSubviewsFromBrain {//all subviews
    [self loadInputs];
    [self loadFromBrain];
}

- (void)loadFromBrain {
    [self setScrollerFrame];
    [self loadOutputs];
    [self loadOutputTitles];
    [self setScrollViewSize];//sets content size
    [self loadFormula];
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
        outputTitleLabel.frame=[self.programBrain frameForType:outputTitle index:n iPad:UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad orientationPortrait:[self portrait] convert:onlyInputs];
        outputTitleLabel.text=[self.programBrain.outputTitles objectAtIndex:n];
        outputTitleLabel.backgroundColor=[UIColor clearColor];
        outputTitleLabel.textColor=[UIColor whiteColor];
    }
}

- (void)loadFormula {
    self.formulaDisplay.frame=[self formulaFrameIPad:UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad keyboardUp:self.keyboardOnScreen portrait:self.interfaceOrientation==UIInterfaceOrientationPortrait||self.interfaceOrientation==UIInterfaceOrientationPortraitUpsideDown];
    [self setFormulaText:self.programBrain.formula];
}

- (void)setScrollerFrame {//also sets progress bar
    self.scrollView.frame=[self scrollViewFrameIPad:UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad keyboardUp:self.keyboardOnScreen portrait:self.interfaceOrientation==UIInterfaceOrientationPortrait||self.interfaceOrientation==UIInterfaceOrientationPortraitUpsideDown navigationBarWhite:self.navigationController.navigationBar.barStyle==UIBarStyleDefault];
    self.progressBar.frame=self.scrollView.frame;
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
    if ((![textField.text rangeOfString:@"→"].length)&&(shouldAutoUpdate)) {
        [self performSelector:@selector(autoCalculate) withObject:nil afterDelay:.2];
    }
}

- (void)autoCalculate
{
    [self compute];
    [self performSelector:@selector(autoCalculate) withObject:nil afterDelay:.2];
}

- (void)textFieldDidEndEditing:(UITextField *)textField
{
    self.keyboardOnScreen=NO;
    self.firstResponding.keyboardType=UIKeyboardTypeNumbersAndPunctuation;
    self.firstResponding=nil;
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(autoCalculate) object:nil];
    [textField resignFirstResponder];//Ha Ha! it works! (getting rid of keyboard)
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField
{
    self.keyboardOnScreen=NO;
    [textField resignFirstResponder];
    [self compute];
    return YES;
}
@synthesize basic;

@synthesize scrollView;
@synthesize viewToScroll;

@synthesize formulaDisplay;

- (void)getRidOfKeyboard
{
    for (UILabel *input in self.inputs) {
        [input resignFirstResponder];
    }
}

- (void)setFormulaText:(NSString *)html {
    NSString *fullString = [[@"<html><head><link rel=\"stylesheet\" type=\"text/css\" href=\"ProgramFormula.css\" /></head><body>" stringByAppendingString:html] stringByAppendingString:@"</body></html>"];
    NSString *basePath=[[NSBundle mainBundle] bundlePath];
    NSURL *baseURL = [NSURL fileURLWithPath:basePath];
    [self.formulaDisplay loadHTMLString:fullString baseURL:baseURL];
}

- (void)computeFromButton
{
    [self getRidOfKeyboard];
    [self compute];
}

- (void)allComputingDone {
    self.progressBar.hidden=YES;
    self.progressBar.progress=0;
}

- (void)steveJobs {
    self.title=@"Steve Jobs";
    self.programBrain.outputs = [NSArray arrayWithObjects:@"iGenius", @"Apple 1", @"Apple 2", @"Lisa", @"Macintosh", @"iMac", @"Macbook", @"Macbook Pro", @"iPod Classic", @"iPod Mini", @"Macbook Air", @"iPod Nano", @"iPod Shuffle", @"iPhone", @"iPod Touch", @"iPad", nil];
    [self setFormulaText:@"<p>Original:</p><p>Here’s to the crazy ones. The misfits. The rebels. The troublemakers. The round pegs in the square holes. The ones who see things differently. They’re not fond of rules. And they have no respect for the status quo. You can quote them, disagree with them, glorify or vilify them. About the only thing you can’t do is ignore them. Because they change things. They invent. They imagine. They heal. They explore. They create. They inspire. They push the human race forward. Maybe they have to be crazy. How else can you stare at an empty canvas and see a work of art? Or sit in silence and hear a song that’s never been written? Or gaze at a red planet and see a laboratory on wheels? We make tools for these kinds of people. While some see them as the crazy ones, we see genius. Because the people who are crazy enough to think they can change the world, are the ones who do.</p><p> Full version: Here’s to the crazy ones. The misfits. The rebels. The troublemakers. The round pegs in the square holes. The ones who see things differently. They’re not fond of rules. And they have no respect for the status quo. You can quote them, disagree with them, glorify or vilify them. About the only thing you can’t do is ignore them. Because they change things. They push the human race forward. While some may see them as the crazy ones, we see genius. Because the people who are crazy enough to think they can change the world, are the ones who do. - Apple Inc.</p><p> Short version: Here’s to the crazy ones. The rebels. The troublemakers. The ones who see things differently. While some may see them as the crazy ones, we see genius. Because the people who are crazy enough to think they can change the world, are the ones who do. -</p>"];
    
    [self setUpInputsAndOutputs];
    [self setScrollViewSize];
    [self getRidOfKeyboard];
    shouldCalculate=NO;
}

- (void)setUpInput:(int)index {
    UITextField *inputField=[[UITextField alloc] init];
    CGRect newFrame=[self.programBrain frameForType:input index:index iPad:UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM() orientationPortrait:[self portrait] convert:onlyInputs];
    if (![self sameRect:inputField.frame as:newFrame]) {
        [UIView animateWithDuration:.5 delay:0 options:UIViewAnimationOptionAllowUserInteraction|UIViewAnimationOptionBeginFromCurrentState animations:^{
            inputField.frame=newFrame;
        }completion:nil];
    }
    UIFont *font = [[self.outputTitles lastObject] font];
    if (UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad) {
        font = [UIFont fontWithName:@"Name?" size:36];
    }
    inputField.text=[self.programBrain.inputs objectAtIndex:index];
    inputField.placeholder=[self.programBrain.inputTitles objectAtIndex:index];
    inputField.font=font;
    inputField.keyboardType=UIKeyboardTypeNumbersAndPunctuation;
    inputField.textColor=[UIColor blackColor];
    inputField.backgroundColor=[UIColor whiteColor];
    inputField.delegate=self;
    inputField.borderStyle=UITextBorderStyleRoundedRect;
    
    inputField.clearButtonMode=UITextFieldViewModeWhileEditing;
    inputField.clearsOnBeginEditing = NO;
    inputField.autocapitalizationType=UITextAutocapitalizationTypeNone;
    inputField.autocorrectionType=UITextAutocorrectionTypeNo;
    inputField.returnKeyType=UIReturnKeyDone;
    inputField.secureTextEntry=NO;
    
    self.inputs=[self.inputs arrayByAddingObject:inputField];
    [self.view addSubview:inputField];
}

- (void)convertComputeDisplay {
    BOOL inputsSameAsOutputs = YES;
    for (int n=0; n<self.inputs.count; n++) {
        if (self.outputs.count>n) {
            BOOL sameN = [[[self.inputs objectAtIndex:n] text] equals:[self.programBrain.inputs objectAtIndex:n]];
            inputsSameAsOutputs=(inputsSameAsOutputs&&sameN);
        } else {
            inputsSameAsOutputs=NO;
        }
    }
    if (inputsSameAsOutputs) {
        [self allComputingDone];
        return;
    }
    NSMutableArray *programInputs= [NSMutableArray arrayWithCapacity:self.inputs.count];
    for (UITextField *input in self.inputs) {
        if ([input isEqual:self.firstResponding]) {
            [programInputs addObject:input.text];
        } else {
            [programInputs addObject:@""];
        }
    }
    self.programBrain.inputs=[programInputs copy];
    [self.programBrain compute];
    if (self.firstResponding.text.length) {
        while (self.programBrain.inputs.count>self.inputs.count) {
            [self setUpInput:self.inputs.count+1];
        }
        while (self.programBrain.inputs.count<self.inputs.count) {
            [[self.inputs lastObject] removeFromSuperview];
            self.inputs=[self.inputs subarrayWithRange:NSMakeRange(0, self.inputs.count-1)];
        }
        for (int n=0; n<self.programBrain.inputs.count; n++) {
            UITextField *input = [self.inputs objectAtIndex:n];
            if (![self.firstResponding isEqual:input]) {
                input.text=[self.programBrain.inputs objectAtIndex:n];
            }
        }
        [self loadFromBrain];
    }
}

- (void)compute
{
    if (self.convert) {
        if (self.programBrain.onlyOneInput) {
            [self convertComputeDisplay];
            return;
        }
    }
    if (!shouldAutoUpdate) [self getRidOfKeyboard];
    
    if ([[[self.inputs objectAtIndex:0] text] equals:@"Steve"]||[[[self.inputs objectAtIndex:0] text] equals:@"Jobs"]||[[[self.inputs objectAtIndex:0] text] equals:@"Steve Jobs"]) {
        [self steveJobs];
    } else {
        NSMutableArray *newInputs = [NSMutableArray arrayWithCapacity:self.programBrain.inputs.count];
        for (UILabel *input in self.inputs) {
            [newInputs addObject:input.text];
        }
        self.programBrain.inputs=[newInputs copy];
        [self setFormulaText:self.programBrain.formula];
        self.title = self.programBrain.name;
    }
    dispatch_queue_t computeQueue = dispatch_queue_create("Compute Queue", NULL);//my first queue
    
    dispatch_async(computeQueue, ^{//frees up main queue for interaction while processing
        
        if (shouldCalculate) [self.programBrain compute];
        
        dispatch_async(dispatch_get_main_queue(), ^{//UI in main thread
            [self loadSubviewsFromBrain];
            [self allComputingDone];
        });
    });
    dispatch_release(computeQueue);//won't go away until queue empty
}

@synthesize inputs=_inputs;
@synthesize outputs=_outputs;
@synthesize outputTitles=_outputTitles;

@synthesize programBrain;

- (void)theKeyboardAppeared:(NSNotification *)notification
{
    self.keyboardOnScreen=YES;
    [self resetFrames];
    
    for (UILabel *input in self.inputs) {
        if (input.isFirstResponder) {
            [self.scrollView scrollRectToVisible:input.frame animated:YES];
        }
    }
}

- (void)theKeyboardDisappeared:(NSNotification *)notification
{
    self.keyboardOnScreen=NO;
    [self resetFrames];
    
    [scrollView scrollRectToVisible:[[self.outputs objectAtIndex:0] frame] animated:YES];
}

- (id)initWithProgramName:(NSString *)programName delegate:(id <DurationConvertDelegateProtocol, MathematicAnalyzationDelegate>)delegate
{
    self = [super init];
    if (self){
        
        if ([programName isEqualToString:@"Pythagorean Theorem"]){
            self.programBrain = [[PythagoreanBrain alloc] init];
        } else if ([programName isEqualToString:@"Quadratic Formula"]){
            self.programBrain = [[QuadraticFormulaBrain alloc] init];
        } else if ([programName isEqualToString:@"Solve Triangle"]){
            self.programBrain = [[CosinesBrain alloc] init];
        } else if ([programName isEqualToString:@"Logarithmic Base Change"]){
            self.programBrain = [[LogBaseChangeBrain alloc] init];
        } else if ([programName isEqualToString:@"Function Roots"]){
            self.programBrain = [[RootsBrain alloc] init];
        } else if ([programName isEqualToString:@"Distance Formula"]){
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
        } else if ([programName isEqualToString:@"Gravity"]) {
            self.programBrain = [[GravityBrain alloc] init];
        } else if ([programName isEqualToString:@"Work / Rate"]) {
            self.programBrain = [[RateBrain alloc] init];
        } else if ([programName isEqualToString:@"Base"]) {
            self.programBrain = [[BaseConvert alloc] init];
        } else if ([programName isEqualToString:@"Permutation/Combination"]) {
            self.programBrain = [[PermutComboBrain alloc] init];
        } else if ([programName isEqualToString:@"Set Analyze"]) {
            self.programBrain = [[SetBrain alloc] init];
        } else if ([programName isEqualToString:@"Code"]) {
            self.programBrain = [[CodeBrain alloc] init];
        } else if ([programName isEqualToString:@"Weight"]) {
            self.programBrain = [[WeightConvert alloc] init];
        } else if ([programName isEqualToString:@"Pressure"]) {
            self.programBrain = [[PressureConvert alloc] init];
        } else if ([programName isEqualToString:@"Vectors"]) {
            self.programBrain = [[VectorBrain alloc] init];
        } else if ([programName isEqualToString:@"Polygon Area"]) {
            self.programBrain = [[PolygonAreaBrain alloc] init];
        } else if ([programName isEqualToString:@"Plane"]) {
            self.programBrain = [[PlaneBrain alloc] init];
        }//!brains are released when dealloc
        self.calculationDelegate=delegate;
        self.programBrain.delegate = self.calculationDelegate;
        
        //notifications
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(theKeyboardAppeared:) name:UIKeyboardDidShowNotification object:self.view.window];
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(theKeyboardDisappeared:) name:UIKeyboardDidHideNotification object:self.view.window];
    }
    return self;
}
#pragma mark - View lifecycle

- (void)viewDidLayoutSubviews {
    [self resetFrames];
}

- (void)setUpInputsAndOutputs
{
    shouldCalculate= YES;
    onlyInputs=[self.programBrain.inputs isEqual:self.programBrain.outputs]&&[programBrain onlyOneInput];
    //inputs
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
    self.scrollView.contentSize = CGSizeMake(rightMostPoint, lowestPoint);
}

- (NSArray *)outputTitles {
    if (!_outputTitles) {
        NSMutableArray *array = [NSMutableArray arrayWithCapacity:self.programBrain.outputTitles.count];
        for (int n=0; n<self.programBrain.outputTitles.count; n++) {
            UILabel *outputTitle = [[UILabel alloc] init];
            [array addObject:outputTitle];
        }
        _outputTitles=[NSArray arrayWithArray:array];
        for (UILabel *outputTitle in _outputTitles) {
            [self.scrollView addSubview:outputTitle];
        }
    }
    return _outputTitles;
}

- (NSArray *)inputs {
    if (!_inputs) {
        NSMutableArray *array = [NSMutableArray arrayWithCapacity:self.programBrain.inputs.count];
        for (int n=0; n<self.programBrain.inputs.count; n++) {
            UITextField *input = [[UITextField alloc] init];
            [array addObject:input];
        }
        _inputs=[NSArray arrayWithArray:array];
        for (UITextField *field in _inputs) {
            [self.scrollView addSubview:field];
            field.delegate=self;
            //set style?
        }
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
        for (UILabel *output in _outputs) {
            [self.scrollView addSubview:output];
        }
    }
    return _outputs;
}
- (void)move:(UIView *)view down:(double)distance
{
    view.frame = CGRectMake(view.frame.origin.x, view.frame.origin.y+distance, view.frame.size.width, view.frame.size.height);
}

- (void)viewDidLoad
{
    [self setUpInputsAndOutputs];
    [self setScrollViewSize];
    self.programBrain.delegate =self.calculationDelegate;
    [self setFormulaText:self.programBrain.formula];
    self.title = self.programBrain.name;
    [super viewDidLoad];
}

@synthesize keyboardOnScreen;

- (void)viewWillAppear:(BOOL)animated
{
    id list = [[self.navigationController viewControllers] objectAtIndex:0];
    [self allComputingDone];
    self.programBrain.delegate=(id <MathematicAnalyzationDelegate>)[list delegate];
    //self.programBrain.delegate=(id <ProgramBrainDelegateProtocol>)[list delegate];
    self.keyboardOnScreen=NO;
    [self resetFrames];
    if (self.navigationController.navigationBar.barStyle==UIBarStyleDefault) {
        self.view.backgroundColor=[UIColor colorWithRed:0 green:0 blue:.9 alpha:1];
        [UIApplication sharedApplication].statusBarStyle=UIStatusBarStyleDefault;
    } else {
        [UIApplication sharedApplication].statusBarStyle=UIStatusBarStyleBlackOpaque;
    }
    NSString *settingName = nil;
    if (self.basic) {
        if (self.convert) {
            settingName=@"Convert Auto-Calculate";
        } else {
            settingName=@"Basic Auto-Calculate";
        }
    } else {
        settingName=@"Advanced Auto-Calculate";
    }
    shouldAutoUpdate = [self.programBrain.delegate valueForSettingTitle:settingName];
    
    if (!onlyInputs){
        UITapGestureRecognizer *tapSaveToAns = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(saveToAns:)];
        [self.viewToScroll addGestureRecognizer:tapSaveToAns];
    }
    
    UIBarButtonItem *barButton = [[UIBarButtonItem alloc] initWithTitle:@"Compute" style:UIBarButtonItemStyleDone target:self action:@selector(computeFromButton)];
    self.navigationItem.rightBarButtonItem=barButton;
    
    [super viewWillAppear:animated];
}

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
    [super viewDidUnload];
}

- (void)dealloc
{
    [self releaseStuff];
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    return YES;
}

@end
