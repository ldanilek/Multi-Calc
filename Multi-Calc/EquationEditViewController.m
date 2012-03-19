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
@synthesize yEqualsLabel = _yEqualsLabel;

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

- (void)operationPressed:(id)sender {
    
}

- (void)digitPressed:(id)sender {
    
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
    self.yEqualsLabel.text = [[Equation dependentVariableForType:self.changedEquation.type] stringByAppendingString:@" ="];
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
    [self setYEqualsLabel:nil];
    [super viewDidUnload];
    // Release any retained subviews of the main view.
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    return YES;
}

@end
