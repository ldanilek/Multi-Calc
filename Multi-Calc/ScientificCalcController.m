//
//  ScientificCalcController.m
//  Calculator
//
//  Created by Lee Danilek on 9/9/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "ScientificCalcController.h"
#import "CalculatorViewController.h"
#import "Variables.h"
#define CURSOR_BLINK_TIME .56

@interface ScientificCalcController() <VariablePickerPresenterProtocol, UIActionSheetDelegate, UIAlertViewDelegate>
@property (retain, readonly) ScientificBrain *brain;
@end

@implementation ScientificCalcController

#define COPY_EXPRESSION @"Copy expression"
#define COPY_ANSWER @"Copy answer"
#define PASTE @"Paste"
#define STORE_VAR @"Store in variable"

- (IBAction)longTapOnExpression:(UIGestureRecognizer *)sender {
    if (pasteString().length) {
        [[[UIActionSheet alloc] initWithTitle:nil delegate:self cancelButtonTitle:@"Cancel" destructiveButtonTitle:nil otherButtonTitles:STORE_VAR, PASTE, COPY_ANSWER, COPY_EXPRESSION, nil] showFromRect:sender.view.frame inView:self.view animated:YES];
    } else {//nothing to paste
        [[[UIActionSheet alloc] initWithTitle:nil delegate:self cancelButtonTitle:@"Cancel" destructiveButtonTitle:nil otherButtonTitles: STORE_VAR, COPY_ANSWER, COPY_EXPRESSION, nil] showFromRect:sender.view.frame inView:self.view animated:YES];
    }
}

- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex {
    if (alertView.cancelButtonIndex!=buttonIndex) {
        NSString *varName = [alertView textFieldAtIndex:0].text;
        [Variables setVariable:varName toValue:[self.brain computeExpression:self.display2.text]];
    }
}

- (BOOL)alertViewShouldEnableFirstOtherButton:(UIAlertView *)alertView {
    return [alertView textFieldAtIndex:0].text.length;
}

- (void)actionSheet:(UIActionSheet *)actionSheet clickedButtonAtIndex:(NSInteger)buttonIndex {
    if (actionSheet.cancelButtonIndex!=buttonIndex) {
        NSString *title = [actionSheet buttonTitleAtIndex:buttonIndex];
        if ([title isEqualToString:COPY_EXPRESSION]) {
            copyString(self.display1.text);
        } else if ([title isEqualToString:COPY_ANSWER]) {
            copyString(self.display2.text);
        } else if ([title isEqualToString:PASTE]) {
            [self addToDisplayCharacter:[NSString stringWithFormat:@"(%@)", pasteString()]];
        } else if ([title isEqualToString:STORE_VAR]) {
            UIAlertView *store = [[UIAlertView alloc] initWithTitle:@"Input Variable Name" message:[@"Variable name for storing: " stringByAppendingString:self.display2.text] delegate:self cancelButtonTitle:@"Cancel" otherButtonTitles:@"Store", nil];
            store.alertViewStyle=UIAlertViewStylePlainTextInput;
            [store show];
        }
    }
}

- (void)variablePicker:(VariablePickerTableViewController *)variablePicker pickedVariableOrConstant:(NSString *)variableOrConstant withValue:(NSString *)variableValue {
    [self addToDisplayCharacter:variableOrConstant];
    [self dismissViewControllerAnimated:YES completion:nil];
}

@synthesize shouldBlinkCursor;

@synthesize brain=_brain;

- (BOOL)shouldAutorotate {
    return NO;
}


- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskPortrait;
}

- (void)blinkCursor
{
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(blinkCursor) object:nil];
    BOOL cursorOnScreen = [self.display1.text containsString:@"|"];
    if (self.shouldBlinkCursor && !cursorOnScreen) {
        [self addToDisplayCharacter:@"|"];
    } else {
        [self deleteCursor];
    }
    [self performSelector:@selector(blinkCursor) withObject:nil afterDelay:CURSOR_BLINK_TIME];
}

- (void)viewDidAppear:(BOOL)animated
{
    [self blink];
    [super viewDidAppear:animated];
}

- (void)viewDidDisappear:(BOOL)animated
{
    self.shouldBlinkCursor=NO;
    [self deleteCursor];
    [super viewDidDisappear:animated];
}

@synthesize spinner;

@synthesize display;

- (IBAction)modePressed:(UIButton *)sender
{
    NSString *mode = sender.titleLabel.text;
    if ([mode isEqualToString:@"Menu"]) {
        [[self presentingViewController] dismissViewControllerAnimated:YES completion:nil];
    } else if ([mode isEqualToString:@"Vars"]) {
    } else {
        [self addToDisplayCharacter:mode];
    }
}

- (BOOL)newExpression
{
    NSString *display1WithoutCursor = [self.display1.text stringByReplacingOccurrencesOfString:@"|" withString:@""];
    BOOL isNew = ([display1WithoutCursor isEqual:@""] || !self.isEdittingEquation);
    return isNew;
    //[self addToDisplayCharacter:@"|"]; self.shouldBlinkCursor=YES;
}

- (NSSet *)operationsWhichNeedArgumentBefore
{
    if (!operationsWhichNeedArgumentBefore) {
        operationsWhichNeedArgumentBefore=[[NSSet alloc] initWithObjects:@"=", @"+", @"×", @"÷", @"^", @")", @"²", @"→", @"-", nil];
    }
    return operationsWhichNeedArgumentBefore;
}

- (void)addToDisplayCharacter:(NSString *)character
{
    self.shouldBlinkCursor=NO;
    [self deleteCursor];
    if ([[self operationsWhichNeedArgumentBefore] containsObject:character]) {//uses Ans
        if ([self newExpression]) {
            character = [@"Ans" stringByAppendingString:character];
        }
    }
    if ([character isEqualToString:@"±"]) {
        character=@"-";
    }
    if (self.isEdittingEquation) {
        self.display1.text = [self.display1.text stringByAppendingString:character];
    } else {
        self.display1.text = character;
    }
    
     self.isEdittingEquation=YES;
    self.shouldBlinkCursor=YES;
    if (![character isEqualToString:@"|"])  [self blink];
}

- (void)displayAnswer:(NumberValue *)answer
{
    NSString *answerString = [answer display];
    self.display2.text = answerString;
}

- (void)blink
{
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(blinkCursor) object:nil];
    [self addToDisplayCharacter:@"|"];
    self.shouldBlinkCursor=YES;
    [self performSelector:@selector(blinkCursor) withObject:nil afterDelay:CURSOR_BLINK_TIME];
}

@synthesize isEdittingEquation;

- (void)releaseOutlets {
    self.display1 = nil;
    self.display2 = nil;
}

@synthesize display1, display2;

- (NSString *)display
{
    NSString *firstLine = self.display1.text;
    NSString *theDisplay = firstLine;
    return theDisplay;
}

- (ScientificBrain *)brain{
    if (!_brain) {
        _brain = [[ScientificBrain alloc] init];
    }
    return _brain;
}

- (IBAction)easterEgg:(id)sender {
    [self addToDisplayCharacter:@"42"];
}

- (IBAction)digitPressed:(UIButton *)sender
{
    NSString *digit = sender.titleLabel.text;
    [self addToDisplayCharacter:digit];
}

- (void)deleteCursor
{
    self.display1.text = [self.display1.text deleteSubstring:@"|"];
}

- (NSString *)deleteLastCharacter//returns character deleted
{
    self.shouldBlinkCursor=NO;
    [self deleteCursor];
    NSString *deleted = nil;

    if (self.display1.text.length) deleted = [self.display1.text substringFromIndex:(self.display1.text.length-1)];
    if (self.display1.text.length) self.display1.text = [self.display1.text substringToIndex:(self.display1.text.length-1)];
    [self addToDisplayCharacter:@"|"];
    self.shouldBlinkCursor=YES;
    return deleted;
}

- (void)deleteLetter {
    [self.brain deleteCharacter:[self deleteLastCharacter]];
}

- (IBAction)operationPressed:(UIButton *)sender
{
    NSString *operation = sender.currentTitle;//sender.titleLabel.text
    if ([operation isEqual:@"C"])
    {
        [self.display1 setText:@""];
        [self.display2 setText:@""];
        self.brain.nestedParenthesis=0;
        [self blink];
        self.shouldBlinkCursor=YES;
        
    } else if ([operation isEqualToString:@"del"]) {//del
        [self.brain deleteCharacter:[self deleteLastCharacter]];
    } else if ([operation isEqualToString:@"="]) {
        self.shouldBlinkCursor=NO;
        [self deleteCursor];
        self.isEdittingEquation=NO;
        NSString *toCalculate = self.display;
        [spinner startAnimating];
        void(^uiUpdate)(NumberValue *) = ^(NumberValue *answer) {
            //update UI in main thread
            
            BOOL hasNotChanged = NO;
            NSString *mayBeChanged = self.display;
            hasNotChanged = [mayBeChanged isEqualToString:toCalculate];
            if (hasNotChanged) {//if user hasn't changed equation
                [self displayAnswer:answer];
                [Variables setVariable:@"Ans" toValue:answer];
            }
            [spinner stopAnimating];//stop spinning
        };
        void(^calculation)(void) = ^{
            NumberValue *answer = [self.brain computeExpression:toCalculate];//may take a while, send to other queue (allow other interface to work)
            
            [[NSOperationQueue mainQueue] addOperationWithBlock:^{
                uiUpdate(answer);
            }];
        };
        NSOperationQueue * calculateQueue = [[NSOperationQueue alloc] init];
        NSBlockOperation * calculationOperation = [NSBlockOperation blockOperationWithBlock:calculation];
        [calculateQueue addOperation:calculationOperation];
    } else if ([operation isEqual:@"⬅"]) {
        [self deleteLetter];
    } else if ([operation isEqual:@"Del"]) {
        [self deleteLetter];
    } else {
        if ([operation isEqual:@"√"]) {
            [self addToDisplayCharacter:@"√("];
            self.brain.nestedParenthesis++;
        } else if ([operation isEqualToString:@")"]) {
            [self addToDisplayCharacter:@")"];
            self.brain.nestedParenthesis--;
        } else if ([operation isEqualToString:@"("]) {
            [self addToDisplayCharacter:@"("];
            self.brain.nestedParenthesis++;
        } else {
            [self addToDisplayCharacter:operation];
        }
    }
}

- (void)dealloc
{
    [self releaseOutlets];
    /*[brain release];
    [super dealloc];
    [operationsWhichNeedArgumentBefore release];*/
}

- (void)didReceiveMemoryWarning
{
    // Releases the view if it doesn't have a superview.
    [super didReceiveMemoryWarning];
    
    // Release any cached data, images, etc that aren't in use.
}

#pragma mark - View lifecycle


// Implement viewDidLoad to do additional setup after loading the view, typically from a nib.
- (void)viewDidLoad
{
    self.isEdittingEquation=YES;
    self.display1.text = @"";
    [self displayAnswer:[NumberValue value:0]];
    [super viewDidLoad];
}

- (void)viewDidUnload
{
    [self releaseOutlets];
    [super viewDidUnload];
    // Release any retained subviews of the main view.
    // e.g. self.myOutlet = nil;
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    // Return YES for supported orientations
    return ((interfaceOrientation == UIInterfaceOrientationPortrait)||(interfaceOrientation == UIInterfaceOrientationPortraitUpsideDown));
}
@end

