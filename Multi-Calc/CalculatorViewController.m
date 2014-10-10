//
//  CalculatorViewController.m
//  Calculator
//
//  Created by Lee Danilek on 6/23/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "CalculatorViewController.h"
#import "NSString+ConvenienceString.h"
#import "NSArray+Convenience.h"
#import "UIViewController+Convenience.h"
#import "NSArray+Convenience.h"
#import "MultiCalcProtocol.h"
#import "MathExpressionProtocol.h"

#import "CalculatorBrain.h"
#import "CalculatorButtonsView.h"

@interface CalculatorViewController() <UIActionSheetDelegate, CalculatorViewControllerProtocol>
@property (weak, nonatomic) IBOutlet UIPageControl *pageControl;
+ (NSString *)insertString:(NSString *)inserted intoString:(NSString *)superstring atIndex:(unsigned int)index;
- (void)performScroll;
@property (weak, nonatomic) IBOutlet UITextView *expressionTextView;
- (void)noBlinkingOrCursor;
@property (strong, nonatomic) NSAttributedString *attributedText;
@property BOOL expressionsScrollingToLastRow;
@property BOOL answersScrollingToLastRow;

@property (strong) NSNumber *didPressDown;
@end

@implementation CalculatorViewController

- (IBAction)pageControlChanged:(UIPageControl *)sender {
    int page = sender.currentPage;
    [self scrollToButtonView:page+1 animated:YES];
}

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if ([segue.identifier isEqualToString:@"Pick Variable"]) {
        UINavigationController *destination = segue.destinationViewController;
        VariablePickerTableViewController *picker = (VariablePickerTableViewController *)destination.visibleViewController;
        picker.delegate=self;
    } else if ([segue.identifier isEqualToString:[self.class landscapeIndentifier]]) {
        CalculatorViewController *calculator = segue.destinationViewController;
        calculator.brain=self.brain;
        calculator.landscape=YES;
        [self.navigationController pushViewController:calculator animated:NO];
    }
}

- (void)variablePicker:(VariablePickerTableViewController *)variablePicker pickedVariableOrConstant:(NSString *)variableOrConstant withValue:(NSString *)variableValue {
    UIButton *dumbButton = [[UIButton alloc]init];
    [dumbButton setTitle:variableOrConstant forState:UIControlStateNormal];
    [self digitPressed:dumbButton];
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (NSDictionary *)unrepeatableAttributes {
    return [NSDictionary dictionaryWithObjectsAndKeys:[UIFont systemFontOfSize:2], NSFontAttributeName, nil];
}

- (void)setAttributedText:(NSAttributedString *)attributedText {
    _attributedText=attributedText;
    NSMutableAttributedString *plusSpace = [[NSMutableAttributedString alloc] initWithAttributedString:attributedText];
    [plusSpace appendAttributedString:[[NSAttributedString alloc] initWithString:@" " attributes:[self unrepeatableAttributes]]];
    self.expressionTextView.attributedText=plusSpace;
}

- (void)tryToSimplify:(NSNumber *)expressionNumber {
    int expressionIndex = [expressionNumber intValue];
    if ([self.brain simplifiedAtIndex:expressionIndex]) {//happens asynchronously so might not be done simplifying yet.
        [self.brain simplifyExpressionAtIndex:expressionIndex];
        [[self.navigationController.navigationBar.subviews objectOfClass:[UIActivityIndicatorView class]] removeFromSuperview];
        [self expressionsChanged];
        [self performSelector:@selector(expressionsChanged) withObject:nil afterDelay:1.2];
    } else {
        [self performSelector:@selector(tryToSimplify:) withObject:expressionNumber afterDelay:.1];
    }
}

- (void)tryToDifferentiate:(NSNumber *)expressionNumber {
    int expressionIndex = [expressionNumber intValue];
    if ([self.brain derivativeAtIndex:expressionIndex]) {//happens asynchronously so might not be done simplifying yet.
        [self.brain differentiateExpressionAtIndex:expressionIndex];
        [[self.navigationController.navigationBar.subviews objectOfClass:[UIActivityIndicatorView class]] removeFromSuperview];
        [self expressionsChanged];
    } else {
        [self performSelector:@selector(tryToDifferentiate:) withObject:expressionNumber afterDelay:.1];
    }
}

- (void)tryToAntidifferentiate:(NSNumber *)expressionNumber {
    int expressionIndex = [expressionNumber intValue];
    if ([self.brain antiderivativeAtIndex:expressionIndex]) {//happens asynchronously so might not be done simplifying yet.
        [self.brain antidifferentiateExpressionAtIndex:expressionIndex];
        [[self.navigationController.navigationBar.subviews objectOfClass:[UIActivityIndicatorView class]] removeFromSuperview];
        [self expressionsChanged];
    } else {
        [self performSelector:@selector(tryToAntidifferentiate:) withObject:expressionNumber afterDelay:.1];
    }
}

- (unsigned int)cursorIndex {
    return [self.brain expressionCursorIndex];
}

- (void)copyString:(NSString *)string {
    copyString(string);
}

- (void)actionSheet:(UIActionSheet *)actionSheet clickedButtonAtIndex:(NSInteger)buttonIndex {
    NSString *titleOfButton = [actionSheet buttonTitleAtIndex:buttonIndex];
    int expressionIndex = [self.expressions indexPathForSelectedRow].row;
    NSString *title;
    if ([self.answersTable indexPathForSelectedRow]) {
        expressionIndex = [self.answersTable indexPathForSelectedRow].row;
        title = [self.answersTable cellForRowAtIndexPath:[self.answersTable indexPathForSelectedRow]].textLabel.text;
    } else {
        title = [self.expressions cellForRowAtIndexPath:[self.expressions indexPathForSelectedRow]].textLabel.text;
    }
    if ([titleOfButton containsString:@"Insert Expression"]) {
        [self.brain stringEntered:[NSString stringWithFormat:@"(%@)",[self.brain expressionAtIndex:expressionIndex]]];
    } else if ([titleOfButton containsString:@"Insert Answer"]) {
        [self.brain digitPressed:[self.brain answerAtIndex:expressionIndex]];
    } else if ([titleOfButton containsString:@"Store Answer"]) {
        [self.brain storeAnswerInX:expressionIndex];
    } else if ([titleOfButton containsString:@"Simplify"]) {
        if (![self.brain simplifiedAtIndex:expressionIndex]) {
            UIActivityIndicatorView *activityIndicator = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleWhiteLarge];
            activityIndicator.center=[self.navigationController.navigationBar center];
            [self.navigationController.navigationBar addSubview:activityIndicator];
            [activityIndicator startAnimating];
        }
        [self tryToSimplify:[NSNumber numberWithInt:expressionIndex]];
    } else if (buttonIndex==actionSheet.destructiveButtonIndex) {
        [self.brain deleteExpressionIndex:expressionIndex];
    } else if ([titleOfButton containsString:@"Up"]) {
        [self.brain moveOperandUp:(int)expressionIndex];
    } else if ([titleOfButton containsString:@"Down"]) {
        [self.brain moveOperandDown:(int)expressionIndex];
    } else if ([titleOfButton containsString:@"Insert Operand"]) {
        [self.brain digitPressed:[self.brain answerAtIndex:expressionIndex]];
    } else if ([titleOfButton containsString:@"Deriv"]||[titleOfButton containsString:@"Differen"]) {
        if (![self.brain derivativeAtIndex:expressionIndex]) {
            UIActivityIndicatorView *activityIndicator = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleWhiteLarge];
            activityIndicator.center=[self.navigationController.navigationBar center];
            [self.navigationController.navigationBar addSubview:activityIndicator];
            [activityIndicator startAnimating];
        }
        [self tryToDifferentiate:[NSNumber numberWithInt:expressionIndex]];
    } else if ([titleOfButton containsString:@"Integrate"]||[titleOfButton containsString:@"Antid"]) {
        if (![self.brain antiderivativeAtIndex:expressionIndex]) {
            UIActivityIndicatorView *activityIndicator = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleWhiteLarge];
            activityIndicator.center=[self.navigationController.navigationBar center];
            [self.navigationController.navigationBar addSubview:activityIndicator];
            [activityIndicator startAnimating];
        }
        [self tryToAntidifferentiate:[NSNumber numberWithInt:expressionIndex]];
    } else if ([titleOfButton containsString:@"Copy"]) {
        [self copyString:title];
    }
    if (buttonIndex!=actionSheet.cancelButtonIndex) {
        [self expressionsChanged];
    }
    [self.expressions deselectRowAtIndexPath:[self.expressions indexPathForSelectedRow] animated:YES];
    [self.answersTable deselectRowAtIndexPath:[self.answersTable indexPathForSelectedRow] animated:YES];
}

#pragma mark - Typing
@synthesize expressionTextView = _expressionTextView;
@synthesize pageControl = _pageControl;

+ (NSString *)insertString:(NSString *)inserted intoString:(NSString *)superstring atIndex:(unsigned int)index {
    NSString *before= [superstring substringToIndex:index];
    NSString *after = [superstring substringFromIndex:index];
    return [NSString stringWithFormat:@"%@%@%@", before, inserted, after];
}

@synthesize expressions=_expressions;

- (IBAction)backToMenu:(id)sender {
    id menu = [self presentingViewController];
    [menu dismissModalViewControllerAnimated:YES];
}

- (IBAction)operationPressed:(UIButton *)sender
{
    NSString *operation = sender.currentTitle;
    if (!operation) {
        operation=sender.currentAttributedTitle.string;
    }
    [self operationName:operation];
}

- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView {
    
}

#pragma mark - Cursor

#define CURSOR_BLINK_TIME .56

@synthesize cursorIndex=_cursorIndex;

- (void)insertCursor {
    if ([self.expressionTextView respondsToSelector:@selector(setAttributedText:)]) {
        NSMutableAttributedString *newLineText = [[NSMutableAttributedString alloc] initWithAttributedString:self.attributedText];
        NSAttributedString *cursor = [[NSAttributedString alloc] initWithString:CURSOR attributes:[self.brain cursorAttributes]];
        if (self.cursorIndex<=newLineText.length) {
            [newLineText insertAttributedString:cursor atIndex:self.cursorIndex];
            self.attributedText=newLineText;
        }
    } else {
        NSString *newLineText = self.expressionTextView.text;
        newLineText = [CalculatorViewController insertString:CURSOR intoString:newLineText atIndex:self.cursorIndex];
        self.expressionTextView.text=newLineText;
    }
    [self performSelector:@selector(removeCursor) withObject:nil afterDelay:CURSOR_BLINK_TIME];
}

- (void)blink {
    [self noBlinkingOrCursor];
    [self insertCursor];
    NSRange cursorRange =[self.expressionTextView.text rangeOfString:CURSOR];
    [self.expressionTextView scrollRangeToVisible:cursorRange];
}

- (void)noBlinkingOrCursor {
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(removeCursor) object:nil];
    [self removeCursor];
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(insertCursor) object:nil];
}

- (void)removeCursor {
    if ([self.expressionTextView respondsToSelector:@selector(setAttributedText:)]) {
        NSMutableAttributedString *text = [[NSMutableAttributedString alloc] initWithAttributedString:self.attributedText];
        NSRange rangeOfCursor = [[text string] rangeOfString:CURSOR];
        if (rangeOfCursor.length) {
            [text replaceCharactersInRange:rangeOfCursor withAttributedString:[[NSAttributedString alloc] initWithString:@""]];
        }
        self.attributedText=text;
    } else {
        self.expressionTextView.text=[self.expressionTextView.text deleteSubstring:CURSOR];
    }
    [self performSelector:@selector(insertCursor) withObject:nil afterDelay:CURSOR_BLINK_TIME];
}

#pragma mark - Computing

@synthesize brain=_brain;

- (CalculatorBrain *)brain{
    if (!_brain)
    {
        _brain = [[CalculatorBrain alloc] init];
    }
    return _brain;
}

- (void)equals {
    if (!self.brain.expressionToDisplay.length) {
        [self.brain restorePreviousExpression];
    }
    NSOperationQueue * calculateQueue = [[NSOperationQueue alloc] init];
    void(^uiBlock)(void) = ^ {
        [self expressionsChanged];
    };
    void(^calculationBlock)(void) = ^(void) {
        [self.brain equalsPressed];
        [[NSOperationQueue mainQueue] addOperationWithBlock:uiBlock];
    };
    NSBlockOperation *calculation = [NSBlockOperation blockOperationWithBlock:calculationBlock];
    [calculateQueue addOperation:calculation];
}

- (void)operationName:(NSString *)operation
{
    [self noBlinkingOrCursor];
    if ([operation isEqualToString:@"="]) {//=
        [self equals];
    } else if ([operation isEqual:@"⬅"]||[operation isEqualToString:@"del"]) {
        [self.brain deleteCharacter];
        [self expressionsChanged];
    } else {
        if (!self.brain.rpn) {
            if ([[CalculatorButtonsView operationsWithParenthesisValue] containsObject:operation]) {
                operation=[operation stringByAppendingString:@"("];
            } else if ([[self.class operationsWhichNeedArgumentBefore] containsObject:operation]) {
                if (![self.brain expressionToDisplay].length) operation=[@"Ans" stringByAppendingString:operation];
            }
        }
        
        [self.brain operationPressed:operation];
        [self expressionsChanged];
    }
}

#pragma mark - Display

+ (NSSet *)operationsWhichNeedArgumentBefore {
    static NSSet *operations;
    if (!operations) {
        operations = [[NSSet alloc] initWithObjects:@"+", @"*", @"/", @"^", @"²", @"→", @"!", nil];
    }
    return operations;
}

- (void)scrollToLastExpression {
    if ([self.brain expressionCount]) {
        self.expressionsScrollingToLastRow=YES;
        self.answersScrollingToLastRow=YES;
        int expressionCount = [self.brain expressionCount];
        NSIndexPath *lastIndexPath = [NSIndexPath indexPathForRow:expressionCount-1 inSection:0];
        [self.expressions scrollToRowAtIndexPath:lastIndexPath atScrollPosition:UITableViewScrollPositionBottom animated:YES];
        [self.answersTable scrollToRowAtIndexPath:lastIndexPath atScrollPosition:UITableViewScrollPositionBottom animated:YES];
    }
}

- (IBAction)digitPressed:(UIButton *)sender
{
    NSString *digit = sender.currentTitle;
    if (!digit) {
        digit=sender.currentAttributedTitle.string;
    }
    [self.brain digitPressed:digit];
    [self reloadExpression];
}

- (void)clear {
    [self.brain clearPressed];
    [self expressionsChanged];
    [self blink];
}

#pragma mark - Buttons

@synthesize buttonViews=_buttonViews;
@synthesize buttonScrollView=_buttonScrollView;

- (void)loadButtons
{
    if (!self.buttonViews) {
        CGRect newFrame = self.buttonScrollView.bounds;
        self.buttonViews=[NSArray array];
        for (int n=0; n<3; n++) {
            CalculatorButtonsView *buttonView = [[CalculatorButtonsView alloc] initWithFrame:newFrame];
            buttonView.calculatorViewController=self;
            [self.buttonScrollView addSubview:buttonView];
            self.buttonViews=[self.buttonViews arrayByAddingObject:buttonView];
            newFrame.origin.x+=self.buttonScrollView.bounds.size.width;
            [buttonView setUpButtonPage:n];
        }
        self.buttonScrollView.pagingEnabled=YES;
        self.buttonScrollView.contentSize = CGSizeMake(self.buttonScrollView.bounds.size.width*3, self.buttonScrollView.bounds.size.height);
        //self.expressionTextView.inputView=self.buttonScrollView; //this leads to very odd looks, but it could work
        self.expressionTextView.userInteractionEnabled=YES;
        [self scrollToButtonView:3 animated:NO];
    }
}

- (void)scrollToButtonView:(unsigned int)index animated:(BOOL)animated {
    CGRect rect = CGRectMake(self.buttonScrollView.bounds.size.width*(index-1), 0, self.buttonScrollView.bounds.size.width, self.buttonScrollView.bounds.size.height);
    [self.buttonScrollView scrollRectToVisible:rect animated:animated];
}

- (void)performScroll {
    [self scrollToButtonView:2 animated:YES];
}

- (void)reloadExpression {
    NSString *expression = [self.brain expressionToDisplay];
    if ([expression isKindOfClass:[NSAttributedString class]]) {
        self.attributedText=(NSAttributedString *)expression;
    } else {
        self.expressionTextView.text=expression;
    }
    [self blink];
}

- (void)expressionsChanged {
    [self reloadExpression];
    [self.expressions reloadData];
    [self.answersTable reloadData];
    [self scrollToLastExpression];
}

- (void)scrollViewWillEndDragging:(UIScrollView *)scrollView withVelocity:(CGPoint)velocity targetContentOffset:(inout CGPoint *)targetContentOffset {
    NSLog(@"end dragging");
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    if ([scrollView isEqual:self.expressions]) {
        if (!self.expressionsScrollingToLastRow) {
            self.answersTable.contentOffset=scrollView.contentOffset;
            self.answersScrollingToLastRow=YES;
        }
        self.expressionsScrollingToLastRow=NO;
    } else if ([scrollView isEqual:self.answersTable]) {
        if (!self.answersScrollingToLastRow) {
            self.expressions.contentOffset=scrollView.contentOffset;
            self.expressionsScrollingToLastRow=YES;
        }
        self.answersScrollingToLastRow=NO;
    } else if ([scrollView isEqual:self.buttonScrollView]) {//otherwise would activate for tables
        int(^round)(double value) = ^(double value) {
            int rounded = value;
            double difference = value-rounded;
            if (difference>=.5) {
                rounded++;
            }
            return rounded;
        };
        unsigned int buttonScroll = round(scrollView.contentOffset.x/self.buttonScrollView.bounds.size.width);
        self.pageControl.currentPage=buttonScroll;
    }
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (BOOL)tableView:(UITableView *)tableView shouldHighlightRowAtIndexPath:(NSIndexPath *)indexPath {
    return indexPath.row<self.brain.expressionCount;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    NSString *title;
    if ([tableView isEqual:self.expressions]) {
        title = @"Expression";
    } else {
        title = @"Answer";
    }
    return title;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return MAX([self.brain expressionCount],1);
}

- (CGRect)rectOfTableView:(UITableView *)tableView cellFrame:(CGRect)cellFrame {
    return CGRectMake(tableView.frame.origin.x+cellFrame.origin.x,tableView.frame.origin.y+cellFrame.origin.y,cellFrame.size.width,cellFrame.size.height);
}

- (void)presentExpressionOptions {
    UIActionSheet *actionSheet;
    NSIndexPath *indexOfExpressionSelected = [self.expressions indexPathForSelectedRow];
    NSString *title = [self.expressions cellForRowAtIndexPath:indexOfExpressionSelected].textLabel.text;
    if (self.brain.rpn) {
        actionSheet = [[UIActionSheet alloc] initWithTitle:title delegate:self cancelButtonTitle:@"Cancel" destructiveButtonTitle:@"Delete Operand" otherButtonTitles:@"Insert Operand", @"Move Up", @"Move Down", @"Copy", nil];
    } else {
        BOOL isInconsistentExpression = [self.brain inconsistentExpressionAtIndex:indexOfExpressionSelected.row];
        if (isInconsistentExpression) {
            actionSheet = [[UIActionSheet alloc] initWithTitle:title delegate:self cancelButtonTitle:@"Cancel" destructiveButtonTitle:@"Delete Expression" otherButtonTitles:@"Differentiate", @"Integrate", @"Insert Expression", @"Simplify", @"Copy", nil];
        } else {
            actionSheet = [[UIActionSheet alloc] initWithTitle:title delegate:self cancelButtonTitle:@"Cancel" destructiveButtonTitle:@"Delete Expression" otherButtonTitles:@"Insert Expression", @"Simplify", @"Copy", nil];
        }
    }
    BOOL iPad = UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM();
    if (iPad) {
        [actionSheet showFromRect:[self.expressions rectForRowAtIndexPath:indexOfExpressionSelected] inView:self.expressions animated:YES];
    }
    else [actionSheet showFromTabBar:self.tabBarController.tabBar];
}

- (void)presentAnswerOptions {
    UIActionSheet *actionSheet;
    NSIndexPath *indexOfExpressionSelected = [self.answersTable indexPathForSelectedRow];
    NSString *title = [self.answersTable cellForRowAtIndexPath:indexOfExpressionSelected].textLabel.text;
    if (self.brain.rpn) {
        actionSheet = [[UIActionSheet alloc] initWithTitle:title delegate:self cancelButtonTitle:@"Cancel" destructiveButtonTitle:@"Delete Operand" otherButtonTitles:@"Insert Operand", @"Move Up", @"Move Down", @"Copy", nil];
    } else {
        BOOL isInconsistentAnswer = [self.brain inconsistentExpressionAtIndex:indexOfExpressionSelected.row];
        if (isInconsistentAnswer) {
            actionSheet = [[UIActionSheet alloc] initWithTitle:title delegate:self cancelButtonTitle:@"Cancel" destructiveButtonTitle:@"Delete Expression" otherButtonTitles:@"Differentiate", @"Integrate", @"Copy", nil];
        } else {
            actionSheet = [[UIActionSheet alloc] initWithTitle:title delegate:self cancelButtonTitle:@"Cancel" destructiveButtonTitle:@"Delete Expression" otherButtonTitles:@"Insert Answer", @"Store Answer in X", @"Copy", nil];
        }
    }
    BOOL iPad = UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM();
    if (iPad)[actionSheet showFromRect:[self.answersTable rectForRowAtIndexPath:indexOfExpressionSelected] inView:self.answersTable animated:YES];
    else [actionSheet showFromTabBar:self.tabBarController.tabBar];
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if ([tableView isEqual:self.expressions]) {
        [self presentExpressionOptions];
    } else {
        [self presentAnswerOptions];
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM()) {
        return 40;
    } else {
        return 18;//35;
    }
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell;
    if ([tableView isEqual:self.expressions]) {
        static NSString *CellIdentifier = @"ExpressionCell";
        cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
        if (!cell) {
            cell=[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CellIdentifier];
        }
        if (self.brain.expressionCount>indexPath.row) {
            NSString *title = [self.brain expressionAtIndex:indexPath.row];
            cell.textLabel.text=title;
        } else {
            cell.textLabel.text=@"";
        }
        
        cell.textLabel.textAlignment=NSTextAlignmentLeft;
        cell.textLabel.textColor=[UIColor darkGrayColor];
    } else {
        static NSString *CellIdentifier = @"AnswerCell";
        cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
        if (!cell) {
            cell=[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:CellIdentifier];
        }
        if (self.brain.expressionCount>indexPath.row) {
            NSString *answer = [self.brain answerAtIndex:indexPath.row];
            cell.textLabel.text=answer;
        } else {
            cell.textLabel.text=@"";
        }
        
    }
    cell.textLabel.font=[UIFont systemFontOfSize:30];
    
    return cell;
}

#pragma mark - Mode

- (IBAction)modePressed:(UIButton *)sender
{
    [self noBlinkingOrCursor];
    NSString *mode = sender.titleLabel.text;
    if ([mode isEqualToString:@"Menu"]) {
        [[self presentingViewController] dismissViewControllerAnimated:YES completion:nil];
    } else if ([mode isEqualToString:@"<"]) {
        [self.brain moveCursorLeft];
    } else if ([mode isEqualToString:@">"]) {
        [self.brain moveCursorRight];
    } else if ([mode equals:@"C"]) {
        [self clear];
    }
    [self blink];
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

- (IBAction)longTapOnExpression:(UIGestureRecognizer *)sender {
    if (!self.didPressDown) {
        NSString *string = pasteString();
        if (string) {
            [self.brain stringEntered:[NSString stringWithFormat:@"(%@)", string]];
            [self expressionsChanged];
        }
        self.didPressDown=[NSNumber numberWithBool:YES];
        [self performSelector:@selector(setDidPressDown:) withObject:nil afterDelay:2];
    }
}

#define GRAPH_OFFSET 105
#define TABLE_OFFSET 140

- (void)viewWillAppear:(BOOL)animated
{
    [self loadButtons];
    [self.tabBarController.class attemptRotationToDeviceOrientation];
    UINavigationBar *navBar = self.navigationController.navigationBar;
    //navBar.tintColor=[UIColor colorWithRed:0 green:0 blue:.2 alpha:1];
    //navBar.translucent = NO;
    if (self.brain.rpn) {
        navBar.tintColor=self.view.backgroundColor;
        self.title=@"RPN Calculation";
    } else {
        self.title = @"Expressions";
    }
    
    navBar.topItem.title=self.tabBarItem.title;
    
    if (self.landscape) {
        BOOL first=YES;
        for (UIActivityIndicatorView *spinner in [self.tabBarController.tabBar.subviews filter:^BOOL(UIView *subview){return [subview isKindOfClass:[UIActivityIndicatorView class]];}]) {
            double change = GRAPH_OFFSET;
            if (first) {
                change = TABLE_OFFSET;
            }
            first=NO;
            CGRect currentFrame = spinner.frame;
            CGRect finalFrame=currentFrame;
            finalFrame.origin.x+=change;
            spinner.frame=finalFrame;
        }
    } else {
        if (self.view.bounds.size.height<370) { //iphone landscape?
            self.answersTable.frame=CGRectMake(167, 10, 146, 118);
            self.expressions.frame = CGRectMake(7, 10, 160, 118);
        }
    }
    
    [super viewWillAppear:animated];
    
    
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    if (self.landscape) {
        BOOL first=YES;
        for (UIActivityIndicatorView *spinner in [self.tabBarController.tabBar.subviews filter:^BOOL(UIView *subview){return [subview isKindOfClass:[UIActivityIndicatorView class]];}]) {
            double change = -1*GRAPH_OFFSET;
            if (first) {
                change=-1*TABLE_OFFSET;
            }
            first=NO;
            CGRect currentFrame = spinner.frame;
            CGRect finalFrame=currentFrame;
            finalFrame.origin.x+=change;
            spinner.frame=finalFrame;
        }
    }
}

- (UIInterfaceOrientation)interfaceOrientation {
    UIInterfaceOrientation interfaceOrientation = UIInterfaceOrientationPortrait;
    UIDeviceOrientation orientation = [[UIDevice currentDevice] orientation];
    switch (orientation) {
        case UIDeviceOrientationUnknown:
            interfaceOrientation=UIInterfaceOrientationPortrait;
            break;
            
        case UIDeviceOrientationFaceDown:
            interfaceOrientation=UIInterfaceOrientationPortrait;
            break;
            
        case UIDeviceOrientationFaceUp:
            interfaceOrientation=UIInterfaceOrientationPortrait;
            break;
            
        case UIDeviceOrientationLandscapeLeft:
            interfaceOrientation=UIInterfaceOrientationLandscapeLeft;
            break;
            
        case UIDeviceOrientationLandscapeRight:
            interfaceOrientation=UIInterfaceOrientationLandscapeRight;
            break;
            
        default:
            break;
    }
    return interfaceOrientation;
}

static BOOL orientationsOpposite(UIInterfaceOrientation first, UIInterfaceOrientation second) {
    BOOL landscape = UIInterfaceOrientationIsLandscape(first)&&UIInterfaceOrientationIsLandscape(second);
    BOOL portrait = UIInterfaceOrientationIsPortrait(first)&&UIInterfaceOrientationIsPortrait(second);
    return portrait||landscape;
}

static BOOL fourInchScreen(void) {
    return [[UIScreen mainScreen] bounds].size.height>480 && UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPhone; //phone with screen height greater than 480 must be 4-inch screen
}

+ (NSString *)landscapeIndentifier {
    static NSString * identifier;
    if (!identifier) {
        if (fourInchScreen()) {
            identifier = @"Landscape4\"";
        } else {
            identifier = @"Landscape";
        }
    }
    return identifier;
}
/*
- (void)didRotateFromInterfaceOrientation:(UIInterfaceOrientation)fromInterfaceOrientation {
    [super didRotateFromInterfaceOrientation:fromInterfaceOrientation];
    
    if (!orientationsOpposite(fromInterfaceOrientation, self.interfaceOrientation)) {
        if (UIInterfaceOrientationIsLandscape(self.interfaceOrientation)) {
            if ([[self navigationController] viewControllers].count==1) {
                @try {
                    [self performSegueWithIdentifier:[self.class landscapeIndentifier] sender:nil];
                }
                @catch (NSException *exception) {
                    
                }
                @finally {
                    
                }
            
            }
        } else {
            [self.navigationController popToRootViewControllerAnimated:NO];
        }
    }
    
}*/
/*
- (void)willRotateToInterfaceOrientation:(UIInterfaceOrientation)toInterfaceOrientation duration:(NSTimeInterval)duration {
    if (!orientationsOpposite(toInterfaceOrientation, self.interfaceOrientation)) {
        if (UIInterfaceOrientationIsLandscape(toInterfaceOrientation)) {
            @try {
                [self performSegueWithIdentifier:@"Landscape" sender:nil];
            }
            @catch (NSException *exception) {
                ;
            }
        } else {
            [self.navigationController popToRootViewControllerAnimated:NO];
        }
    }
    
    [super willRotateToInterfaceOrientation:toInterfaceOrientation duration:duration];
}
*/

- (BOOL)isLandscape {
    return UIInterfaceOrientationIsLandscape(self.interfaceOrientation);
}

static BOOL isIPad() {
    return UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM();
}

- (CalculatorButton *)buttonWithTitle:(NSString *)title {
    for (id view in self.view.subviews) {
        if ([view isKindOfClass:[CalculatorButton class]]) {
            if ([[view currentTitle] isEqualToString:title]) {
                return view;
            }
        }
    }
    return nil;
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    
    BOOL landscape = [self isLandscape];
    BOOL fourInch = fourInchScreen();
    BOOL iPad = isIPad();
    
    CGFloat screenCenter = self.view.bounds.size.width/2;
    CGFloat screenWidth = self.view.bounds.size.width;
    CGFloat screenHeight = self.view.bounds.size.height;
    CGFloat expressionPercent = 0.6;
    CGFloat buttonScrollViewWidth;
    CGFloat buttonScrollViewHeight;
    if (isIPad()) {
        if ([self isLandscape]) {
            buttonScrollViewWidth=806;
            buttonScrollViewHeight=212;
        } else {
            buttonScrollViewWidth=436;
            buttonScrollViewHeight=451;
        }
    } else {
        if ([self isLandscape]) {
            buttonScrollViewWidth=356;
            buttonScrollViewHeight=85;
        } else {
            buttonScrollViewWidth=188;
            buttonScrollViewHeight=186;
        }
    }
    CGFloat pageControlHeight = 10;//self.pageControl.bounds.size.height;
    CGFloat statusBarHeight = [UIApplication sharedApplication].statusBarFrame.size.height;
    if (statusBarHeight>100) {
        statusBarHeight=20;
    }
    CGFloat tabBarHeight = self.tabBarController.tabBar.bounds.size.height;
    CGFloat navigationControlHeight = self.navigationController.navigationBar.bounds.size.height;
    if ([self isLandscape] && !isIPad()) {
        navigationControlHeight=32;
    } else {
        navigationControlHeight=44;
    }
    CGFloat spaceBetweenButtonsAndText = 5;
    CGFloat textViewHeight;
    if (isIPad()) textViewHeight=81;
    else textViewHeight=34;
    
    CGFloat tableViewLeftX = 0;
    CGFloat tableViewRightX = screenWidth;
    if (landscape) {
        tableViewRightX=screenWidth - (screenWidth-buttonScrollViewWidth)/2;
        if (!fourInch) {
            tableViewLeftX=(screenWidth-buttonScrollViewWidth)/2;
        }
        if (iPad) {
            tableViewRightX=buttonScrollViewWidth;
        }
    }
    CGFloat tableViewHeight = screenHeight-tabBarHeight-pageControlHeight-buttonScrollViewHeight-spaceBetweenButtonsAndText-textViewHeight-statusBarHeight-navigationControlHeight;
    
    CGFloat leftButtonsCenter = (screenWidth-buttonScrollViewWidth)/4;
    CGFloat rightButtonsCenter = (screenWidth-buttonScrollViewWidth)*3.0/4 + buttonScrollViewWidth;
    if (landscape) {
        rightButtonsCenter = (screenWidth-tableViewRightX)/2+tableViewRightX;
    }
    CGFloat leftSideButtonsY = screenHeight-tabBarHeight-pageControlHeight-buttonScrollViewHeight;
    CGFloat rightSideButtonsY = leftSideButtonsY;
    CGFloat rightSideButtonsBottomY = screenHeight-tabBarHeight-pageControlHeight;
    CGFloat leftSideButtonsBottomY=rightSideButtonsBottomY;
    if ([self isLandscape]) {
        rightSideButtonsY=statusBarHeight+navigationControlHeight;
        if (!fourInchScreen()) {
            leftSideButtonsY=statusBarHeight+navigationControlHeight;
        }
        if (iPad) {
            leftSideButtonsBottomY=screenHeight-tabBarHeight-pageControlHeight-buttonScrollViewHeight-spaceBetweenButtonsAndText;
        }
    }
    CGFloat expressionWidth = (tableViewRightX-tableViewLeftX)*expressionPercent;
    CGFloat answerWidth = (tableViewRightX-tableViewLeftX)-expressionWidth;
    
    CGFloat leftLeftButtonCenters = leftButtonsCenter;
    CGFloat leftRightButtonCenters = leftButtonsCenter;//right part of left buttons
    if (fourInch&&landscape) {
        leftLeftButtonCenters = leftButtonsCenter/2;
        leftRightButtonCenters = leftButtonsCenter*3/2;//right part of left buttons
    }
    
    CGRect buttonScrollViewBounds = CGRectMake(0, 0, buttonScrollViewWidth, buttonScrollViewHeight);
    CGPoint buttonScrollViewCenter = CGPointMake(screenCenter, screenHeight-tabBarHeight-pageControlHeight-buttonScrollViewHeight/2);
    self.buttonScrollView.bounds=buttonScrollViewBounds;
    self.buttonScrollView.center=buttonScrollViewCenter;
    if (iPad&&landscape) {
        self.buttonScrollView.frame=CGRectMake(0, screenHeight-tabBarHeight-pageControlHeight-buttonScrollViewHeight, buttonScrollViewWidth, buttonScrollViewHeight);
    }
    int scrolledPage = self.pageControl.currentPage;
    [self.buttonViews performOnObjects:^(CalculatorButtonsView *buttonView) {
        buttonView.landscape=[self isLandscape];
        int n = buttonView.page;
        CGRect newFrame = self.buttonScrollView.bounds;
        newFrame.origin.x=self.buttonScrollView.bounds.size.width * n;
        buttonView.frame=newFrame;
        self.buttonScrollView.contentSize = CGSizeMake(self.buttonScrollView.bounds.size.width*3, self.buttonScrollView.bounds.size.height);
        [buttonView reloadButtons];
    }];
    [self scrollToButtonView:scrolledPage+1 animated:NO];
    
    int verticalButtons = (int)!fourInch || !landscape;
    
    CalculatorButton *clear = [self buttonWithTitle:@"C"];
    CalculatorButton *del = [self buttonWithTitle:@"del"];
    CalculatorButton *store = [self buttonWithTitle:@"→"];
    CGFloat spaceBetweenLeftButtons = (leftSideButtonsBottomY-leftSideButtonsY-clear.bounds.size.height-del.bounds.size.height-store.bounds.size.height)/2;
    if (!verticalButtons) {
        spaceBetweenLeftButtons=(leftSideButtonsBottomY-leftSideButtonsY-del.bounds.size.height-store.bounds.size.height);
    }
    
    CGPoint clearCenter = CGPointMake(leftLeftButtonCenters, leftSideButtonsY+clear.bounds.size.height/2);
    clear.center=clearCenter;
    
    CGPoint delCenter = CGPointMake(leftRightButtonCenters, leftSideButtonsY+(clear.bounds.size.height+spaceBetweenLeftButtons)*verticalButtons+del.bounds.size.height/2);
    del.center=delCenter;
    
    CGPoint stoCenter = CGPointMake(leftRightButtonCenters, leftSideButtonsY+clear.bounds.size.height*verticalButtons+spaceBetweenLeftButtons*(1+verticalButtons)+del.bounds.size.height+store.bounds.size.height/2);
    store.center=stoCenter;
    
    
    //right buttons
    CalculatorButton *leftParen = [self buttonWithTitle:@"("];
    CalculatorButton *rightParen = [self buttonWithTitle:@")"];
    CalculatorButton *ans = [self buttonWithTitle:@"Ans"];
    CalculatorButton *i = [self buttonWithTitle:@"i"];
    CalculatorButton *equals = [self buttonWithTitle:@"="];
    CalculatorButton *left = [self buttonWithTitle:@"<"];
    CalculatorButton *right = [self buttonWithTitle:@">"];
    
    CGFloat spaceBetweenRightButtons = (rightSideButtonsBottomY-rightSideButtonsY-leftParen.bounds.size.height-ans.bounds.size.height-equals.bounds.size.height-left.bounds.size.height)/3;
    
    CGPoint toLeftCenter = CGPointMake(rightButtonsCenter-left.bounds.size.width/2, rightSideButtonsY+left.bounds.size.height/2);
    left.center=toLeftCenter;
    
    CGPoint toRightCenter = CGPointMake(rightButtonsCenter+right.bounds.size.width/2, rightSideButtonsY+right.bounds.size.height/2);
    right.center=toRightCenter;
    
    CGPoint leftParenCenter = CGPointMake(rightButtonsCenter-leftParen.bounds.size.width/2, rightSideButtonsY+left.bounds.size.height+spaceBetweenRightButtons+ leftParen.bounds.size.height/2);
    leftParen.center=leftParenCenter;
    
    CGPoint rightParenCenter = CGPointMake(rightButtonsCenter+rightParen.bounds.size.width/2, rightSideButtonsY+right.bounds.size.height+spaceBetweenRightButtons+rightParen.bounds.size.height/2);
    rightParen.center=rightParenCenter;
    
    CGPoint ansCenter = CGPointMake(rightButtonsCenter-ans.bounds.size.width/2, rightSideButtonsY+left.bounds.size.height+spaceBetweenRightButtons*2+leftParen.bounds.size.height+ans.bounds.size.height/2);
    ans.center=ansCenter;
    
    CGPoint iCenter = CGPointMake(rightButtonsCenter+i.bounds.size.width/2, rightSideButtonsY+right.bounds.size.height+spaceBetweenRightButtons*2+rightParen.bounds.size.height+i.bounds.size.height/2);
    i.center=iCenter;
    
    CGPoint equalCenter = CGPointMake(rightButtonsCenter, rightSideButtonsY+right.bounds.size.height+spaceBetweenRightButtons*3+rightParen.bounds.size.height+ans.bounds.size.height+equals.bounds.size.height/2);
    equals.center=equalCenter;
    
    CGRect pageControlBounds = CGRectMake(0, 0, screenWidth, self.pageControl.bounds.size.height);
    CGPoint pageControlCenter = CGPointMake(screenCenter, screenHeight-tabBarHeight-pageControlHeight/2);
    self.pageControl.bounds=pageControlBounds;
    self.pageControl.center=pageControlCenter;
    
    CGRect textViewFrame = CGRectMake(tableViewLeftX, screenHeight-tabBarHeight-pageControlHeight-buttonScrollViewHeight-spaceBetweenButtonsAndText-textViewHeight, tableViewRightX-tableViewLeftX, textViewHeight);
    self.expressionTextView.frame=textViewFrame;
    //if ([self isLandscape]) statusBarHeight=0;
    CGRect expressionsFrame = CGRectMake(tableViewLeftX, statusBarHeight+navigationControlHeight, expressionWidth, tableViewHeight);
    CGRect answersFrame = CGRectMake(tableViewLeftX+expressionWidth, statusBarHeight+navigationControlHeight, answerWidth, tableViewHeight);
    self.expressions.frame=expressionsFrame;
    self.answersTable.frame=answersFrame;
}

 - (void)viewDidLoad
 {
     self.pageControl.currentPage=1;
     if ([[[self.navigationController viewControllers] objectAtIndex:0] isEqual:self]) {
         
         [self loadEquations];
     } else {
         [self loadButtons];
         [self.buttonViews performOnObjects:^(CalculatorButtonsView *buttonView) {
             buttonView.landscape=YES;
         }];
     }
     self.buttonScrollView.delegate=self;
     [self.expressionTextView setText:@""];
     [super viewDidLoad];
     
     UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(longTapOnExpression:)];
     [self.expressionTextView addGestureRecognizer:longPress];
     
     [self.answersTable reloadData];
     [self.expressions reloadData];
 }

- (void)viewDidUnload
{
    [self setPageControl:nil];
    [self setExpressionTextView:nil];
    [super viewDidUnload];
}

@synthesize onScreen;

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    if (self.onScreen) {
        return YES;
    }
    return (interfaceOrientation==UIInterfaceOrientationPortrait);
}

#define NOTFIRSTTIMEGRAPHER @"Has Started Grapher Up Before"

- (void)viewDidAppear:(BOOL)animated
{
    [self blink];
    [super viewDidAppear:animated];
    /*
    if (![[NSUserDefaults standardUserDefaults] boolForKey:NOTFIRSTTIMEGRAPHER]) {
        [[NSUserDefaults standardUserDefaults] setBool:YES forKey:NOTFIRSTTIMEGRAPHER];
        [[NSUserDefaults standardUserDefaults] synchronize];
        
    }*/
    if (!self.onScreen) {
        [self performScroll];
    }
    [self.buttonScrollView flashScrollIndicators];
    self.onScreen=YES;
    [self.tabBarController.class attemptRotationToDeviceOrientation];
    /*
    if (self.landscape) {
        if (self.interfaceOrientation==UIInterfaceOrientationLandscapeLeft||self.interfaceOrientation==UIInterfaceOrientationLandscapeRight) {
            //ok, no change
        } else {
            [self.navigationController popToRootViewControllerAnimated:NO];
        }
    } else {
        if (self.interfaceOrientation==UIInterfaceOrientationLandscapeLeft||self.interfaceOrientation==UIInterfaceOrientationLandscapeRight) {
            @try {
                [self performSegueWithIdentifier:[self.class landscapeIndentifier] sender:nil];
            }
            @catch (NSException *exception) {
                NSLog(@"Didn't work: %@", exception);
            }
        }
    }*/
    
    [self.answersTable reloadData];
    [self.expressions reloadData];
    [self scrollToLastExpression];
}


- (void)stopSpinners {
    [[NSOperationQueue mainQueue] addOperationWithBlock:^{
        for (UIActivityIndicatorView *spinner in [self.tabBarController.tabBar.subviews filter:^BOOL(UIView *subview){return [subview isKindOfClass:[UIActivityIndicatorView class]];}]) {
            [spinner stopAnimating];
            [spinner removeFromSuperview];
        }
    }];
}

- (void)reloadEquations {
    for (Equation *equation in self.brain.equations) {
        if ([equation isKindOfClass:[ImplicitEquation class]]) {
            ImplicitEquation *implicitEquation = (ImplicitEquation *)equation;
            ImplicitValue implicitRoot = implicitEquation.implicitValues;
            double root2 = implicitRoot(2,4,1);
            NSLog(@"Root : %g", root2);
        } else {
            
            Function function = equation.function;
            double function2 = function(2);
            NSLog(@"Function: %g", function2);
            
            if (equation.displayInfo) {
                Root roots = [equation.expression rootWithVariable:[equation.expression independentVariable]];
                Root minsAndMaxes = [equation.expression maximaAndMinimaWithIndependentVariable:[equation.expression independentVariable]];
                Root inflections = [equation.expression inflectionPointWithVariable:[equation.expression independentVariable]];
                double root = roots(3, 1);
                NSLog(@"Root:%g", root);
                double maxMin = minsAndMaxes(3,1);
                NSLog(@"Max or Min:%g", maxMin);
                double inflection = inflections(3,1);
                NSLog(@"Inflection:%g", inflection);
            }
        }
    }
}

- (void)loadEquations {
    void(^reload)(void) = ^ {
        [self reloadEquations];
        [self stopSpinners];
    };
    NSOperationQueue *queue = [[NSOperationQueue alloc] init];
    [queue addOperationWithBlock:reload];
    
    UIActivityIndicatorView *activityIndicator = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleWhite];
    double diff= 56;
    if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM()) {
        diff = 235;
    }
    activityIndicator.frame=CGRectMake(self.view.bounds.size.width-diff, 10, 30, 30);
    activityIndicator.hidesWhenStopped=YES;
    UITabBar *generalTabBar = self.tabBarController.tabBar;
    [generalTabBar addSubview:activityIndicator];
    [activityIndicator startAnimating];
    
    double diff2 = 136;
    if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM()) {
        diff2=345;
    }
    UIActivityIndicatorView *activityIndicatorGraph = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleWhite];
    activityIndicatorGraph.frame=CGRectMake(self.view.bounds.size.width-diff2, 10, 30, 30);
    activityIndicatorGraph.hidesWhenStopped=YES;
    [generalTabBar addSubview:activityIndicatorGraph];
    [activityIndicatorGraph startAnimating];
}

- (BOOL)shouldAutorotate {
    return NO;
}
- (NSUInteger)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskAll;
}

- (UIInterfaceOrientation)preferredInterfaceOrientationForPresentation {
    return UIInterfaceOrientationPortrait;
}

@end
