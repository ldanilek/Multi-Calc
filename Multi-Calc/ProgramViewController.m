//
//  ProgramViewController.m
//  Programs
//
//  Created by Lee Danilek on 8/2/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "ProgramViewController.h"
#import <AudioToolbox/AudioToolbox.h>

@interface ProgramViewController() <UIAlertViewDelegate>

- (void)resetFrames;
- (CGRect)scrollViewFrameIPad:(BOOL)iPad keyboardUp:(BOOL)keyboard portrait:(BOOL)portrait navigationBarWhite:(BOOL)white;

@end

#define FIRST_TIME_KEY @"ProgramOpenedBefore"

@implementation ProgramViewController

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    if (onlyInputs) {
        self.storeButton.hidden=YES;
    }
    [self resetFrames];
    [self.scrollView flashScrollIndicators];
    /*
    if (![[NSUserDefaults standardUserDefaults] boolForKey:FIRST_TIME_KEY]) {
        UIAlertView *alert=[[UIAlertView alloc] initWithTitle:@"Welcome to Programs!" message:@"Type inputs on the left, hit compute or done, and read outputs on the right. Formula/Information about the program is below." delegate:self cancelButtonTitle:@"Later" otherButtonTitles:@"OK!", nil];
        [alert show];
    }*/
}

#define STOREBUTTONSIZE 30
- (CGRect)storeButtonFrameIPad:(BOOL)iPad keyboardUp:(BOOL)keyboard portrait:(BOOL)portrait navigationBarWhite:(BOOL)white {
    CGRect final = self.storeButton.frame;
    if (keyboard) {
        CGRect scrollFrame = [self scrollViewFrameIPad:iPad keyboardUp:YES portrait:portrait navigationBarWhite:white];
        final.size.width=STOREBUTTONSIZE;
        final.size.height=STOREBUTTONSIZE;
        final.origin.x=scrollFrame.size.width-STOREBUTTONSIZE + scrollFrame.origin.x;
        final.origin.y=scrollFrame.size.height-STOREBUTTONSIZE + scrollFrame.origin.y;
        return final;
    } else {
        return CGRectMake(-100, -100, 10, 10);
    }
    return final;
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
            if (outputLabel.text!=@"") {
                [array addObject:outputLabel.text];
            }
            
        }
    }
    for (UILabel *inputLabel in self.inputTitles) {
        if (inputLabel.text!=@"") {
            [array addObject:inputLabel.text];
        }
        
    }
    return [array copy];
}

- (NSArray *)outputsAndInputValues {
    NSMutableArray *array = [[NSMutableArray alloc] init];
    if (!onlyInputs) {
        for (UILabel *outputLabel in self.outputLabels) {
            if (outputLabel.hidden==NO) {
                [array addObject:outputLabel.text];
            }
        }
    }
    for (UILabel *inputLabel in self.inputs) {
        if (inputLabel.hidden==NO) {
            [array addObject:inputLabel.text];
        }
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
    UILabel *outputLabel = nil;
    if (CGRectContainsPoint(self.output1.frame, point)) {
        outputLabel=self.output1;
    } else if (CGRectContainsPoint(self.output2.frame, point)) {
        outputLabel=self.output2;
    } else if (CGRectContainsPoint(self.output3.frame, point)) {
        outputLabel=self.output3;
    } else if (CGRectContainsPoint(self.output4.frame, point)) {
        outputLabel=self.output4;
    } else if (CGRectContainsPoint(self.output5.frame, point)) {
        outputLabel=self.output5;
    } else if (CGRectContainsPoint(self.output6.frame, point)) {
        outputLabel=self.output6;
    } else if (CGRectContainsPoint(self.output7.frame, point)) {
        outputLabel=self.output7;
    } else if (CGRectContainsPoint(self.output8.frame, point)) {
        outputLabel=self.output8;
    } else if (CGRectContainsPoint(self.output9.frame, point)) {
        outputLabel=self.output9;
    } else if (CGRectContainsPoint(self.output10.frame, point)) {
        outputLabel=self.output10;
    } else if (CGRectContainsPoint(self.output11.frame, point)) {
        outputLabel=self.output11;
    } else if (CGRectContainsPoint(self.output12.frame, point)) {
        outputLabel=self.output12;
    } else if (CGRectContainsPoint(self.output13.frame, point)) {
        outputLabel=self.output13;
    } else if (CGRectContainsPoint(self.output14.frame, point)) {
        outputLabel=self.output14;
    } else if (CGRectContainsPoint(self.output15.frame, point)) {
        outputLabel=self.output15;
    } else if (CGRectContainsPoint(self.output16.frame, point)) {
        outputLabel=self.output16;
    } else if (CGRectContainsPoint(self.output17.frame, point)) {
        outputLabel=self.output17;
    } else if (CGRectContainsPoint(self.output18.frame, point)) {
        outputLabel=self.output18;
    } else if (CGRectContainsPoint(self.output19.frame, point)) {
        outputLabel=self.output19;
    } else if (CGRectContainsPoint(self.output20.frame, point)) {
        outputLabel=self.output20;
    } else {
        return;
    }
   
    //double newAns = [outputLabel.text doubleValue];
    NSString *setter = [NSString stringWithFormat:@"%@→Ans?", outputLabel.text];
    UIAlertView *alert = [[UIAlertView alloc] initWithTitle:@"Set Ans" message:setter delegate:self cancelButtonTitle:@"Cancel" otherButtonTitles:@"OK", nil];
    [alert show];
}

- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex {
    if (!buttonIndex==[alertView cancelButtonIndex]) {
        if ([alertView.title isEqualToString:@"Set Ans"]) {
            [ProgramBrain analyzeVariableSetter:[alertView.message stringByReplacingOccurrencesOfString:@"?" withString:@""] delegate:self.programBrain.delegate];
        } else {
            [[NSUserDefaults standardUserDefaults] setBool:YES forKey:FIRST_TIME_KEY];
            [[NSUserDefaults standardUserDefaults] synchronize];
        }
    }
}

- (void)vibrate
{
    AudioServicesPlaySystemSound (kSystemSoundID_Vibrate);
}

- (void)playSound
{
    SystemSoundID alertSound;
    NSString *soundFilePath = [[NSBundle mainBundle] pathForResource:@"Basso" ofType:@"aiff"];
    NSURL *soundFileURL = [NSURL URLWithString:soundFilePath];  
    AudioServicesCreateSystemSoundID ((__bridge CFURLRef)soundFileURL, &alertSound);
    AudioServicesPlayAlertSound(alertSound);
    AudioServicesDisposeSystemSoundID(alertSound);
}

@synthesize storeButton;

@synthesize firstResponding;

@synthesize convert;

- (IBAction)buttonClicked:(UIButton *)sender
{
    [NSObject cancelPreviousPerformRequestsWithTarget:self];
    self.firstResponding.text = [self.firstResponding.text stringByAppendingString:sender.titleLabel.text];
}

@synthesize supportsBlocks;

- (BOOL)landscape
{
    return ([[UIApplication sharedApplication] statusBarOrientation]==UIInterfaceOrientationLandscapeLeft)||([[UIApplication sharedApplication] statusBarOrientation]==UIInterfaceOrientationLandscapeRight);
}

- (BOOL)textFieldShouldBeginEditing:(UITextField *)textField
{
    self.firstResponding=textField;
    
    textField.autocapitalizationType=UITextAutocapitalizationTypeNone;
    textField.autocorrectionType=UITextAutocorrectionTypeNo;
    textField.returnKeyType=UIReturnKeyDone;
    textField.secureTextEntry=NO;
    textField.keyboardType=UIKeyboardTypeNumbersAndPunctuation;
    textField.keyboardAppearance=UIKeyboardAppearanceDefault;
    
    if (!(self.navigationController.navigationBar.barStyle==UIBarStyleDefault)) {
        textField.keyboardAppearance=UIKeyboardAppearanceAlert;
    }
    self.keyboardOnScreen=YES;
    [self resetFrames];
    //[self changeScrollView];
    
    return YES;
}

- (void)resetFrames {
    BOOL iPad = UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad;
    BOOL portrait = self.interfaceOrientation==UIInterfaceOrientationPortrait||self.interfaceOrientation==UIInterfaceOrientationPortraitUpsideDown;
    BOOL white = self.navigationController.navigationBar.barStyle==UIBarStyleDefault;
    for (UILabel *inputTitleLabel in [self inputTitles]) {
        inputTitleLabel.frame=[self.programBrain frameForType:inputTitle index:[[self inputTitles] indexOfObject:inputTitleLabel] iPad:iPad orientationPortrait:portrait convert:onlyInputs];
    }
    for (UITextField *inputTextField in [self inputs]) {
        inputTextField.frame=[self.programBrain frameForType:input index:[[self inputs] indexOfObject:inputTextField] iPad:iPad orientationPortrait:portrait convert:onlyInputs];
    }
    for (UILabel *outputTitleLabel in [self outputTitles]) {
        outputTitleLabel.frame=[self.programBrain frameForType:outputTitle index:[[self outputTitles] indexOfObject:outputTitleLabel] iPad:iPad orientationPortrait:portrait convert:onlyInputs];
    }
    for (UILabel *outputLabel in [self outputLabels]) {
        outputLabel.frame=[self.programBrain frameForType:output index:[[self outputLabels] indexOfObject:outputLabel] iPad:iPad orientationPortrait:portrait convert:onlyInputs];
    }
    self.formulaDisplay.frame=[self formulaFrameIPad:iPad keyboardUp:self.keyboardOnScreen portrait:portrait];
    self.scrollView.frame=[self scrollViewFrameIPad:iPad keyboardUp:self.keyboardOnScreen portrait:portrait navigationBarWhite:white];
    self.storeButton.frame=[self storeButtonFrameIPad:iPad keyboardUp:self.keyboardOnScreen portrait:portrait navigationBarWhite:white];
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

@synthesize spinner;

@synthesize basic;

@synthesize scrollView;
@synthesize viewToScroll;

@synthesize formulaDisplay;

- (void)getRidOfKeyboard
{
    [self.input1 resignFirstResponder];
    [self.input2 resignFirstResponder];
    [self.input3 resignFirstResponder];
    [self.input4 resignFirstResponder];
    [self.input5 resignFirstResponder];
    [self.input6 resignFirstResponder];
    [self.input7 resignFirstResponder];
    [self.input8 resignFirstResponder];
    [self.input9 resignFirstResponder];
    [self.input10 resignFirstResponder];
    [self.input11 resignFirstResponder];
    [self.input12 resignFirstResponder];
    [self.input13 resignFirstResponder];
    [self.input14 resignFirstResponder];
    [self.input15 resignFirstResponder];
    [self.input16 resignFirstResponder];
    [self.input17 resignFirstResponder];
    [self.input18 resignFirstResponder];
    [self.input19 resignFirstResponder];
    [self.input20 resignFirstResponder];
}

- (NSString *)analyzeOutput:(unsigned int)outputNumber
{
    NSString *output = [self.programBrain.outputs objectAtIndex:outputNumber];
    NSString *exactCompare = [NSString stringWithFormat:@"%g", NIL_VALUE];
    NSString *otherCompare = [[self.programBrain.delegate hiddenConstants] objectForKey:@"calculator"];
    if ([output isEqual:exactCompare]||[output isEqual:otherCompare]){
        output = @"Invalid";
        [self vibrate];
        [self playSound];
    }
    
    return output;
}

- (void)computeFromButton
{
    [self getRidOfKeyboard];
    [self compute];
}


- (void)compute
{
    if (!shouldAutoUpdate) [spinner startAnimating];//start spinning
    UITextField *editting = self.firstResponding;
    if ((self.convert)) {
        if ((self.programBrain.onlyOneInput)) {
            
            BOOL same1 = [self.input1.text doubleValue] == [self.output1.text doubleValue];
            BOOL same2 = [self.input2.text doubleValue] == [self.output2.text doubleValue];
            BOOL same3 = [self.input3.text doubleValue] == [self.output3.text doubleValue];
            BOOL same4 = [self.input4.text doubleValue] == [self.output4.text doubleValue];
            BOOL same5 = [self.input5.text doubleValue] == [self.output5.text doubleValue];
            BOOL same6 = [self.input6.text doubleValue] == [self.output6.text doubleValue];
            BOOL same7 = [self.input7.text doubleValue] == [self.output7.text doubleValue];
            BOOL same8 = [self.input8.text doubleValue] == [self.output8.text doubleValue];
            BOOL same9 = [self.input9.text doubleValue] == [self.output9.text doubleValue];
            BOOL same10 = [self.input10.text doubleValue] == [self.output10.text doubleValue];
            BOOL same11 = [self.input11.text doubleValue] == [self.output11.text doubleValue];
            BOOL same12 = [self.input12.text doubleValue] == [self.output12.text doubleValue];
            BOOL same13 = [self.input13.text doubleValue] == [self.output13.text doubleValue];
            BOOL same14 = [self.input14.text doubleValue] == [self.output14.text doubleValue];
            BOOL same15 = [self.input15.text doubleValue] == [self.output15.text doubleValue];
            BOOL same16 = [self.input16.text doubleValue] == [self.output16.text doubleValue];
            BOOL same17 = [self.input17.text doubleValue] == [self.output17.text doubleValue];
            BOOL same18 = [self.input18.text doubleValue] == [self.output18.text doubleValue];
            BOOL same19 = [self.input19.text doubleValue] == [self.output19.text doubleValue];
            BOOL same20 = [self.input20.text doubleValue] == [self.output20.text doubleValue];
            if (same1 && same2 && same3 && same4 && same5 && same6 && same7 && same8 && same9 && same10 && same11 && same12 && same13 && same14 && same15 && same16 && same17 && same18 && same19 && same20) {
                [self.spinner stopAnimating];
                return;
            }
            if (self.firstResponding.text.length) {
                if (![self.firstResponding isEqual:self.input1]) self.input1.text = @"";
                if (![self.firstResponding isEqual:self.input2]) self.input2.text = @"";
                if (![self.firstResponding isEqual:self.input3]) self.input3.text = @"";
                if (![self.firstResponding isEqual:self.input4]) self.input4.text = @"";
                if (![self.firstResponding isEqual:self.input5]) self.input5.text = @"";
                if (![self.firstResponding isEqual:self.input6]) self.input6.text = @"";
                if (![self.firstResponding isEqual:self.input7]) self.input7.text = @"";
                if (![self.firstResponding isEqual:self.input8]) self.input8.text = @"";
                if (![self.firstResponding isEqual:self.input9]) self.input9.text = @"";
                if (![self.firstResponding isEqual:self.input10]) self.input10.text = @"";
                if (![self.firstResponding isEqual:self.input11]) self.input11.text = @"";
                if (![self.firstResponding isEqual:self.input12]) self.input12.text = @"";
                if (![self.firstResponding isEqual:self.input13]) self.input13.text = @"";
                if (![self.firstResponding isEqual:self.input14]) self.input14.text = @"";
                if (![self.firstResponding isEqual:self.input15]) self.input15.text = @"";
                if (![self.firstResponding isEqual:self.input16]) self.input16.text = @"";
                if (![self.firstResponding isEqual:self.input17]) self.input17.text = @"";
                if (![self.firstResponding isEqual:self.input18]) self.input18.text = @"";
                if (![self.firstResponding isEqual:self.input19]) self.input19.text = @"";
                if (![self.firstResponding isEqual:self.input20]) self.input20.text = @"";
            } else {
                return;
            }
        }
    }
    if (!shouldAutoUpdate) [self getRidOfKeyboard];
    BOOL completeOthers = NO;
    if (self.convert) {
        if (self.programBrain.onlyOneInput) {
            completeOthers=YES;
        }
    }
    
    if ([self.input1.text isEqualToString:@"Steve"]||[self.input1.text isEqualToString:@"Jobs"]||[self.input1.text isEqualToString:@"Steve Jobs"]) {
        self.title=@"Steve Jobs";
        [self.programBrain.outputs setArray:[NSArray arrayWithObjects:@"iGenius", @"Apple 1", @"Apple 2", @"Lisa", @"Macintosh", @"iMac", @"Macbook", @"Macbook Pro", @"iPod Classic", @"iPod Mini", @"Macbook Air", @"iPod Nano", @"iPod Shuffle", @"iPhone", @"iPod Touch", @"iPad", nil]];
        self.formulaDisplay.text=@"Original:\n Here’s to the crazy ones. The misfits. The rebels. The troublemakers. The round pegs in the square holes. The ones who see things differently. They’re not fond of rules. And they have no respect for the status quo. You can quote them, disagree with them, glorify or vilify them. About the only thing you can’t do is ignore them. Because they change things. They invent. They imagine. They heal. They explore. They create. They inspire. They push the human race forward. Maybe they have to be crazy. How else can you stare at an empty canvas and see a work of art? Or sit in silence and hear a song that’s never been written? Or gaze at a red planet and see a laboratory on wheels? We make tools for these kinds of people. While some see them as the crazy ones, we see genius. Because the people who are crazy enough to think they can change the world, are the ones who do.\n Full version: Here’s to the crazy ones. The misfits. The rebels. The troublemakers. The round pegs in the square holes. The ones who see things differently. They’re not fond of rules. And they have no respect for the status quo. You can quote them, disagree with them, glorify or vilify them. About the only thing you can’t do is ignore them. Because they change things. They push the human race forward. While some may see them as the crazy ones, we see genius. Because the people who are crazy enough to think they can change the world, are the ones who do. - Apple Inc.\n Short version: Here’s to the crazy ones. The rebels. The troublemakers. The ones who see things differently. While some may see them as the crazy ones, we see genius. Because the people who are crazy enough to think they can change the world, are the ones who do.";

        [self setUpInputsAndOutputs];
        [self setScrollViewSize];
        [self getRidOfKeyboard];
        shouldCalculate=NO;
    } else {
    
    if (self.input1.hidden == NO){
        [self.programBrain.inputs replaceObjectAtIndex:0 withObject:self.input1.text];
    }
    if (self.input2.hidden == NO){
        [self.programBrain.inputs replaceObjectAtIndex:1 withObject:self.input2.text];
    }
    if (self.input3.hidden == NO){
        [self.programBrain.inputs replaceObjectAtIndex:2 withObject:self.input3.text];
    }
    if (self.input4.hidden == NO){
        [self.programBrain.inputs replaceObjectAtIndex:3 withObject:self.input4.text];
    }
    if (self.input5.hidden == NO){
        [self.programBrain.inputs replaceObjectAtIndex:4 withObject:self.input5.text];
    }
    if (self.input6.hidden == NO){
        [self.programBrain.inputs replaceObjectAtIndex:5 withObject:self.input6.text];
    }
    if (self.input7.hidden == NO){
        [self.programBrain.inputs replaceObjectAtIndex:6 withObject:self.input7.text];
    }
    if (self.input8.hidden == NO){
        [self.programBrain.inputs replaceObjectAtIndex:7 withObject:self.input8.text];
    }
    if (self.input9.hidden == NO){
        [self.programBrain.inputs replaceObjectAtIndex:8 withObject:self.input9.text];
    }
    if (self.input10.hidden == NO){
        [self.programBrain.inputs replaceObjectAtIndex:9 withObject:self.input10.text];
    }
    if (self.input11.hidden == NO){
        [self.programBrain.inputs replaceObjectAtIndex:10 withObject:self.input11.text];
    }
    if (self.input12.hidden == NO){
        [self.programBrain.inputs replaceObjectAtIndex:11 withObject:self.input12.text];
    }
    if (self.input13.hidden == NO){
        [self.programBrain.inputs replaceObjectAtIndex:12 withObject:self.input13.text];
    }
    if (self.input14.hidden == NO){
        [self.programBrain.inputs replaceObjectAtIndex:13 withObject:self.input14.text];
    }
    if (self.input15.hidden == NO){
        [self.programBrain.inputs replaceObjectAtIndex:14 withObject:self.input15.text];
    }
    if (self.input16.hidden == NO){
        [self.programBrain.inputs replaceObjectAtIndex:15 withObject:self.input16.text];
    }
    if (self.input17.hidden == NO){
        [self.programBrain.inputs replaceObjectAtIndex:16 withObject:self.input17.text];
    }
    if (self.input18.hidden == NO){
        [self.programBrain.inputs replaceObjectAtIndex:17 withObject:self.input18.text];
    }
    if (self.input19.hidden == NO){
        [self.programBrain.inputs replaceObjectAtIndex:18 withObject:self.input19.text];
    }
    if (self.input20.hidden == NO){
        [self.programBrain.inputs replaceObjectAtIndex:19 withObject:self.input20.text];
    }
        self.formulaDisplay.text = self.programBrain.formula;
        self.title = self.programBrain.name;
    }
    
    
    if (self.supportsBlocks) {
        dispatch_queue_t computeQueue = dispatch_queue_create("Compute Queue", NULL);//my first queue
        
        dispatch_async(computeQueue, ^{//frees up main queue for interaction while processing
            
            if (shouldCalculate) [self.programBrain compute];
            
            dispatch_async(dispatch_get_main_queue(), ^{//UI in main thread
                if (self.output1.hidden == NO){
                    self.output1.text = [self analyzeOutput:0];
                    if (completeOthers&&![editting isEqual:self.input1]) self.input1.text = [self analyzeOutput:0];
                }
                if (self.output2.hidden == NO){
                    self.output2.text = [self analyzeOutput:1];
                    if (completeOthers&&![editting isEqual:self.input2]) self.input2.text = [self analyzeOutput:1];
                }
                if (self.output3.hidden == NO){
                    self.output3.text = [self analyzeOutput:2];
                    if (completeOthers&&![editting isEqual:self.input3]) self.input3.text = [self analyzeOutput:2];
                }
                if (self.output4.hidden == NO){
                    self.output4.text = [self analyzeOutput:3];
                    if (completeOthers&&![editting isEqual:self.input4]) self.input4.text = [self analyzeOutput:3];
                }
                if (self.output5.hidden == NO){
                    self.output5.text = [self analyzeOutput:4];
                    if (completeOthers&&![editting isEqual:self.input5]) self.input5.text = [self analyzeOutput:4];
                }
                if (self.output6.hidden == NO){
                    self.output6.text = [self analyzeOutput:5];
                    if (completeOthers&&![editting isEqual:self.input6]) self.input6.text = [self analyzeOutput:5];
                }
                if (self.output7.hidden == NO){
                    self.output7.text = [self analyzeOutput:6];
                    if (completeOthers&&![editting isEqual:self.input7]) self.input7.text = [self analyzeOutput:6];
                }
                if (self.output8.hidden == NO){
                    self.output8.text = [self analyzeOutput:7];
                    if (completeOthers&&![editting isEqual:self.input8]) self.input8.text = [self analyzeOutput:7];
                }
                if (self.output9.hidden == NO){
                    self.output9.text = [self analyzeOutput:8];
                    if (completeOthers&&![editting isEqual:self.input9]) self.input9.text = [self analyzeOutput:8];
                }
                if (self.output10.hidden == NO){
                    self.output10.text = [self analyzeOutput:9];
                    if (completeOthers&&![editting isEqual:self.input10]) self.input10.text = [self analyzeOutput:9];
                }
                if (self.output11.hidden == NO){
                    self.output11.text = [self analyzeOutput:10];
                    if (completeOthers&&![editting isEqual:self.input11]) self.input11.text = [self analyzeOutput:10];
                }
                if (self.output12.hidden == NO){
                    self.output12.text = [self analyzeOutput:11];
                    if (completeOthers&&![editting isEqual:self.input12]) self.input12.text = [self analyzeOutput:11];
                }
                if (self.output13.hidden == NO){
                    self.output13.text = [self analyzeOutput:12];
                    if (completeOthers&&![editting isEqual:self.input13]) self.input13.text = [self analyzeOutput:12];
                }
                if (self.output14.hidden == NO){
                    self.output14.text = [self analyzeOutput:13];
                    if (completeOthers&&![editting isEqual:self.input14]) self.input14.text = [self analyzeOutput:13];
                }
                if (self.output15.hidden == NO){
                    self.output15.text = [self analyzeOutput:14];
                    if (completeOthers&&![editting isEqual:self.input15]) self.input15.text = [self analyzeOutput:14];
                }
                if (self.output16.hidden == NO){
                    self.output16.text = [self analyzeOutput:15];
                    if (completeOthers&&![editting isEqual:self.input16]) self.input16.text = [self analyzeOutput:15];
                }
                if (self.output17.hidden == NO){
                    self.output17.text = [self analyzeOutput:16];
                    if (completeOthers&&![editting isEqual:self.input17]) self.input17.text = [self analyzeOutput:16];
                }
                if (self.output18.hidden == NO){
                    self.output18.text = [self analyzeOutput:17];
                    if (completeOthers&&![editting isEqual:self.input18]) self.input18.text = [self analyzeOutput:17];
                }
                if (self.output19.hidden == NO){
                    self.output19.text = [self analyzeOutput:18];
                    if (completeOthers&&![editting isEqual:self.input19]) self.input19.text = [self analyzeOutput:18];
                }
                if (self.output20.hidden == NO){
                    self.output20.text = [self analyzeOutput:19];
                    if (completeOthers&&![editting isEqual:self.input20]) self.input20.text = [self analyzeOutput:19];
                }
                if (shouldCalculate) self.formulaDisplay.text = self.programBrain.formula;
                if (shouldCalculate) self.title = self.programBrain.name;
                [self.spinner stopAnimating];
            });
        });
        dispatch_release(computeQueue);//won't go away until queue empty
    } else {
        [self.programBrain compute];
        if (self.output1.hidden == NO){
            self.output1.text = [self analyzeOutput:0];
            if (completeOthers&&![editting isEqual:self.input1]) self.input1.text = [self analyzeOutput:0];
        }
        if (self.output2.hidden == NO){
            self.output2.text = [self analyzeOutput:1];
            if (completeOthers&&![editting isEqual:self.input2]) self.input2.text = [self analyzeOutput:1];
        }
        if (self.output3.hidden == NO){
            self.output3.text = [self analyzeOutput:2];
            if (completeOthers&&![editting isEqual:self.input3]) self.input3.text = [self analyzeOutput:2];
        }
        if (self.output4.hidden == NO){
            self.output4.text = [self analyzeOutput:3];
            if (completeOthers&&![editting isEqual:self.input4]) self.input4.text = [self analyzeOutput:3];
        }
        if (self.output5.hidden == NO){
            self.output5.text = [self analyzeOutput:4];
            if (completeOthers&&![editting isEqual:self.input5]) self.input5.text = [self analyzeOutput:4];
        }
        if (self.output6.hidden == NO){
            self.output6.text = [self analyzeOutput:5];
            if (completeOthers&&![editting isEqual:self.input6]) self.input6.text = [self analyzeOutput:5];
        }
        if (self.output7.hidden == NO){
            self.output7.text = [self analyzeOutput:6];
            if (completeOthers&&![editting isEqual:self.input7]) self.input7.text = [self analyzeOutput:6];
        }
        if (self.output8.hidden == NO){
            self.output8.text = [self analyzeOutput:7];
            if (completeOthers&&![editting isEqual:self.input8]) self.input8.text = [self analyzeOutput:7];
        }
        if (self.output9.hidden == NO){
            self.output9.text = [self analyzeOutput:8];
            if (completeOthers&&![editting isEqual:self.input9]) self.input9.text = [self analyzeOutput:8];
        }
        if (self.output10.hidden == NO){
            self.output10.text = [self analyzeOutput:9];
            if (completeOthers&&![editting isEqual:self.input10]) self.input10.text = [self analyzeOutput:9];
        }
        if (self.output11.hidden == NO){
            self.output11.text = [self analyzeOutput:10];
            if (completeOthers&&![editting isEqual:self.input11]) self.input11.text = [self analyzeOutput:10];
        }
        if (self.output12.hidden == NO){
            self.output12.text = [self analyzeOutput:11];
            if (completeOthers&&![editting isEqual:self.input12]) self.input12.text = [self analyzeOutput:11];
        }
        if (self.output13.hidden == NO){
            self.output13.text = [self analyzeOutput:12];
            if (completeOthers&&![editting isEqual:self.input13]) self.input13.text = [self analyzeOutput:12];
        }
        if (self.output14.hidden == NO){
            self.output14.text = [self analyzeOutput:13];
            if (completeOthers&&![editting isEqual:self.input14]) self.input14.text = [self analyzeOutput:13];
        }
        if (self.output15.hidden == NO){
            self.output15.text = [self analyzeOutput:14];
            if (completeOthers&&![editting isEqual:self.input15]) self.input15.text = [self analyzeOutput:14];
        }
        if (self.output16.hidden == NO){
            self.output16.text = [self analyzeOutput:15];
            if (completeOthers&&![editting isEqual:self.input16]) self.input16.text = [self analyzeOutput:15];
        }
        if (self.output17.hidden == NO){
            self.output17.text = [self analyzeOutput:16];
            if (completeOthers&&![editting isEqual:self.input17]) self.input17.text = [self analyzeOutput:16];
        }
        if (self.output18.hidden == NO){
            self.output18.text = [self analyzeOutput:17];
            if (completeOthers&&![editting isEqual:self.input18]) self.input18.text = [self analyzeOutput:17];
        }
        if (self.output19.hidden == NO){
            self.output19.text = [self analyzeOutput:18];
            if (completeOthers&&![editting isEqual:self.input19]) self.input19.text = [self analyzeOutput:18];
        }
        if (self.output20.hidden == NO){
            self.output20.text = [self analyzeOutput:19];
            if (completeOthers&&![editting isEqual:self.input20]) self.input20.text = [self analyzeOutput:19];
        }
        if (shouldCalculate)self.formulaDisplay.text = self.programBrain.formula;
        if (shouldCalculate)self.title = self.programBrain.name;
    }
    //[spinner stopAnimating];//Will spin until complete (not noticeable usually)
    
}


@synthesize input1, input2, input3, input4, input5, input6, input7, input8, input9, input10, input11, input12, input13, input14, input15, input16, input17, input18, input19, input20;
@synthesize inputTitle1, inputTitle2, inputTitle3, inputTitle4, inputTitle5, inputTitle6, inputTitle7, inputTitle8, inputTitle9, inputTitle10, inputTitle11, inputTitle12, inputTitle13, inputTitle14, inputTitle15, inputTitle16, inputTitle17, inputTitle18, inputTitle19, inputTitle20;

@synthesize output1, output2, output3, output4, output5, output6, output7, output8, output9, output10, output11, output12, output13, output14, output15, output16, output17, output18, output19, output20;
@synthesize outputTitle1, outputTitle2, outputTitle3, outputTitle4, outputTitle5, outputTitle6, outputTitle7, outputTitle8, outputTitle9, outputTitle10, outputTitle11, outputTitle12, outputTitle13, outputTitle14, outputTitle15, outputTitle16, outputTitle17, outputTitle18, outputTitle19, outputTitle20;

@synthesize programBrain;

- (void)theKeyboardAppeared:(NSNotification *)notification
{
    self.keyboardOnScreen=YES;
    [self resetFrames];
    
    //[self changeScrollView];
    //[self performSelector:@selector(changeScrollView) withObject:nil afterDelay:.2];
    if (input1.isFirstResponder) {
        [scrollView scrollRectToVisible:input1.frame animated:YES];
    } else if (input2.isFirstResponder) {
        [scrollView scrollRectToVisible:input2.frame animated:YES];
    } else if (input3.isFirstResponder) {
        [scrollView scrollRectToVisible:input3.frame animated:YES];
    } else if (input4.isFirstResponder) {
        [scrollView scrollRectToVisible:input4.frame animated:YES];
    } else if (input5.isFirstResponder) {
        [scrollView scrollRectToVisible:input5.frame animated:YES];
    } else if (input6.isFirstResponder) {
        [scrollView scrollRectToVisible:input6.frame animated:YES];
    } else if (input7.isFirstResponder) {
        [scrollView scrollRectToVisible:input7.frame animated:YES];
    }
    //NSLog(@"%@", notification.name);
}



- (void)theKeyboardDisappeared:(NSNotification *)notification
{
    self.keyboardOnScreen=NO;
    [self resetFrames];
    
    //[self changeScrollView];
    [scrollView scrollRectToVisible:self.output1.frame animated:YES];
    //NSLog(@"%@", notification.name);
}

//@synthesize calculateDelegate;

- (id)initWithProgramName:(NSString *)programName delegate:(id <DurationConvertDelegateProtocol, ProgramBrainDelegateProtocol>)delegate
{
    self = [super init];
    if (self){
        
        if ([programName isEqualToString:@"Pythagorean Theorem"]){
            self.programBrain = (id <ProgramBrainProtocol>)[[PythagoreanBrain alloc] init];
        } else if ([programName isEqualToString:@"Quadratic Formula"]){
            self.programBrain = (id <ProgramBrainProtocol>)[[QuadraticFormulaBrain alloc] init];
        } else if ([programName isEqualToString:@"Solve Triangle"]){
            self.programBrain = (id <ProgramBrainProtocol>)[[CosinesBrain alloc] init];
        } else if ([programName isEqualToString:@"Logarithmic Base Change"]){
            self.programBrain = (id <ProgramBrainProtocol>)[[LogBaseChangeBrain alloc] init];
        } else if ([programName isEqualToString:@"Function Roots"]){
            self.programBrain = (id <ProgramBrainProtocol>)[[RootsBrain alloc] init];
        } else if ([programName isEqualToString:@"Distance Formula"]){
            self.programBrain = (id <ProgramBrainProtocol>)[[DistanceBrain alloc] init];
        } else if ([programName isEqualToString:@"Common Factors"]) {
            self.programBrain = (id <ProgramBrainProtocol>)[[FactorBrain alloc] init];
        } else if ([programName isEqualToString:@"Random Number"]) {
            self.programBrain = (id <ProgramBrainProtocol>)[[RandomBrain alloc] init];
        } else if ([programName isEqualToString:@"System of Three Equations"]) {
            self.programBrain = (id <ProgramBrainProtocol>)[[System3EquationsBrain alloc] init];
        } else if ([programName isEqualToString:@"System of Two Equations"]) {
            self.programBrain = (id <ProgramBrainProtocol>)[[System2EquationsBrain alloc] init];
        } else if ([programName isEqualToString:@"Function from Roots"]) {
            self.programBrain = (id <ProgramBrainProtocol>)[[RootsToFunctionBrain alloc] init];
        } else if ([programName isEqualToString:@"Temperature"]) {
            self.programBrain = (id <ProgramBrainProtocol>)[[TemperatureConvert alloc] init];
        } else if ([programName isEqualToString:@"Speed"]) {
            self.programBrain = (id <ProgramBrainProtocol>)[[SpeedConvert alloc] init];
        } else if ([programName isEqualToString:@"Length"]) {
            self.programBrain = (id <ProgramBrainProtocol>)[[LengthConvert alloc] init];
        } else if ([programName isEqualToString:@"Duration"]) {
            self.programBrain = (id <ProgramBrainProtocol>)[[TimeConvert alloc] init];
        } else if ([programName isEqualToString:@"Gravity"]) {
            self.programBrain = (id <ProgramBrainProtocol>)[[GravityBrain alloc] init];
        } else if ([programName isEqualToString:@"Work / Rate"]) {
            self.programBrain = (id <ProgramBrainProtocol>)[[RateBrain alloc] init];
        } else if ([programName isEqualToString:@"Base"]) {
            self.programBrain = (id <ProgramBrainProtocol>)[[BaseConvert alloc] init];
        } else if ([programName isEqualToString:@"Permutation/Combination"]) {
            self.programBrain = (id <ProgramBrainProtocol>)[[PermutComboBrain alloc] init];
        } else if ([programName isEqualToString:@"Set Analyze"]) {
            self.programBrain = (id <ProgramBrainProtocol>)[[SetBrain alloc] init];
        } else if ([programName isEqualToString:@"Code"]) {
            self.programBrain = (id <ProgramBrainProtocol>)[[CodeBrain alloc] init];
        } else if ([programName isEqualToString:@"Weight"]) {
            self.programBrain = (id <ProgramBrainProtocol>)[[WeightConvert alloc] init];
        } else if ([programName isEqualToString:@"Pressure"]) {
            self.programBrain = (id <ProgramBrainProtocol>)[[PressureConvert alloc] init];
        } else if ([programName isEqualToString:@"Vectors"]) {
            self.programBrain = (id <ProgramBrainProtocol>)[[VectorBrain alloc] init];
        } else if ([programName isEqualToString:@"Polygon Area"]) {
            self.programBrain = (id <ProgramBrainProtocol>)[[PolygonAreaBrain alloc] init];
        } else if ([programName isEqualToString:@"Plane"]) {
            self.programBrain = (id <ProgramBrainProtocol>)[[PlaneBrain alloc] init];
        }//!brains are released when dealloc
        self.calculationDelegate=delegate;
        self.programBrain.delegate = self.calculationDelegate;
        
        //notifications
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(theKeyboardAppeared:) name:UIKeyboardDidShowNotification object:self.view.window];//run theKeyboardAppeared: when self.view.window sends out UIKeyboardDidShowNotification (not needed)
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(theKeyboardDisappeared:) name:UIKeyboardDidHideNotification object:self.view.window];
    }
    return self;
}

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (void)didReceiveMemoryWarning
{
    // Releases the view if it doesn't have a superview.
    [super didReceiveMemoryWarning];
    
    // Release any cached data, images, etc that aren't in use.
}

- (void)checkForCustomView {
    if ([self.programBrain respondsToSelector:@selector(customView)]) {
        [self.scrollView addSubview:[self.programBrain customView]];
        self.scrollView.contentSize=[self.programBrain customView].bounds.size;
#warning CUSTOMVIEWS
    }
}

#pragma mark - View lifecycle

- (void)viewDidLayoutSubviews {
    [self resetFrames];
}

- (void)setUpInputsAndOutputs
{
    shouldCalculate= YES;
    [self checkForCustomView];
    
    BOOL iPad = UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad;
    BOOL portrait = self.interfaceOrientation==UIInterfaceOrientationPortrait||self.interfaceOrientation==UIInterfaceOrientationPortraitUpsideDown;
    onlyInputs=[self.programBrain.inputs isEqual:self.programBrain.outputs]&&[programBrain onlyOneInput];
    //inputs
    UIFont *font = self.inputTitle1.font;
    if (iPad) {
        font = [UIFont fontWithName:@"Name?" size:36];
    }
    for (UILabel *inputTitleLabel in [self inputTitles]) {
        int index = [[self inputTitles] indexOfObject:inputTitleLabel];
        if (self.programBrain.inputs.count>index) {
            inputTitleLabel.text = [[self.programBrain.inputs objectAtIndex:index] stringByAppendingString:@" ="];
        } else {
            inputTitleLabel.text=@"";
        }
        inputTitleLabel.frame = [self.programBrain frameForType:inputTitle index:index iPad:iPad orientationPortrait:portrait convert:onlyInputs];
        inputTitleLabel.font=font;
    }
    
    for (UITextField *inputTextField in [self inputs]) {
        int index = [[self inputs] indexOfObject:inputTextField];
        inputTextField.hidden=!(self.programBrain.inputs.count>index);
        inputTextField.frame = [self.programBrain frameForType:input index:index iPad:iPad orientationPortrait:portrait convert:onlyInputs];
        if (!inputTextField.hidden) {
            NSLog(@"Showing Text Field %d in frame %@", index, NSStringFromCGRect(inputTextField.frame));
        }
        inputTextField.clearButtonMode=UITextFieldViewModeWhileEditing;
        inputTextField.clearsOnBeginEditing = NO;
        inputTextField.font=font;
    }
    
    for (UILabel *outputTitleLabel in [self outputTitles]) {
        int index = [[self outputTitles] indexOfObject:outputTitleLabel];
        if (self.programBrain.outputs.count>index) {
            outputTitleLabel.text = [[self.programBrain.outputs objectAtIndex:index] stringByAppendingString:@" ="];
        } else {
            outputTitleLabel.text = @"";
        }
        outputTitleLabel.frame = [self.programBrain frameForType:outputTitle index:index iPad:iPad orientationPortrait:portrait convert:onlyInputs];
        outputTitleLabel.font=font;
    }
    
    for (UILabel *outputLabel in [self outputLabels]) {
        int index = [[self outputLabels] indexOfObject:outputLabel];
        outputLabel.hidden = !(self.programBrain.outputs.count>index);
        outputLabel.frame = [self.programBrain frameForType:output index:index iPad:iPad orientationPortrait:portrait convert:onlyInputs];
        outputLabel.font=font;
    }
}

- (void)setScrollViewSize
{
    UITextField *lastOutput = input20;
    if (self.input20.hidden && self.output20.hidden) {
        lastOutput=input19;
        if (self.input19.hidden && self.output19.hidden) {
            lastOutput=input18;
            if (self.input18.hidden && self.output18.hidden) {
                lastOutput=input17;
                if (self.input17.hidden && self.output17.hidden) {
                    lastOutput=input16;
                    if (self.input16.hidden && self.output16.hidden) {
                        lastOutput=input15;
                        if (self.input15.hidden && self.output15.hidden) {
                            lastOutput=input14;
                            if (self.input14.hidden && self.output14.hidden) {
                                lastOutput=input13;
                                if (self.input13.hidden && self.output13.hidden) {
                                    lastOutput=input12;
                                    if (self.input12.hidden && self.output12.hidden) {
                                        lastOutput=input11;
                                        if (self.input11.hidden && self.output11.hidden) {
                                            lastOutput=input10;
                                            if (self.input10.hidden && self.output10.hidden) {
                                                lastOutput=input9;
                                                if (self.input9.hidden && self.output9.hidden) {
                                                    lastOutput=input8;
                                                    if (self.input8.hidden && self.output8.hidden) {
                                                        lastOutput=input7;
                                                        if (self.input7.hidden && self.output7.hidden) {
                                                            lastOutput=input6;
                                                            if (self.input6.hidden && self.output6.hidden) {
                                                                lastOutput=input5;
                                                                if (self.input5.hidden && self.output5.hidden) {
                                                                    lastOutput=input4;
                                                                    if (self.input4.hidden && self.output4.hidden) {
                                                                        lastOutput=input3;
                                                                        if (self.input3.hidden && self.output3.hidden) {
                                                                            lastOutput=input2;
                                                                            if (self.input2.hidden && self.output2.hidden) {
                                                                                lastOutput=input1;
                                                                            }
                                                                        }
                                                                    }
                                                                }
                                                            }
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    CGRect frameOfLastOutput = lastOutput.frame;
    int bottomOfLastOutput = frameOfLastOutput.size.height+frameOfLastOutput.origin.y;
    self.scrollView.contentSize = CGSizeMake(self.viewToScroll.bounds.size.width, bottomOfLastOutput);
}

- (NSArray *)inputTitles {
    return [NSArray arrayWithObjects:self.inputTitle1, self.inputTitle2, self.inputTitle3, self.inputTitle4, self.inputTitle5, self.inputTitle6, self.inputTitle7, self.inputTitle8, self.inputTitle9, self.inputTitle10, self.inputTitle11, self.inputTitle12, self.inputTitle13, self.inputTitle14, self.inputTitle15, self.inputTitle16, self.inputTitle17, self.inputTitle18, self.inputTitle19, self.inputTitle20, nil];
}

- (NSArray *)outputTitles {
    return [NSArray arrayWithObjects:self.outputTitle1, self.outputTitle2, self.outputTitle3, self.outputTitle4, self.outputTitle5, self.outputTitle6, self.outputTitle7, self.outputTitle8, self.outputTitle9, self.outputTitle10, self.outputTitle11, self.outputTitle12, self.outputTitle13, self.outputTitle14, self.outputTitle15, self.outputTitle16, self.outputTitle17, self.outputTitle18, self.outputTitle19, self.outputTitle20, nil];
}

- (NSArray *)inputs {
    return [NSArray arrayWithObjects:self.input1, self.input2, self.input3, self.input4, self.input5, self.input6, self.input7, self.input8, self.input9, self.input10, self.input11, self.input12, self.input13, self.input14, self.input15, self.input16, self.input17, self.input18, self.input19, self.input20, nil];
}

- (NSArray *)outputLabels {
    return [NSArray arrayWithObjects:self.output1, self.output2, self.output3, self.output4, self.output5, self.output6, self.output7, self.output8, self.output9, self.output10, self.output11, self.output12, self.output13, self.output14, self.output15, self.output16, self.output17, self.output18, self.output19, self.output20, nil];
}
- (void)move:(UIView *)view down:(double)distance
{
    view.frame = CGRectMake(view.frame.origin.x, view.frame.origin.y+distance, view.frame.size.width, view.frame.size.height);
}

- (void)viewDidLoad
{
    [self setUpInputsAndOutputs];
    [self setScrollViewSize];
    //id list = [[self.navigationController viewControllers] objectAtIndex:0];
    self.programBrain.delegate =self.calculationDelegate;
    self.formulaDisplay.text = self.programBrain.formula;
    self.formulaDisplay.editable=NO;
    self.title = self.programBrain.name;
    //self.scrollView.contentSize = self.viewToScroll.bounds.size;//It took me more than a month to think of this!
    UIBarButtonItem *calculateButton = [[UIBarButtonItem alloc] initWithTitle:@"Compute" style:UIBarButtonItemStyleDone target:self action:@selector(computeFromButton)];
    self.navigationItem.rightBarButtonItem = calculateButton;
    //[calculateButton release];
    
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
}

@synthesize keyboardOnScreen;

- (void)viewWillAppear:(BOOL)animated
{
    id list = [[self.navigationController viewControllers] objectAtIndex:0];
    self.programBrain.delegate=(id <ProgramBrainDelegateProtocol>)[list delegate];
    //self.programBrain.delegate=(id <ProgramBrainDelegateProtocol>)[list delegate];
    self.keyboardOnScreen=NO;
    [self resetFrames];
    if (self.navigationController.navigationBar.barStyle==UIBarStyleDefault) {
        self.view.backgroundColor=[UIColor colorWithRed:0 green:0 blue:.9 alpha:1];
        [UIApplication sharedApplication].statusBarStyle=UIStatusBarStyleDefault;
        [self move:self.storeButton down:-45];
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
    
    [super viewWillAppear:animated];
}



- (void)releaseStuff
{
    self.input1 = nil;
    self.input2 = nil;
    self.input3 = nil;
    self.input4 = nil;
    self.input5 = nil;
    self.input6 = nil;
    self.input7 = nil;
    self.input8 = nil;
    self.input9 = nil;
    self.input10 = nil;
    self.input11 = nil;
    self.input12 = nil;
    self.input13 = nil;
    self.input14 = nil;
    self.input15 = nil;
    self.input16 = nil;
    self.input17 = nil;
    self.input18 = nil;
    self.input19 = nil;
    self.input20 = nil;
    self.inputTitle20 = nil;
    self.inputTitle19 = nil;
    self.inputTitle18 = nil;
    self.inputTitle17 = nil;
    self.inputTitle16 = nil;
    self.inputTitle15 = nil;
    self.inputTitle14 = nil;
    self.inputTitle13 = nil;
    self.inputTitle12 = nil;
    self.inputTitle11 = nil;
    self.inputTitle10 = nil;
    self.inputTitle9 = nil;
    self.inputTitle8 = nil;
    self.inputTitle7 = nil;
    self.inputTitle6 = nil;
    self.inputTitle5 = nil;
    self.inputTitle4 = nil;
    self.inputTitle3 = nil;
    self.inputTitle2 = nil;
    self.inputTitle1 = nil;
    self.output1 = nil;
    self.output2 = nil;
    self.output3 = nil;
    self.output4 = nil;
    self.output5 = nil;
    self.output6 = nil;
    self.output7 = nil;
    self.output8 = nil;
    self.output9 = nil;
    self.output10 = nil;
    self.output11 = nil;
    self.output12 = nil;
    self.output13 = nil;
    self.output14 = nil;
    self.output15 = nil;
    self.output16 = nil;
    self.output17 = nil;
    self.output18 = nil;
    self.output19 = nil;
    self.output20 = nil;
    self.outputTitle1 = nil;
    self.outputTitle2 = nil;
    self.outputTitle3 = nil;
    self.outputTitle4 = nil;
    self.outputTitle5 = nil;
    self.outputTitle6 = nil;
    self.outputTitle7 = nil;
    self.outputTitle8 = nil;
    self.outputTitle9 = nil;
    self.outputTitle10 = nil;
    self.outputTitle11 = nil;
    self.outputTitle12 = nil;
    self.outputTitle13 = nil;
    self.outputTitle14 = nil;
    self.outputTitle15 = nil;
    self.outputTitle16 = nil;
    self.outputTitle17 = nil;
    self.outputTitle18 = nil;
    self.outputTitle19 = nil;
    self.outputTitle20 = nil;
    self.formulaDisplay = nil;
    //[firstResponding release];
    
    //[programBrain release];
}

- (void)viewDidUnload
{
    [self releaseStuff];
    [super viewDidUnload];
    // Release any retained subviews of the main view.
    // e.g. self.myOutlet = nil;
}

- (void)dealloc
{
    [self releaseStuff];
    //[super dealloc];
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    // Return YES for supported orientations
    //[self changeScrollView];
    //[self performSelector:@selector(changeScrollView) withObject:nil afterDelay:.2];
    return YES;//(interfaceOrientation == UIInterfaceOrientationPortrait);
}

@end

/*//from when I was stupid
 self.input1.hidden = YES;
 self.input2.hidden = YES;
 self.input3.hidden = YES;
 self.input4.hidden = YES;
 self.input5.hidden = YES;
 self.input6.hidden = YES;
 self.input7.hidden = YES;
 self.input8.hidden = YES;
 self.input9.hidden = YES;
 self.input10.hidden = YES;
 self.input11.hidden = YES;
 self.input12.hidden = YES;
 self.input13.hidden = YES;
 self.input14.hidden = YES;
 self.input15.hidden = YES;
 self.input16.hidden = YES;
 self.input17.hidden = YES;
 self.input18.hidden = YES;
 self.input19.hidden = YES;
 self.input20.hidden = YES;
 
 self.inputTitle1.text = @"";
 self.inputTitle2.text = @"";
 self.inputTitle3.text = @"";
 self.inputTitle4.text = @"";
 self.inputTitle5.text = @"";
 self.inputTitle6.text = @"";
 self.inputTitle7.text = @"";
 self.inputTitle8.text = @"";
 self.inputTitle9.text = @"";
 self.inputTitle10.text = @"";
 self.inputTitle11.text = @"";
 self.inputTitle12.text = @"";
 self.inputTitle13.text = @"";
 self.inputTitle14.text = @"";
 self.inputTitle15.text = @"";
 self.inputTitle16.text = @"";
 self.inputTitle17.text = @"";
 self.inputTitle18.text = @"";
 self.inputTitle19.text = @"";
 self.inputTitle20.text = @"";
 
 if (self.programBrain.inputs.count >= 1){
 self.input1.hidden = NO;        
 self.inputTitle1.text = [[self.programBrain.inputs objectAtIndex:0] stringByAppendingString:@" ="];
 }
 if (self.programBrain.inputs.count >= 2){
 self.input2.hidden = NO;
 self.inputTitle2.text = [[self.programBrain.inputs objectAtIndex:1] stringByAppendingString:@" ="];
 }
 if (self.programBrain.inputs.count >= 3){
 self.input3.hidden = NO;
 self.inputTitle3.text = [[self.programBrain.inputs objectAtIndex:2] stringByAppendingString:@" ="];
 }
 if (self.programBrain.inputs.count >= 4){
 self.input4.hidden = NO;
 self.inputTitle4.text = [[self.programBrain.inputs objectAtIndex:3] stringByAppendingString:@" ="];
 }
 if (self.programBrain.inputs.count >= 5){
 self.input5.hidden = NO;
 self.inputTitle5.text = [[self.programBrain.inputs objectAtIndex:4] stringByAppendingString:@" ="];
 }
 if (self.programBrain.inputs.count >= 6){
 self.input6.hidden = NO;
 self.inputTitle6.text = [[self.programBrain.inputs objectAtIndex:5] stringByAppendingString:@" ="];
 }
 if (self.programBrain.inputs.count >= 7){
 self.input7.hidden = NO;
 self.inputTitle7.text = [[self.programBrain.inputs objectAtIndex:6] stringByAppendingString:@" ="];
 }
 if (self.programBrain.inputs.count >= 8){
 self.input8.hidden = NO;
 self.inputTitle8.text = [[self.programBrain.inputs objectAtIndex:7] stringByAppendingString:@" ="];
 }
 if (self.programBrain.inputs.count >= 9){
 self.input9.hidden = NO;
 self.inputTitle9.text = [[self.programBrain.inputs objectAtIndex:8] stringByAppendingString:@" ="];
 }
 if (self.programBrain.inputs.count >= 10){
 self.input10.hidden = NO;
 self.inputTitle10.text = [[self.programBrain.inputs objectAtIndex:9] stringByAppendingString:@" ="];
 }
 if (self.programBrain.inputs.count >= 11){
 self.input11.hidden = NO;
 self.inputTitle11.text = [[self.programBrain.inputs objectAtIndex:10] stringByAppendingString:@" ="];
 }
 if (self.programBrain.inputs.count >= 12){
 self.input12.hidden = NO;
 self.inputTitle12.text = [[self.programBrain.inputs objectAtIndex:11] stringByAppendingString:@" ="];
 }
 if (self.programBrain.inputs.count >= 13){
 self.input13.hidden = NO;
 self.inputTitle13.text = [[self.programBrain.inputs objectAtIndex:12] stringByAppendingString:@" ="];
 }
 if (self.programBrain.inputs.count >= 14){
 self.input14.hidden = NO;
 self.inputTitle14.text = [[self.programBrain.inputs objectAtIndex:13] stringByAppendingString:@" ="];
 }
 if (self.programBrain.inputs.count >= 15){
 self.input15.hidden = NO;
 self.inputTitle15.text = [[self.programBrain.inputs objectAtIndex:14] stringByAppendingString:@" ="];
 }
 if (self.programBrain.inputs.count >= 16){
 self.input16.hidden = NO;
 self.inputTitle16.text = [[self.programBrain.inputs objectAtIndex:15] stringByAppendingString:@" ="];
 }
 if (self.programBrain.inputs.count >= 17){
 self.input17.hidden = NO;
 self.inputTitle17.text = [[self.programBrain.inputs objectAtIndex:16] stringByAppendingString:@" ="];
 }
 if (self.programBrain.inputs.count >= 18){
 self.input18.hidden = NO;
 self.inputTitle18.text = [[self.programBrain.inputs objectAtIndex:17] stringByAppendingString:@" ="];
 }
 if (self.programBrain.inputs.count >= 19){
 self.input19.hidden = NO;
 self.inputTitle19.text = [[self.programBrain.inputs objectAtIndex:18] stringByAppendingString:@" ="];
 }
 if (self.programBrain.inputs.count >= 20){
 self.input20.hidden = NO;
 self.inputTitle20.text = [[self.programBrain.inputs objectAtIndex:19] stringByAppendingString:@" ="];
 }
 
 
 
 //outputs
 self.output1.hidden = YES;
 self.output2.hidden = YES;
 self.output3.hidden = YES;
 self.output4.hidden = YES;
 self.output5.hidden = YES;
 self.output6.hidden = YES;
 self.output7.hidden = YES;
 self.output8.hidden = YES;
 self.output9.hidden = YES;
 self.output10.hidden = YES;
 self.output11.hidden = YES;
 self.output12.hidden = YES;
 self.output13.hidden = YES;
 self.output14.hidden = YES;
 self.output15.hidden = YES;
 self.output16.hidden = YES;
 self.output17.hidden = YES;
 self.output18.hidden = YES;
 self.output19.hidden = YES;
 self.output20.hidden = YES;
 
 self.outputTitle1.text = @"";
 self.outputTitle2.text = @"";
 self.outputTitle3.text = @"";
 self.outputTitle4.text = @"";
 self.outputTitle5.text = @"";
 self.outputTitle6.text = @"";
 self.outputTitle7.text = @"";
 self.outputTitle8.text = @"";
 self.outputTitle9.text = @"";
 self.outputTitle10.text = @"";
 self.outputTitle11.text = @"";
 self.outputTitle12.text = @"";
 self.outputTitle13.text = @"";
 self.outputTitle14.text = @"";
 self.outputTitle15.text = @"";
 self.outputTitle16.text = @"";
 self.outputTitle17.text = @"";
 self.outputTitle18.text = @"";
 self.outputTitle19.text = @"";
 self.outputTitle20.text = @"";
 
 if (self.programBrain.outputs.count >= 1){
 self.output1.hidden = NO;
 self.outputTitle1.text = [[self.programBrain.outputs objectAtIndex:0] stringByAppendingString:@" ="];
 }
 if (self.programBrain.outputs.count >= 2){
 self.output2.hidden = NO;
 self.outputTitle2.text = [[self.programBrain.outputs objectAtIndex:1] stringByAppendingString:@" ="];
 }
 if (self.programBrain.outputs.count >= 3){
 self.output3.hidden = NO;
 self.outputTitle3.text = [[self.programBrain.outputs objectAtIndex:2] stringByAppendingString:@" ="];
 }
 if (self.programBrain.outputs.count >= 4){
 self.output4.hidden = NO;
 self.outputTitle4.text = [[self.programBrain.outputs objectAtIndex:3] stringByAppendingString:@" ="];
 }
 if (self.programBrain.outputs.count >= 5){
 self.output5.hidden = NO;
 self.outputTitle5.text = [[self.programBrain.outputs objectAtIndex:4] stringByAppendingString:@" ="];
 }
 if (self.programBrain.outputs.count >= 6){
 self.output6.hidden = NO;
 self.outputTitle6.text = [[self.programBrain.outputs objectAtIndex:5] stringByAppendingString:@" ="];
 }
 if (self.programBrain.outputs.count >= 7){
 self.output7.hidden = NO;
 self.outputTitle7.text = [[self.programBrain.outputs objectAtIndex:6] stringByAppendingString:@" ="];
 }
 if (self.programBrain.outputs.count >= 8){
 self.output8.hidden = NO;
 self.outputTitle8.text = [[self.programBrain.outputs objectAtIndex:7] stringByAppendingString:@" ="];
 
 }
 if (self.programBrain.outputs.count >= 9){
 self.output9.hidden = NO;
 self.outputTitle9.text = [[self.programBrain.outputs objectAtIndex:8] stringByAppendingString:@" ="];
 }
 if (self.programBrain.outputs.count >= 10){
 self.output10.hidden = NO;
 self.outputTitle10.text = [[self.programBrain.outputs objectAtIndex:9] stringByAppendingString:@" ="];
 }
 if (self.programBrain.outputs.count >= 11){
 self.output11.hidden = NO;
 self.outputTitle11.text = [[self.programBrain.outputs objectAtIndex:10] stringByAppendingString:@" ="];
 }
 if (self.programBrain.outputs.count >= 12){
 self.output12.hidden = NO;
 self.outputTitle12.text = [[self.programBrain.outputs objectAtIndex:11] stringByAppendingString:@" ="];
 }
 if (self.programBrain.outputs.count >= 13){
 self.output13.hidden = NO;
 self.outputTitle13.text = [[self.programBrain.outputs objectAtIndex:12] stringByAppendingString:@" ="];
 }
 if (self.programBrain.outputs.count >= 14){
 self.output14.hidden = NO;
 self.outputTitle14.text = [[self.programBrain.outputs objectAtIndex:13] stringByAppendingString:@" ="];
 }
 if (self.programBrain.outputs.count >= 15){
 self.output15.hidden = NO;
 self.outputTitle15.text = [[self.programBrain.outputs objectAtIndex:14] stringByAppendingString:@" ="];
 }
 if (self.programBrain.outputs.count >= 16){
 self.output16.hidden = NO;
 self.outputTitle16.text = [[self.programBrain.outputs objectAtIndex:15] stringByAppendingString:@" ="];
 }
 if (self.programBrain.outputs.count >= 17){
 self.output17.hidden = NO;
 self.outputTitle17.text = [[self.programBrain.outputs objectAtIndex:16] stringByAppendingString:@" ="];
 }
 if (self.programBrain.outputs.count >= 18){
 self.output18.hidden = NO;
 self.outputTitle18.text = [[self.programBrain.outputs objectAtIndex:17] stringByAppendingString:@" ="];
 }
 if (self.programBrain.outputs.count >= 19){
 self.output19.hidden = NO;
 self.outputTitle19.text = [[self.programBrain.outputs objectAtIndex:18] stringByAppendingString:@" ="];
 }
 if (self.programBrain.outputs.count >= 20){
 self.output20.hidden = NO;
 self.outputTitle20.text = [[self.programBrain.outputs objectAtIndex:19] stringByAppendingString:@" ="];
 }
 */

/*
 - (void)changeScrollView
 {
 if (UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad) return;
 CGRect newFrame = self.scrollView.frame;
 if (self.navigationController.navigationBar.barStyle==UIBarStyleDefault) {
 if ([self landscape]) {
 newFrame.origin.y=-4;
 if (self.keyboardOnScreen) {
 if (!self.scrollViewIsShort) {
 newFrame.size.height=115;
 self.scrollViewIsShort=YES;
 }
 } else {
 if (self.scrollViewIsShort) {
 newFrame.size.height=135;
 self.scrollViewIsShort=NO;
 }
 }
 
 } else {
 if (newFrame.origin.y<1) {
 newFrame.origin.y=-4;
 }
 }
 } else {
 if ([self landscape]) {
 newFrame.origin.y=30;
 if (self.keyboardOnScreen) {
 if (!self.scrollViewIsShort) {
 newFrame.size.height=115;
 self.scrollViewIsShort=YES;
 }
 } else {
 if (self.scrollViewIsShort) {
 newFrame.size.height=135;
 self.scrollViewIsShort=NO;
 }
 }
 
 } else {
 newFrame.origin.y=40;
 }
 }
 
 self.scrollView.frame=newFrame;
 
 if (!self.scrollViewIsShort) {//long
 //if (self.keyboardOnScreen) {//keyboard
 if ([self landscape]) {//landscape
 self.scrollView.frame = CGRectMake(self.scrollView.frame.origin.x, self.scrollView.frame.origin.y-10, self.scrollView.frame.size.width, self.scrollView.frame.size.height-23);
 self.scrollViewIsShort=YES;
 }
 //}
 } else {//short
 if (!self.keyboardOnScreen) {//no keyboard
 self.scrollView.frame = CGRectMake(self.scrollView.frame.origin.x, self.scrollView.frame.origin.y+10, self.scrollView.frame.size.width, self.scrollView.frame.size.height+23);
 self.scrollViewIsShort=NO;
 }
 }
 }*/
