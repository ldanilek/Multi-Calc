//
//  ScientificCalcController.m
//  Calculator
//
//  Created by Lee Danilek on 9/9/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "ScientificCalcController.h"
#import "CalculatorViewController.h"
#define CURSOR_BLINK_TIME .56

@implementation ScientificCalcController

@synthesize shouldBlinkCursor;



- (void)blinkCursor
{
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(blinkCursor) object:nil];
    BOOL cursorOnScreen = [ProgramBrain string:self.display1.text containsString:@"|"];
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
/*
#define TUTORIALDONE @"ScientificTutorialDone"

- (UIView *)tutorialView
{
    UIView *tutorialView = nil;
    
    if (![[NSUserDefaults standardUserDefaults] valueForKey:TUTORIALDONE]) {
        
        CGRect rect = self.view.bounds;
        rect.origin.x+=10;
        rect.origin.y+=10;
        rect.size.width-=20;
        rect.size.height-=20;
        tutorialView = [[UIView alloc] initWithFrame:rect];
        rect.origin.x+=5;
        rect.origin.y+=5;
        rect.size.width-=10;
        rect.size.height-=10;
        
        UITextView *textView = [[UITextView alloc] initWithFrame:rect];
        textView.text = @"This is the menu. It is organized with generic calculators on top, organised by complexity, and specialized programs below, also organized by complexity. Tap to access a calculator.";
        tutorialView.backgroundColor = [UIColor colorWithWhite:1 alpha:.4];
        
        [tutorialView addSubview:textView];
        
    }
    [[NSUserDefaults standardUserDefaults] setBool:YES forKey:TUTORIALDONE];
    [[NSUserDefaults standardUserDefaults] synchronize];
    
    return tutorialView;
}*/


- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    self.modalTransitionStyle=UIModalTransitionStyleFlipHorizontal;
    return self;
}

@synthesize spinner;

@synthesize delegate;

@synthesize display;

- (IBAction)modePressed:(UIButton *)sender
{
    NSString *mode = sender.titleLabel.text;
    if ([mode isEqualToString:@"Menu"]) {
        [self.delegate dismissModalViewControllerAnimated:YES];
    } else if ([mode isEqual:@"Ans"]) {
        [self addToDisplayCharacter:@"Ans"];
    }
}

- (BOOL)newExpression
{
    NSString *display1WithoutCursor = [self.display1.text stringByReplacingOccurrencesOfString:@"|" withString:@""];
    BOOL isNew = ([display1WithoutCursor isEqual:@""] || !self.isEdittingEquation);
    return isNew;
    [self addToDisplayCharacter:@"|"]; self.shouldBlinkCursor=YES;
}

- (NSSet *)operationsWhichNeedArgumentBefore
{
    if (!operationsWhichNeedArgumentBefore) {
        operationsWhichNeedArgumentBefore=[[NSSet alloc] initWithObjects:@"=", @"+", @"×", @"÷", @"^", @")", @"²", @"→", nil];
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

- (void)displayAnswer:(double)answer
{
    NSString *answerString = [NSString stringWithFormat:@"%g", answer];
    if (answer==NIL_VALUE) {
        answerString=@"Invalid";
        [self.delegate playSound];
    }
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
    if (!brain) {brain = [[ScientificBrain alloc] init];
        brain.computeDelegate=self.delegate;
    }
    return brain;
}

- (IBAction)digitPressed:(UIButton *)sender
{
    NSString *digit = sender.titleLabel.text;
    [self addToDisplayCharacter:digit];
}

- (void)deleteCursor
{
    self.display1.text = [self.display1.text stringByReplacingOccurrencesOfString:@"|" withString:@""];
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
        if ([self.delegate supportsBlocks]) {
            self.shouldBlinkCursor=NO;
            [self deleteCursor];
            self.isEdittingEquation=NO;
            NSString *toCalculate = self.display;
            [spinner startAnimating];
            dispatch_queue_t calculateQueue = dispatch_queue_create("Calculate on Scientific Calculator", NULL);//create queue
            dispatch_async(calculateQueue, ^{
                double answer = [self.brain computeExpression:toCalculate];//may take a while, send to other queue (allow other interface to work)
                
                dispatch_async(dispatch_get_main_queue(), ^{//update UI in main thread
                    
                    BOOL hasNotChanged = NO;
                    NSString *mayBeChanged = self.display;
                    hasNotChanged = [mayBeChanged isEqualToString:toCalculate];
                    if (hasNotChanged) {//if user hasn't changed equation
                        [self displayAnswer:answer];
                        [ProgramBrain analyzeVariableSetter:[NSString stringWithFormat:@"%g→Ans", answer] delegate:self.delegate];
                    }
                    [spinner stopAnimating];//stop spinning
                });
            });
            dispatch_release(calculateQueue);
        } else {
            self.shouldBlinkCursor=NO;
            [self deleteCursor];
            self.isEdittingEquation=NO;
            NSString *toCalculate = self.display;
            double answer = [self.brain computeExpression:toCalculate];
            [self displayAnswer:answer];
            [ProgramBrain analyzeVariableSetter:[NSString stringWithFormat:@"%g→Ans", answer] delegate:self.delegate];
        }
        
    } else if ([operation isEqual:@"⬅"]) {
        [self.brain deleteCharacter:[self deleteLastCharacter]];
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
    [self displayAnswer:0];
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

