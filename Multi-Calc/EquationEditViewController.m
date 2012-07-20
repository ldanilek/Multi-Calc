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

@interface EquationEditViewController () <UIActionSheetDelegate>
@property (weak, nonatomic) IBOutlet UISegmentedControl *parametricInputControl;
@property (weak, nonatomic) IBOutlet UISegmentedControl *implicitInputControl;

@property (strong, nonatomic) NSString *leftImplicit;
@property (strong, nonatomic) NSString *rightImplicit;
@property (strong, nonatomic) NSString *implicitRelationship;
@property BOOL hasAppeared;

@end

@implementation EquationEditViewController

- (void)actionSheetCancel:(UIActionSheet *)actionSheet {
    [self setText:self.implicitRelationship];
}

- (void)setImplicitRelationship:(NSString *)implicitRelationship {
    _implicitRelationship=implicitRelationship;
    [self.implicitInputControl setTitle:implicitRelationship forSegmentAtIndex:1];
}

- (void)actionSheet:(UIActionSheet *)actionSheet clickedButtonAtIndex:(NSInteger)buttonIndex {
    if ([actionSheet cancelButtonIndex]!=buttonIndex) {
        self.implicitRelationship=[actionSheet buttonTitleAtIndex:buttonIndex];
        [self setText:self.implicitRelationship];
        [self.implicitInputControl setTitle:self.implicitRelationship forSegmentAtIndex:1];
    }
    self.implicitInputControl.selectedSegmentIndex=1;
}

@synthesize leftImplicit=_leftImplicit;
@synthesize rightImplicit=_rightImplicit;
@synthesize implicitRelationship=_implicitRelationship;

- (NSString *)currentText {
    return [self.equationTextView.text deleteSubstring:@"|"];
}

- (void)setText:(NSString *)text {
    self.equationTextView.text=text;
    self.cursorIndex=text.length;
}

- (void)chooseRelationship {
    NSString *lessThan = [@"<" deleteFirst:self.implicitRelationship];
    NSString *greaterThan = [@">" deleteFirst:self.implicitRelationship];
    NSString *lessThanEqual = [@"≤" deleteFirst:self.implicitRelationship];
    NSString *greaterThanEqual = [@"≥" deleteFirst:self.implicitRelationship];
    NSMutableArray *otherButtons = [NSMutableArray arrayWithCapacity:4];
    void(^maybeAdd)(NSString *) = ^(NSString *relationship) {
        if (relationship.length) {
            [otherButtons addObject:relationship];
        }
    };
    maybeAdd(lessThan);
    maybeAdd(greaterThan);
    maybeAdd(lessThanEqual);
    maybeAdd(greaterThanEqual);
    UIActionSheet *actionSheet;
    if ([self.implicitRelationship equals:@"="]) {
        actionSheet=[[UIActionSheet alloc] initWithTitle:@"Choose Relationship" delegate:self cancelButtonTitle:nil destructiveButtonTitle:@"=" otherButtonTitles:@"<", @">", @"≤", @"≥", nil];
    } else {
        actionSheet = [[UIActionSheet alloc] initWithTitle:@"Choose Relationship" delegate:self cancelButtonTitle:self.implicitRelationship destructiveButtonTitle:@"=" otherButtonTitles:[otherButtons objectAtIndex:0], [otherButtons objectAtIndex:1], [otherButtons objectAtIndex:2], nil];
    }
    [actionSheet showFromTabBar:self.tabBarController.tabBar];
}

@synthesize oldImplicitValue;

- (IBAction)implicitValueChanged:(UISegmentedControl *)sender {
    switch (sender.selectedSegmentIndex) {
        case 0://left
            if (self.oldImplicitValue!=1) {
                self.rightImplicit=[self currentText];
            }
            [self setText:self.leftImplicit];
            break;
            
        case 1:
            if (self.oldImplicitValue) {//right
                self.rightImplicit=[self currentText];
            } else {
                self.leftImplicit=[self currentText];
            }
            [self setText:self.implicitRelationship];
            [self chooseRelationship];
            break;
            
        case 2:
            if (self.oldImplicitValue!=1) {
                self.leftImplicit=[self currentText];
            }
            [self setText:self.rightImplicit];
            break;
            
        default:
            NSLog(@"Outside of segmented controller bounds");
            break;
    }
    self.oldImplicitValue=sender.selectedSegmentIndex;
}

- (IBAction)parametricInputValueChanged:(UISegmentedControl *)sender {
    if (self.parametricInputControl.selectedSegmentIndex) {
        self.changedEquation.functionString=[self currentText];
        [self setText:self.changedEquation.functionYString];
    } else {
        self.changedEquation.functionYString=[self currentText];
        [self setText:self.changedEquation.functionString];
    }
}

#define CURSOR @"|"

@synthesize parametricInputControl = _parametricInputControl;
@synthesize implicitInputControl = _implicitInputControl;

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

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if ([segue.identifier isEqualToString:@"Pick Variable"]) {
        UINavigationController *destination = segue.destinationViewController;
        VariablePickerTableViewController *picker = (VariablePickerTableViewController *)destination.visibleViewController;
        picker.delegate=self;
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
        for (int n=0; n<3; n++) {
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

- (void)variablePicker:(VariablePickerTableViewController *)variablePicker pickedVariableOrConstant:(NSString *)variableOrConstant withValue:(NSString *)variableValue {
    [self addToDisplay:variableOrConstant];
    [self dismissModalViewControllerAnimated:YES];
}

@synthesize delegate=_delegate;

- (void)addToDisplay:(NSString *)text {
    if (self.implicitInputControl.selectedSegmentIndex!=1) {
        NSString *newText = [EquationEditViewController insertString:text intoString:self.equationTextView.text atIndex:self.cursorIndex];
        self.equationTextView.text=newText;
        self.cursorIndex+=text.length;
    }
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
    if (self.implicitInputControl.selectedSegmentIndex!=1) {
        [self noBlinkingOrCursor];
        NSString *text = [NSString stringWithString:self.equationTextView.text];
        if (text.length) {
            text=[text substringToIndex:text.length-1];
            self.cursorIndex--;
        }
        self.equationTextView.text=text;
        [self blink];
    }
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
    if (!self.hasAppeared) {
        [self.variableButton setTitle:self.changedEquation.variable forState:UIControlStateNormal];
        if (self.changedEquation.type==EquationTypeImplicit) {
            NSString *relationship = [self.changedEquation.functionString relationshipString];
            NSString *before = [self.changedEquation.functionString substringToIndex:[self.changedEquation.functionString rangeOfString:relationship].location];
            NSString *after = [self.changedEquation.functionString substringFromIndex:[self.changedEquation.functionString rangeOfString:relationship].location+1];
            self.leftImplicit=before;
            self.rightImplicit=after;
            self.implicitRelationship=relationship;
            [self setText:self.leftImplicit];
            [self makeVariableSmaller];
        } else {
            [self setText:self.changedEquation.functionString];
        }
        self.typeControl.selectedSegmentIndex=[self indexOfType:self.changedEquation.type];
        self.parametricInputControl.hidden=self.changedEquation.type!=EquationTypeParametric;
        self.implicitInputControl.hidden=self.changedEquation.type!=EquationTypeImplicit;
        self.equationTextView.textColor=self.changedEquation.color;
        self.cursorIndex=self.equationTextView.text.length;
        [self blink];
    }
    self.hasAppeared=YES;
    [super viewWillAppear:animated];
    [self.buttonScrollView scrollRectToVisible:CGRectMake(self.buttonScrollView.bounds.size.width, 0, self.buttonScrollView.bounds.size.width, self.buttonScrollView.bounds.size.height) animated:NO];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [self.buttonScrollView scrollRectToVisible:CGRectMake(0, 0, self.buttonScrollView.bounds.size.width, self.buttonScrollView.bounds.size.height) animated:YES];
}

- (void)viewDidLoad
{
    self.hasAppeared=NO;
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
    [self setImplicitInputControl:nil];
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
    } else if ([title equals:[self.typeControl titleForSegmentAtIndex:3]]) {
        return EquationTypeImplicit;
    } else {
        NSLog(@"Unrecognized Type");
        return EquationTypeFunction;
    }
}

- (void)makeVariableSmaller {
    self.variableButton.frame=CGRectMake(self.variableButton.frame.origin.x, self.variableButton.frame.origin.y, self.variableButton.frame.size.width/2.2, self.variableButton.frame.size.height);
}

- (void)makeVariableBigger {
    self.variableButton.frame=CGRectMake(self.variableButton.frame.origin.x, self.variableButton.frame.origin.y, self.variableButton.frame.size.width*2.2, self.variableButton.frame.size.height);
}

- (IBAction)typeChanged:(UISegmentedControl *)sender
{
    if ([@"=" equals:self.changedEquation.functionString]) {
        self.changedEquation.functionString=@"";
    }
    [self noBlinkingOrCursor];
    NSString *title = [sender titleForSegmentAtIndex:sender.selectedSegmentIndex];
    self.changedEquation.type=[self typeForTitle:title];
    self.changedEquation.variable=[Equation variableForType:self.changedEquation.type];
    self.equationTextView.text = [self.equationTextView.text stringByReplacingOccurrencesOfString:self.variableButton.titleLabel.text withString:self.changedEquation.variable];
    [self.variableButton setTitle:self.changedEquation.variable forState:UIControlStateNormal];
    if (self.parametricInputControl.hidden||!self.parametricInputControl.selectedSegmentIndex) {
        if (self.implicitInputControl.hidden) {
            self.changedEquation.functionString=self.equationTextView.text;
        } else {
            if (self.implicitInputControl.selectedSegmentIndex==0) {
                self.leftImplicit=self.equationTextView.text;
            } else if (self.implicitInputControl.selectedSegmentIndex==2) {
                self.rightImplicit=self.equationTextView.text;
            }
        }
    } else {
        self.changedEquation.functionYString=self.equationTextView.text;
    }
    if (!self.implicitInputControl.hidden) {
        [self makeVariableBigger];
    }
    self.parametricInputControl.hidden=self.changedEquation.type!=EquationTypeParametric;
    self.parametricInputControl.selectedSegmentIndex=0;
    self.implicitInputControl.hidden=self.changedEquation.type!=EquationTypeImplicit;
    self.implicitInputControl.selectedSegmentIndex=0;
    self.equationTextView.text=self.changedEquation.functionString;
    
    if (!self.implicitInputControl.hidden) {
        if (![self.changedEquation.functionString containsString:[self.changedEquation.functionString relationshipString]]) {
            self.changedEquation.functionString=@"=";
        }
        NSString *relationship = [self.changedEquation.functionString relationshipString];
        self.implicitRelationship=relationship;
        self.leftImplicit= [self.changedEquation.functionString substringToIndex:[self.changedEquation.functionString rangeOfString:relationship].location];
        [self setText:self.leftImplicit];
        self.rightImplicit=[self.changedEquation.functionString substringFromIndex:[self.changedEquation.functionString rangeOfString:relationship].location+1];
        [self makeVariableSmaller];
    }
    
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
    } else if (self.changedEquation.type==EquationTypeImplicit) {
        if (self.implicitInputControl.selectedSegmentIndex==0) {
            self.leftImplicit=[self currentText];
        } else if (self.implicitInputControl.selectedSegmentIndex==2) {
            self.rightImplicit=[self currentText];
        }
        self.changedEquation.functionString=[NSString stringWithFormat:@"%@%@%@",[self.leftImplicit preRenderForCalculation], self.implicitRelationship, [self.rightImplicit preRenderForCalculation]];
    } else {
        NSString *functionString = [[[self.equationTextView.text stringByReplacingOccurrencesOfString:THETA withString:@"`"] preRenderForCalculation] stringByReplacingOccurrencesOfString:@"`" withString:THETA];
         self.changedEquation.functionString=functionString;
    }
    [self.delegate editEquationViewController:self changedEquation:self.equationToEdit toEquation:self.changedEquation];
}
@end
