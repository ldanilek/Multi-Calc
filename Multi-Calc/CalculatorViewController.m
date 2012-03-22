//
//  CalculatorViewController.m
//  Calculator
//
//  Created by Lee Danilek on 6/23/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <AudioToolbox/AudioToolbox.h>
#import "CalculatorViewController.h"
#import "NSString+ConvenienceString.h"
#import "NSArray+Convenience.h"

@interface CalculatorViewController()
@property (weak, nonatomic) IBOutlet UIPageControl *pageControl;
+ (NSString *)insertString:(NSString *)inserted intoString:(NSString *)superstring atIndex:(unsigned int)index;
- (void)performScroll;
@property (weak, nonatomic) IBOutlet UITextView *expressionTextView;
- (void)noBlinkingOrCursor;
@end

@implementation CalculatorViewController

#pragma mark - Typing
@synthesize expressionTextView = _expressionTextView;
@synthesize pageControl = _pageControl;

+ (NSString *)insertString:(NSString *)inserted intoString:(NSString *)superstring atIndex:(unsigned int)index {
    NSString *before= [superstring substringToIndex:index];
    NSString *after = [superstring substringFromIndex:index];
    return [NSString stringWithFormat:@"%@%@%@", before, inserted, after];
}

- (void)addTextToDisplay:(NSString *)text {
    self.expressionTextView.text=[CalculatorViewController insertString:text intoString:self.expressionTextView.text atIndex:self.cursorIndex];
    self.cursorIndex+=text.length;
}

@synthesize expressionsAndAnswers=_expressionsAndAnswers;

- (void)addToDisplayCharacter:(NSString *)character
{
    if (!character.length) {
        NSLog(@"No Character"); return;
    }
    [self noBlinkingOrCursor];
    if ([[self.class operationsWhichNeedArgumentBefore] containsObject:character]) {//auto-insert Ans
        if (!self.expressionTextView.text.length) {
            character = [@"Ans" stringByAppendingString:character];
        }
    }
    [self addTextToDisplay:character];
    [self blink];
    NSRange cursorRange =[self.expressionTextView.text rangeOfString:CURSOR];
    [self.expressionTextView scrollRangeToVisible:cursorRange];
}

- (IBAction)backToMenu:(id)sender {
    [[self presentingViewController] dismissModalViewControllerAnimated:YES];
}

- (IBAction)operationPressed:(UIButton *)sender
{
    NSString *operation = sender.currentTitle;
    [self operationName:operation];
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    unsigned int buttonScroll = floor(scrollView.contentOffset.x/self.buttonScrollView.bounds.size.width);
    self.pageControl.currentPage=buttonScroll;
}

#pragma mark - Cursor

#define CURSOR_BLINK_TIME .56

@synthesize cursorIndex=_cursorIndex;

- (unsigned int)safeCursorIndex {
    NSString *lineText = self.expressionTextView.text;
    if (_cursorIndex>lineText.length) {
        _cursorIndex=lineText.length;
    }
    return _cursorIndex;
}

- (void)setCursorIndex:(unsigned int)cursorIndex {//range: 0 to end of screen
    if (cursorIndex!=_cursorIndex) {
        NSString *currentText = [self.expressionTextView.text stringByReplacingOccurrencesOfString:CURSOR withString:@""];
        if (cursorIndex>currentText.length) {
            cursorIndex=currentText.length;
        }
        _cursorIndex=cursorIndex;
        [self blink];
    }
}

- (void)insertCursor {
    NSString *newLineText = self.expressionTextView.text;
    newLineText = [CalculatorViewController insertString:CURSOR intoString:self.expressionTextView.text atIndex:self.cursorIndex];
    self.expressionTextView.text=newLineText;
    [self performSelector:@selector(removeCursor) withObject:nil afterDelay:CURSOR_BLINK_TIME];
}

- (void)blink {
    [self noBlinkingOrCursor];
    [self insertCursor];
}

- (void)noBlinkingOrCursor {
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(removeCursor) object:nil];
    [self removeCursor];
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(insertCursor) object:nil];
}

- (void)removeCursor {
    self.expressionTextView.text=[self.expressionTextView.text deleteSubstring:CURSOR];
    [self performSelector:@selector(insertCursor) withObject:nil afterDelay:CURSOR_BLINK_TIME];
}

#pragma mark - Computing

@synthesize brain=_brain;

@synthesize delegate=_delegate;

- (CalculatorBrain *)brain{
    if (!_brain)
    {
        _brain = [[CalculatorBrain alloc] init];
        _brain.delegate=(id <MathematicAnalyzationDelegate>) self.delegate;
    }
    return _brain;
}

- (void)equals {
    if (!self.expressionTextView.text.length) {
        [self addToDisplayCharacter:@"Ans"];
    }
    
    [self noBlinkingOrCursor];
    NSString *toCalculate = self.expressionTextView.text;
    dispatch_queue_t calculateQueue = dispatch_queue_create("Calculate on Graphing Calculator", NULL);//create queue
    
    int decimals = [self.delegate valueForSettingTitle:@"Decimal Place Value"];
    dispatch_async(calculateQueue, ^{
        NumberValue answer = [self.brain computeExpression:toCalculate];//may take a while, send to other queue (allow other interface to work)
        answer.value = Round(answer.value,decimals);
        if (GoodValue(answer)) {
            if (answer.value==42) {
                [self.delegate playGoodSound];
            }
        } else {
            //sound
            [self.delegate playSound];
        }
        
        dispatch_async(dispatch_get_main_queue(), ^{//update UI in main thread
           BOOL hasNotChanged = NO;
           NSString *mayBeChanged = self.expressionTextView.text;
           hasNotChanged = [mayBeChanged isEqualToString:toCalculate];
           if (hasNotChanged) {//if user hasn't changed equation
               [self expressionAnswer:answer];//adds "=<#answer#>"
           }
        });
    });
    dispatch_release(calculateQueue);
}

- (void)operationName:(NSString *)operation
{
    [self noBlinkingOrCursor];
    if ([operation isEqual:@"C"]) {
        [self clear];
    } else if ([operation isEqualToString:@"="]) {//=
        [self equals];
    } else if ([operation isEqual:@"⬅"]) {
        [self.brain deleteCharacter:[self deleteLastCharacter]];
    } else if ([[CalculatorButtonsView operationsWithParenthesisValue] containsObject:operation]) {
        [self addToDisplayCharacter:[operation stringByAppendingString:@"("]];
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

#pragma mark - Display

+ (NSSet *)operationsWhichNeedArgumentBefore {
    return [[NSSet alloc] initWithObjects:@"+", @"*", @"/", @"^", @"²", @"→", nil];
}

- (void)expressionAnswer:(NumberValue)answer {
    [self noBlinkingOrCursor];
    NSString *answerString=[NSString displayOfValue:answer delegate:self.delegate];
    NSString *expressionString = self.expressionTextView.text;
    self.expressionsAndAnswers = [self.expressionsAndAnswers arrayByAddingObject:[NSArray arrayWithObjects:expressionString, answerString, nil]];
    [self.expressions reloadData];
    NSIndexPath *lastIndexPath = [NSIndexPath indexPathForRow:self.expressionsAndAnswers.count-1 inSection:0];
    [self.expressions scrollToRowAtIndexPath:lastIndexPath atScrollPosition:UITableViewScrollPositionBottom animated:YES];
    self.expressionTextView.text=@"";
    self.cursorIndex=0;
    
    [[NSString stringWithFormat:@"%@→Ans", [NSString replacementForValue:answer delegate:self.delegate]] analyzeVariableSetterDelegate:self.delegate];
    
    [self blink];
}

- (IBAction)digitPressed:(UIButton *)sender
{
    NSString *digit = sender.titleLabel.text;
    [self addToDisplayCharacter:digit];
}

- (NSString *)deleteLastCharacter//returns character deleted
{
    if (!self.cursorIndex) {
        [self blink];return @"";
    }
    [self noBlinkingOrCursor];
    NSString *current=self.expressionTextView.text;
    NSRange range = NSMakeRange(self.cursorIndex-1, 1);
    NSString *deleted = [current substringWithRange:range];
    self.expressionTextView.text=[current deleteRange:range];
    self.cursorIndex--;
    [self blink];
    return deleted;
}

- (void)clear {
    self.expressionTextView.text=@"";
    self.cursorIndex=0;
    self.brain.nestedParenthesis=0;
    [self blink];
}

#pragma mark - Buttons

@synthesize buttonViews=_buttonViews;
@synthesize buttonScrollView=_buttonScrollView;
@synthesize answerKey=_answerKey;

- (void)loadButtons
{
    if (!self.buttonViews) {
        CGRect newFrame = self.buttonScrollView.bounds;
        self.buttonViews=[NSArray array];
        for (int n=0; n<4; n++) {
            CalculatorButtonsView *buttonView = [[CalculatorButtonsView alloc] initWithFrame:newFrame];
            buttonView.calculatorViewController=self;
            [self.buttonScrollView addSubview:buttonView];
            self.buttonViews=[self.buttonViews arrayByAddingObject:buttonView];
            newFrame.origin.x+=self.buttonScrollView.bounds.size.width;
        }
        self.buttonScrollView.pagingEnabled=YES;
        self.buttonScrollView.contentSize = CGSizeMake(self.buttonScrollView.bounds.size.width*4, self.buttonScrollView.bounds.size.height);
    }
    BOOL secondKeyboards = !self.firstOperationLayoutShowing;
    for (CalculatorButtonsView *buttonView in self.buttonViews) {
        buttonView.second=secondKeyboards;
        int index = [self.buttonViews indexOfObject:buttonView];
        [buttonView setUpButtonPage:index];
    }
}

- (void)scrollToButtonView:(unsigned int)index {
    CGRect rect = CGRectMake(self.buttonScrollView.bounds.size.width*(index-1), 0, self.buttonScrollView.bounds.size.width, self.buttonScrollView.bounds.size.height);
    [self.buttonScrollView scrollRectToVisible:rect animated:YES];
}

- (void)scrollBack {
    [self scrollToButtonView:1];
}

- (void)performScroll {
    [self scrollToButtonView:2];
    [self performSelector:@selector(scrollBack) withObject:nil afterDelay:.5];
}

@synthesize firstOperationLayoutShowing=_firstOperationLayoutShowing;

#pragma mark - Table

- (NSArray *)expressionsAndAnswers {
    if (!_expressionsAndAnswers) {
        _expressionsAndAnswers=[NSArray array];
    }
    return _expressionsAndAnswers;
}

@synthesize expressions=_expressions;

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return [self.expressionsAndAnswers count];
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *CellIdentifier = @"ExpressionCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (!cell) {
        cell=[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:CellIdentifier];
    }
    NSString *title = [[self.expressionsAndAnswers objectAtIndex:indexPath.row] objectAtIndex:0];
    cell.textLabel.text=title;
    cell.detailTextLabel.text=[[self.expressionsAndAnswers objectAtIndex:indexPath.row] lastObject];
    return cell;
}

#pragma mark - Mode

- (IBAction)modePressed:(UIButton *)sender
{
    NSString *mode = sender.titleLabel.text;
    if ([mode isEqualToString:@"Menu"]) {
        [[self presentingViewController] dismissModalViewControllerAnimated:YES];
    } else if ([mode isEqualToString:@"2nd"]) {
        //sender.highlighted=YES;
        int x = [self buttonScrollView].contentOffset.x;
        if (x<100) {
            [self scrollToButtonView:2];
        }
        self.firstOperationLayoutShowing = !self.firstOperationLayoutShowing;
        [sender setTitle:@"1st" forState:UIControlStateNormal];
        [self loadButtons];
    } else if ([mode isEqualToString:@"1st"]) {
        self.firstOperationLayoutShowing = !self.firstOperationLayoutShowing;
        [sender setTitle:@"2nd" forState:UIControlStateNormal];
        [self loadButtons];
    } else if ([mode isEqualToString:@"<"]) {
        self.cursorIndex--;
    } else if ([mode isEqualToString:@">"]) {
        self.cursorIndex++;
    }
}

#pragma mark - View lifecycle

- (void)viewDidDisappear:(BOOL)animated
{
    [self noBlinkingOrCursor];
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [super viewDidDisappear:animated];
}

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    self.modalTransitionStyle=UIModalTransitionStyleFlipHorizontal;
    return self;
}

- (void)viewWillAppear:(BOOL)animated
{
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(totalFunctionProcesses:) name:COMPUTEFUNCTIONTOTALPROGRESS object:self.brain];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(startingFunctionProcess:) name:COMPUTEFUNCTIONSTARTPROCESS object:self.brain];
    [self loadButtons];
    [super viewWillAppear:animated];
}

- (void)viewDidLayoutSubviews {
    BOOL portrait = (self.interfaceOrientation == UIInterfaceOrientationPortrait)||(self.interfaceOrientation == UIInterfaceOrientationPortraitUpsideDown);
    if (portrait) {
        if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM()) {
            self.expressions.frame=CGRectMake(6, 50, 755, 318);
        } else {
            self.expressions.frame=CGRectMake(6, 50, 307, 115);
        }
    } else {
        CGRect screen = [[UIScreen mainScreen] bounds];
        UINavigationBar *navigationBar = [[[self.view subviews] filter:^(UIView *view){
            return [view isKindOfClass:[UINavigationBar class]];
        }] lastObject];
        double topBarHeight = navigationBar.bounds.size.height;
        double bottomBarHeight = self.tabBarController.tabBar.bounds.size.height;
        double statusBar = 20;
        CGRect newRect = CGRectMake(0, topBarHeight, screen.size.height, screen.size.width-statusBar-topBarHeight-bottomBarHeight);
        self.expressions.frame=newRect;
    }
}

 - (void)viewDidLoad
 {
     self.firstOperationLayoutShowing=YES;
     self.cursorIndex=0;
     [self.expressionTextView setText:@""];
     self.firstOperationLayoutShowing=YES;
     [super viewDidLoad];
 }

- (void)viewDidUnload
{
    [self setPageControl:nil];
    [self setExpressionTextView:nil];
    [super viewDidUnload];
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    return YES;
}

- (void)viewDidAppear:(BOOL)animated
{
    [self blink];
    self.brain.radians = [self.delegate valueForSettingTitle:@"Radians"];
    [super viewDidAppear:animated];
    
    if (![[NSUserDefaults standardUserDefaults] boolForKey:@"Has Started Grapher Up Before"]) {
        [[NSUserDefaults standardUserDefaults] setBool:YES forKey:@"Has Started Grapher Up Before"];
        [[NSUserDefaults standardUserDefaults] synchronize];
        [self performScroll];
    }
    [self.buttonScrollView flashScrollIndicators];
}

@end
