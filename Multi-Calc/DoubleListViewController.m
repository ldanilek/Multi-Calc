//
//  DoubleListViewController.m
//  Multi-Calc
//
//  Created by Lee Danilek on 4/26/14.
//  Copyright (c) 2014 Ship Shape. All rights reserved.
//

#import "DoubleListViewController.h"
#import "UIView+Drawing.h"

@interface DoubleListViewController () <UITextFieldDelegate>

@property (weak, nonatomic) IBOutlet UIScrollView *outputScrollView;

@end

@implementation DoubleListViewController
static NSString *placeholderForIndex(int index) {
    NSString *number = [NSString stringWithFormat:@"%d", index+1];
    NSString *placeholder;
    if ([number hasSuffix:@"1"]&&![number hasSuffix:@"11"]) {
        placeholder = [number stringByAppendingString:@"st"];
    } else if ([number hasSuffix:@"2"]&&![number hasSuffix:@"12"]) {
        placeholder = [number stringByAppendingString:@"nd"];
    } else if ([number hasSuffix:@"3"]&&![number hasSuffix:@"13"]) {
        placeholder = [number stringByAppendingString:@"rd"];
    } else {
        placeholder = [number stringByAppendingString:@"th"];
    }
    return placeholder;
}

#define ALPHA .5

- (void)appendValue {
    for (UITextField *field in self.textFields) {
        field.alpha=1;
        field.returnKeyType=UIReturnKeyNext;
        if ([field isFirstResponder]) {
            BOOL isZero = [field.text isEqualToString:@"0"];
            [field resignFirstResponder];
            [field becomeFirstResponder];
            if (isZero) [field setText:@"0"];
        }
        field.hidden=NO;
    }
    for (UITextField *field in self.textFields2) {
        field.alpha=1;
        field.returnKeyType=UIReturnKeyNext;
        if ([field isFirstResponder]) {
            BOOL isZero = [field.text isEqualToString:@"0"];
            [field resignFirstResponder];
            [field becomeFirstResponder];
            if (isZero) [field setText:@"0"];
        }
        field.hidden=NO;
    }
    for (UIButton *deleteButton in self.deleteButtons) {
        deleteButton.hidden=NO;
    }
    [self.brain newValueForList:self.listIndex];
    NSUInteger n = [self.brain listLengthAtIndex:self.listIndex];
    CGRect frame = [self frameForFieldAtIndex:n];
    UITextField *newField = [self fieldWithFrame:frame second:NO];
    newField.placeholder=placeholderForIndex(n);
    
    UITextField *newField2 = [self fieldWithFrame:frame second:YES];
    newField2.center=CGPointMake(newField2.center.x+100, newField2.center.y);
    newField2.placeholder=placeholderForIndex(n);
    
    int deleteIndex = [self.brain listLengthAtIndex:self.listIndex]-1;
    UIButton *button = [self deleteButtonAtIndex:deleteIndex];
    self.deleteButtons=[self.deleteButtons arrayByAddingObject:button];
    [self.scrollView addSubview:button];
    newField.alpha=ALPHA;
    newField.returnKeyType=UIReturnKeyDone;
    newField2.alpha=ALPHA;
    newField2.returnKeyType=UIReturnKeyDone;
    
    self.textFields=[self.textFields arrayByAddingObject:newField];
    self.textFields2=[self.textFields2 arrayByAddingObject:newField2];
    [self.scrollView addSubview:newField];
    [self.scrollView addSubview:newField2];
    [self updateInfo];
    
    self.title=[self.brain listDisplayAtIndex:self.listIndex];
}

- (UITextField *)fieldWithFrame:(CGRect)frame second:(BOOL)second {
    UITextField *newField = [[UITextField alloc] initWithFrame:frame];
    newField.borderStyle=UITextBorderStyleRoundedRect;
    
    self.scrollView.contentSize=CGSizeMake(self.scrollView.contentSize.width, frame.origin.y+frame.size.height);
    
    [[NSNotificationCenter defaultCenter] addObserverForName:UITextFieldTextDidChangeNotification object:newField queue:[[NSOperationQueue alloc] init] usingBlock:^(NSNotification *note) {
        [[NSOperationQueue mainQueue] addOperationWithBlock:^{
            UITextField *changedField = note.object;
            NSString *newText = changedField.text;
            
            int index = [self.textFields indexOfObject:changedField];
            if (second) {
                index = [self.textFields2 indexOfObject:changedField];
                if (index==self.textFields2.count-1) {
                    [self appendValue];
                    [self.textFields[index] setText:@"0"];
                }
            } else {
                if (index==self.textFields.count-1) {
                    [self appendValue];
                    [self.textFields2[index] setText:@"0"];
                }
            }
            
            if (second) [self.brain input2:newText atIndex:index inList:self.listIndex];
            else [self.brain input:newText atIndex:index inList:self.listIndex];
            
            [self updateInfo];
        }];
    }];
    
    newField.keyboardType=UIKeyboardTypeNumbersAndPunctuation;
    newField.delegate=self;
    newField.clearButtonMode=UITextFieldViewModeWhileEditing;
    newField.returnKeyType=UIReturnKeyNext;
    
    return newField;
}

- (void)textFieldDidBeginEditing:(UITextField *)textField {
    
}

- (CGRect)frameForFieldAtIndex:(unsigned int)index {
    int startingX = 10;
    int startingY = 10;
    int yChange = 35;
    int xSize = 90;
    int ySize = 30;
    int x = startingX;
    int y = startingY + yChange*index;
    CGRect frame = CGRectMake(x, y, xSize, ySize);
    return frame;
}

- (BOOL)textFieldShouldBeginEditing:(UITextField *)textField {
    if ([textField.text isEqualToString:@"0"]) {
        textField.text=[NSString string];
    }
    return YES;
}

- (void)deleteValue:(UIButton *)deleteButton {
    int index = [self.deleteButtons indexOfObject:deleteButton];
    [self.brain deleteIndex:index inList:self.listIndex];
    [self reloadScrollView];
    [self updateInfo];
    
    self.title=[self.brain listDisplayAtIndex:self.listIndex];
}

- (NSArray *)deleteButtons {
    if (!_deleteButtons) {
        NSMutableArray *buttons = [NSMutableArray array];
        for (int n=0; n<[self.brain listLengthAtIndex:self.listIndex]; n++) {
            UIButton *button = [self deleteButtonAtIndex:n];
            [buttons addObject:button];
        }
        if (buttons.count<=1) {
            for (UIButton *button in buttons) {
                button.hidden=YES;
            }
        }
        _deleteButtons=[buttons copy];
    }
    return _deleteButtons;
}

- (void)reloadScrollView {
    for (UIView *view in [self.scrollView.subviews copy]) {
        if ([view isKindOfClass:[UITextField class]]||[view isKindOfClass:[UIButton class]]) {
            [view removeFromSuperview];
        }
    }
    self.deleteButtons=nil;
    self.textFields=nil;
    self.textFields2=nil;
    
    for (UITextField *field in self.textFields) {
        [self.scrollView addSubview:field];
    }
    for (UITextField *field in self.textFields2) {
        [self.scrollView addSubview:field];
    }
    for (UIButton *button in self.deleteButtons) {
        [self.scrollView addSubview:button];
    }
}

- (UIButton *)deleteButtonAtIndex:(unsigned int)index {
    UIView *view = [[UIView alloc] initWithFrame:[self frameForFieldAtIndex:index]];
    CGPoint center = view.center;
    center.x+=163;
    return [self deleteButtonWithCenter:center];
}

- (UIButton *)deleteButtonWithCenter:(CGPoint)center {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
    [button setImage:[UIImage imageNamed:@"DeleteButton.png"] forState:UIControlStateNormal];
    button.bounds=CGRectMake(0, 0, 25, 25);
    button.center=center;
    self.scrollView.contentSize=CGSizeMake(button.frame.origin.x+button.frame.size.width, self.scrollView.contentSize.height);
    CGRect scrollViewFrame = self.scrollView.frame;
    scrollViewFrame.size.width = self.scrollView.contentSize.width*1.1;
    self.scrollView.frame=scrollViewFrame;
    button.opaque=YES;
    [button addTarget:self action:@selector(deleteValue:) forControlEvents:UIControlEventTouchUpInside];
    return button;
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    int index = [self.textFields indexOfObject:textField];
    BOOL second = index>[self.brain listLengthAtIndex:self.listIndex];
    if (second) {
        index = [self.textFields2 indexOfObject:textField];
    }
    if (second && textField.text.length) {
        [[self.textFields2 objectAtIndex:index+1] becomeFirstResponder];
    } else if (textField.text.length) {
        [[self.textFields objectAtIndex:index+1] becomeFirstResponder];
    } else {
        [textField resignFirstResponder];
    }
    return YES;
}

- (NSArray *)textFields {
    if (!_textFields) {
        
        NSMutableArray *fields = [NSMutableArray array];
        for (int n=0; n<=[self.brain listLengthAtIndex:self.listIndex]; n++) {
            UITextField *field = [self fieldWithFrame:[self frameForFieldAtIndex:n] second:NO];
            field.placeholder=placeholderForIndex(n);
            if (n==[self.brain listLengthAtIndex:self.listIndex]) {
                field.alpha=ALPHA;
                field.returnKeyType=UIReturnKeyDone;
            } else {
                field.text=[self.brain outputForIndex:n inList:self.listIndex];
            }
            
            [fields addObject:field];
        }
        _textFields=[fields copy];
    }
    return _textFields;
}

- (NSArray *)textFields2 {
    if (!_textFields2) {
        
        NSMutableArray *fields = [NSMutableArray array];
        for (int n=0; n<=[self.brain listLengthAtIndex:self.listIndex]; n++) {
            UITextField *field = [self fieldWithFrame:[self frameForFieldAtIndex:n] second:YES];
            field.center=CGPointMake(field.center.x+100, field.center.y);
            field.placeholder=placeholderForIndex(n);
            if (n==[self.brain listLengthAtIndex:self.listIndex]) {
                field.alpha=ALPHA;
                field.returnKeyType=UIReturnKeyDone;
            } else {
                field.text=[self.brain output2ForIndex:n inList:self.listIndex];
            }
            
            [fields addObject:field];
        }
        _textFields2=[fields copy];
    }
    return _textFields2;
}

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (void)updateInfo {
    [[[NSOperationQueue alloc] init] addOperationWithBlock:^{
        NSString *correlation = [NSString stringWithFormat:@"Correl: %@", [self.brain correlationForList:self.listIndex]];
        NSString *slope = [NSString stringWithFormat:@"Slope: %@", [self.brain slopeForList:self.listIndex]];
        NSString *intercept = [NSString stringWithFormat:@"Intercept: %@", [self.brain interceptForList:self.listIndex]];
        NSString *chiSquareGOF = [NSString stringWithFormat:@"X2 GOF: %@", [self.brain chiSquaredGOFForList:self.listIndex]];
        NSString *probGOF = [NSString stringWithFormat:@"P(GOF): %@", [self.brain probGOFForList:self.listIndex]];
        [[NSOperationQueue mainQueue] addOperationWithBlock:^{
            self.correlationLabel.text=correlation;
            self.slopeLabel.text=slope;
            self.interceptLabel.text=intercept;
            self.chiSquareGOFLabel.text=chiSquareGOF;
            self.probGOFLabel.text=probGOF;
        }];
    }];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [self.scrollView flashScrollIndicators];
    
    self.outputScrollView.contentSize=[self.probGOFLabel bottomRight];
    [self.outputScrollView flashScrollIndicators];
}

#define PORTRAIT_HEIGHTS 200
#define LANDSCAPE_HEIGHTS 106

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    if (UIUserInterfaceIdiomPhone==UI_USER_INTERFACE_IDIOM()) {//phone layout bug
        if (UIInterfaceOrientationIsLandscape(self.interfaceOrientation)) {
            if (self.scrollView.frame.size.height==PORTRAIT_HEIGHTS) { // landscape, but still portrait height
                [self.scrollView setSize:CGSizeMake(self.scrollView.frame.size.width, LANDSCAPE_HEIGHTS)];
                [self.outputScrollView setSize:CGSizeMake(self.outputScrollView.frame.size.width, LANDSCAPE_HEIGHTS)];
            }
        } else {
            if (self.scrollView.frame.size.height==LANDSCAPE_HEIGHTS) {
                [self.scrollView setSize:CGSizeMake(self.scrollView.frame.size.width, PORTRAIT_HEIGHTS)];
                [self.outputScrollView setSize:CGSizeMake(self.outputScrollView.frame.size.width, PORTRAIT_HEIGHTS)];
            }
        }
    }
    [self.scrollView flashScrollIndicators];
    [self.outputScrollView flashScrollIndicators];
}

- (void)viewDidLoad
{
    [self updateInfo];
    self.title=[self.brain listDisplayAtIndex:self.listIndex];
    [super viewDidLoad];
    [self reloadScrollView];
	// Do any additional setup after loading the view.
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    return YES;
}

- (void)viewDidUnload {
    [self setOutputScrollView:nil];
    [super viewDidUnload];
}
@end
