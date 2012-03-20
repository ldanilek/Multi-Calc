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
@property (weak, nonatomic) IBOutlet UISegmentedControl *parametricInputControl;

@end

@implementation EquationEditViewController

- (IBAction)parametricInputValueChanged:(UISegmentedControl *)sender {
    if (self.parametricInputControl.selectedSegmentIndex) {
        self.changedEquation.functionString=self.equationTextView.text;
        self.equationTextView.text=self.changedEquation.functionYString;
    } else {
        self.changedEquation.functionYString=self.equationTextView.text;
        self.equationTextView.text=self.changedEquation.functionString;
    }
}

@synthesize parametricInputControl = _parametricInputControl;

@synthesize buttonViews=_buttonViews;
@synthesize buttonScrollView = _buttonScrollView;
@synthesize equationTextView = _equationTextView;
@synthesize typeControl = _typeControl;
@synthesize variableButton = _variableButton;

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
        self.buttonScrollView.contentSize = CGSizeMake(self.buttonScrollView.bounds.size.width*4, self.buttonScrollView.bounds.size.height/2);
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

- (void)clear {
    self.equationTextView.text=@"";
}

- (void)deleteCharacter {
    NSString *text = [NSString stringWithString:self.equationTextView.text];
    if (text.length) {
        text=[text substringToIndex:text.length-1];
    }
    self.equationTextView.text=text;
}

- (void)setFirstOperationLayoutShowing:(BOOL)firstOperationLayoutShowing {
    _firstOperationLayoutShowing=firstOperationLayoutShowing;
    [self loadButtons];
}

- (IBAction)operationPressed:(UIButton *)sender {
    NSString *text = sender.titleLabel.text;
    if ([[CalculatorButtonsView operationsWithParenthesisValue] containsObject:text]) {
        [self addToDisplay:[text stringByAppendingString:@"("]];
    } else if ([text equals:@"Delete"]) {
        [self deleteCharacter];
    } else if ([text equals:@"Clear"]) {
        [self clear];
    } else if ([text equals:@"2nd"]) {
        [sender setTitle:@"1st" forState:UIControlStateNormal];
        self.firstOperationLayoutShowing=NO;
    } else if ([text equals:@"1st"]) {
        [sender setTitle:@"2nd" forState:UIControlStateNormal];
        self.firstOperationLayoutShowing=YES;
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
    [super viewWillAppear:animated];
}

- (void)viewDidLoad
{
    self.firstOperationLayoutShowing=YES;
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
    NSString *title = [sender titleForSegmentAtIndex:sender.selectedSegmentIndex];
    self.changedEquation.type=[self typeForTitle:title];
    self.changedEquation.variable=[Equation variableForType:self.changedEquation.type];
    self.equationTextView.text = [self.equationTextView.text stringByReplacingOccurrencesOfString:self.variableButton.titleLabel.text withString:self.changedEquation.variable];
    [self.variableButton setTitle:self.changedEquation.variable forState:UIControlStateNormal];
    self.parametricInputControl.hidden=self.changedEquation.type!=EquationTypeParametric;
    if (!self.parametricInputControl.hidden) {
        if (!self.changedEquation.functionYString) {
            self.changedEquation.functionYString=@"";
        }
        if (self.parametricInputControl.selectedSegmentIndex) {
            self.equationTextView.text=self.changedEquation.functionYString;
        } else {
            self.equationTextView.text=self.changedEquation.functionString;
        }
    }
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    return (interfaceOrientation==UIInterfaceOrientationPortrait)||(interfaceOrientation==UIInterfaceOrientationPortraitUpsideDown);
}

- (IBAction)save:(id)sender {
    if (self.changedEquation.type==EquationTypeParametric&&self.parametricInputControl.selectedSegmentIndex) {
        self.changedEquation.functionYString=self.equationTextView.text;
    } else {
         self.changedEquation.functionString=self.equationTextView.text;
    }
    [self.delegate editEquationViewController:self changedEquation:self.equationToEdit toEquation:self.changedEquation];
}
@end
