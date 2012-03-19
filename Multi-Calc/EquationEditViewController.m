//
//  EquationEditViewController.m
//  Multi-Calc
//
//  Created by Lee Danilek on 3/18/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "EquationEditViewController.h"
#import "CalculatorButtonsView.h"

@interface EquationEditViewController ()

@end

@implementation EquationEditViewController

@synthesize buttonViews=_buttonViews;
@synthesize buttonScrollView = _buttonScrollView;
@synthesize equationTextView = _equationTextView;
@synthesize typeControl = _typeControl;

@synthesize equationToEdit=_equationToEdit;

@synthesize firstOperationLayoutShowing=_firstOperationLayoutShowing;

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

@synthesize delegate=_delegate;

- (void)addToDisplay:(NSString *)text {
    self.equationTextView.text=[self.equationTextView.text stringByAppendingString:text];
}

- (void)deleteCharacter {
    NSString *text = [NSString stringWithString:self.equationTextView.text];
    if (text.length) {
        text=[text substringToIndex:text.length-1];
    }
    self.equationTextView.text=text;
}

- (IBAction)operationPressed:(UIButton *)sender {
    NSString *text = sender.titleLabel.text;
    if ([[CalculatorButtonsView operationsWithParenthesisValue] containsObject:text]) {
        [self addToDisplay:[text stringByAppendingString:@"("]];
    } else if ([text equals:@"Delete"]) {
        [self deleteCharacter];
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
    }
    return _changedEquation;
}

- (void)viewWillAppear:(BOOL)animated {
    self.equationTextView.text=self.changedEquation.functionString;
    self.typeControl.selectedSegmentIndex=0;
    //self.yEqualsLabel.text = [[Equation dependentVariableForType:self.changedEquation.type] stringByAppendingString:@" ="];
    [super viewWillAppear:animated];
}

- (void)viewDidLoad
{
    self.firstOperationLayoutShowing=YES;
    [self loadButtons];
    [super viewDidLoad];
	// Do any additional setup after loading the view.
}

- (void)viewDidUnload
{
    [self setButtonScrollView:nil];
    [self setEquationTextView:nil];
    [self setTypeControl:nil];
    [super viewDidUnload];
    // Release any retained subviews of the main view.
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    return YES;
}

- (IBAction)save:(id)sender {
    self.changedEquation.functionString=self.equationTextView.text;
    [self.delegate editEquationViewController:self changedEquation:self.equationToEdit toEquation:self.changedEquation];
}
@end
