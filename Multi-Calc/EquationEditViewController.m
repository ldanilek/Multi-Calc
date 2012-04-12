//
//  EquationEditViewController.m
//  Multi-Calc
//
//  Created by Lee Danilek on 3/18/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "EquationEditViewController.h"
#import "CalculatorButtonsView.h"
#import "NSString+MathematicAnalyzation.h"

@interface EquationEditViewController ()
@property (weak, nonatomic) IBOutlet UISegmentedControl *parametricInputControl;

@end

@implementation EquationEditViewController

- (IBAction)parametricInputValueChanged:(UISegmentedControl *)sender {
    if (self.parametricInputControl.selectedSegmentIndex) {
        self.changedEquation.functionString=[self.equationTextView.text deleteSubstring:@"|"];
        self.equationTextView.text=self.changedEquation.functionYString;
    } else {
        self.changedEquation.functionYString=[self.equationTextView.text deleteSubstring:@"|"];
        self.equationTextView.text=self.changedEquation.functionString;
    }
    self.cursorIndex=self.equationTextView.text.length;
}

#define CURSOR @"|"

@synthesize parametricInputControl = _parametricInputControl;

@synthesize buttonViews=_buttonViews;
@synthesize buttonScrollView = _buttonScrollView;
@synthesize equationTextView = _equationTextView;
@synthesize typeControl = _typeControl;
@synthesize variableButton = _variableButton;

@synthesize equationToEdit=_equationToEdit;


#define CURSOR_BLINK_TIME .56

@synthesize cursorIndex=_cursorIndex;

- (unsigned int)safeCursorIndex {
    NSString *lineText = self.equationTextView.text;
    if (_cursorIndex>lineText.length) {
        _cursorIndex=lineText.length;
    }
    return _cursorIndex;
}

- (void)setCursorIndex:(unsigned int)cursorIndex {//range: 0 to end of screen
    if (cursorIndex!=_cursorIndex) {
        NSString *currentText = [self.equationTextView.text stringByReplacingOccurrencesOfString:CURSOR withString:@""];
        if (cursorIndex>currentText.length) {
            cursorIndex=currentText.length;
        }
        _cursorIndex=cursorIndex;
        [self blink];
    }
}

+ (NSString *)insertString:(NSString *)inserted intoString:(NSString *)superstring atIndex:(unsigned int)index {
    NSString *before= [superstring substringToIndex:index];
    NSString *after = [superstring substringFromIndex:index];
    return [NSString stringWithFormat:@"%@%@%@", before, inserted, after];
}

- (void)insertCursor {
    NSString *newLineText = self.equationTextView.text;
    newLineText = [EquationEditViewController insertString:CURSOR intoString:newLineText atIndex:self.cursorIndex];
    self.equationTextView.text=newLineText;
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
    self.equationTextView.text=[self.equationTextView.text deleteSubstring:CURSOR];
    [self performSelector:@selector(insertCursor) withObject:nil afterDelay:CURSOR_BLINK_TIME];
}


- (void)loadButtons
{
    if (!self.buttonViews) {
        CGRect newFrame = self.buttonScrollView.bounds;
        self.buttonViews=[NSArray array];
        for (int n=0; n<6; n++) {
            CalculatorButtonsView *buttonView = [[CalculatorButtonsView alloc] initWithFrame:newFrame];
            buttonView.calculatorViewController=self;
            [self.buttonScrollView addSubview:buttonView];
            self.buttonViews=[self.buttonViews arrayByAddingObject:buttonView];
            newFrame.origin.x+=self.buttonScrollView.bounds.size.width;
            [buttonView setUpButtonPage:n];
        }
        self.buttonScrollView.pagingEnabled=YES;
        self.buttonScrollView.contentSize = CGSizeMake(self.buttonScrollView.bounds.size.width*6, self.buttonScrollView.bounds.size.height/2);
    }
}

@synthesize delegate=_delegate;

- (void)addToDisplay:(NSString *)text {
    self.equationTextView.text=[EquationEditViewController insertString:text intoString:self.equationTextView.text atIndex:self.cursorIndex];
    self.cursorIndex+=text.length;
}

- (void)clear {
    [self noBlinkingOrCursor];
    self.changedEquation.functionString=@"";
    self.changedEquation.functionYString=@"";
    self.equationTextView.text=@"";
    self.cursorIndex=0;
    [self blink];
}

- (void)deleteCharacter {
    [self noBlinkingOrCursor];
    NSString *text = [NSString stringWithString:self.equationTextView.text];
    if (text.length) {
        text=[text substringToIndex:text.length-1];
        self.cursorIndex--;
    }
    self.equationTextView.text=text;
    [self blink];
}

- (IBAction)operationPressed:(UIButton *)sender {
    NSString *text = sender.titleLabel.text;
    if ([[CalculatorButtonsView operationsWithParenthesisValue] containsObject:text]) {
        [self addToDisplay:[text stringByAppendingString:@"("]];
    } else if ([text equals:@"Delete"]) {
        [self deleteCharacter];
    } else if ([text equals:@"Clear"]) {
        [self clear];
    } else {
        [self addToDisplay:text];
    }
}

- (IBAction)digitPressed:(UIButton *)sender {
    [self addToDisplay:(NSString *)sender.titleLabel.text];
}

@synthesize changedEquation=_changedEquation;

- (Equation *)changedEquation {
    if (!_changedEquation) {
        _changedEquation=[[Equation alloc] initWithFunction:self.equationToEdit.functionString variable:self.equationToEdit.variable];
        _changedEquation.type=self.equationToEdit.type;
        _changedEquation.graph=self.equationToEdit.graph;
        _changedEquation.table=self.equationToEdit.table;
        _changedEquation.color=self.equationToEdit.color;
        if (_changedEquation.type==EquationTypeParametric) {
            _changedEquation.functionYString=self.equationToEdit.functionYString;
        } else {
            _changedEquation.functionYString=@"";
        }
    }
    return _changedEquation;
}

- (unsigned int)indexOfType:(EquationType)type {
    for (int index=0; index<self.typeControl.numberOfSegments; index++) {
        EquationType typeForIndex = [self typeForTitle:[self.typeControl titleForSegmentAtIndex:index]];
        if (typeForIndex==type) {
            return index;
        }
    }
    NSLog(@"Unrecognized Type");
    return EquationTypeFunction;
}

- (void)viewWillAppear:(BOOL)animated {
    [self.variableButton setTitle:self.changedEquation.variable forState:UIControlStateNormal];
    self.equationTextView.text=self.changedEquation.functionString;
    self.typeControl.selectedSegmentIndex=[self indexOfType:self.changedEquation.type];
    self.parametricInputControl.hidden=self.changedEquation.type!=EquationTypeParametric;
    self.equationTextView.textColor=self.changedEquation.color;
    self.cursorIndex=self.equationTextView.text.length;
    [self blink];
    [super viewWillAppear:animated];
}

- (void)viewDidLoad
{
    [self loadButtons];
    [super viewDidLoad];
}

- (void)viewDidUnload
{
    [self setButtonScrollView:nil];
    [self setEquationTextView:nil];
    [self setTypeControl:nil];
    [self setVariableButton:nil];
    [self setParametricInputControl:nil];
    [super viewDidUnload];
    // Release any retained subviews of the main view.
}

- (EquationType)typeForTitle:(NSString *)title {
    if ([title equals:@"Y ="]) {
        return EquationTypeFunction;
    } else if ([title equals:[self.typeControl titleForSegmentAtIndex:1]]) {
        return EquationTypeParametric;
    } else if ([title equals:@"r ="]) {
        return EquationTypePolar;
    } else {
        NSLog(@"Unrecognized Type");
        return EquationTypeFunction;
    }
}

- (IBAction)typeChanged:(UISegmentedControl *)sender
{
    [self noBlinkingOrCursor];
    NSString *title = [sender titleForSegmentAtIndex:sender.selectedSegmentIndex];
    self.changedEquation.type=[self typeForTitle:title];
    self.changedEquation.variable=[Equation variableForType:self.changedEquation.type];
    self.equationTextView.text = [self.equationTextView.text stringByReplacingOccurrencesOfString:self.variableButton.titleLabel.text withString:self.changedEquation.variable];
    [self.variableButton setTitle:self.changedEquation.variable forState:UIControlStateNormal];
    if (self.parametricInputControl.hidden||!self.parametricInputControl.selectedSegmentIndex) {
        self.changedEquation.functionString=self.equationTextView.text;
    } else {
        self.changedEquation.functionYString=self.equationTextView.text;
    }
    self.parametricInputControl.hidden=self.changedEquation.type!=EquationTypeParametric;
    self.parametricInputControl.selectedSegmentIndex=0;
    self.equationTextView.text=self.changedEquation.functionString;
    
    self.cursorIndex=self.equationTextView.text.length;
    [self blink];
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    return (interfaceOrientation==UIInterfaceOrientationPortrait)||(interfaceOrientation==UIInterfaceOrientationPortraitUpsideDown);
}

- (IBAction)save:(id)sender {
    [self noBlinkingOrCursor];
    if (self.changedEquation.type==EquationTypeParametric&&self.parametricInputControl.selectedSegmentIndex) {
        self.changedEquation.functionYString=[self.equationTextView.text preRenderForCalculation];
    } else {
         self.changedEquation.functionString=[self.equationTextView.text preRenderForCalculation];
    }
    [self.delegate editEquationViewController:self changedEquation:self.equationToEdit toEquation:self.changedEquation];
}
@end
