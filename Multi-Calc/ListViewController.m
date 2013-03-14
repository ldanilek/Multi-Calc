//
//  ListViewController.m
//  Multi-Calc
//
//  Created by Lee Danilek on 8/31/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "ListViewController.h"
#import "ListBrain.h"
#import "UIView+Drawing.h"

@interface ListViewController () <UITextFieldDelegate>

@property (weak, nonatomic) IBOutlet UIScrollView *outputScrollView;

@end

@implementation ListViewController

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
    for (UIButton *deleteButton in self.deleteButtons) {
        deleteButton.hidden=NO;
    }
    [self.brain newValueForList:self.listIndex];
    NSUInteger n = [self.brain listLengthAtIndex:self.listIndex];
    CGRect frame = [self frameForFieldAtIndex:n];
    UITextField *newField = [self fieldWithFrame:frame];
    newField.placeholder=placeholderForIndex(n);
    int deleteIndex = [self.brain listLengthAtIndex:self.listIndex]-1;
    UIButton *button = [self deleteButtonAtIndex:deleteIndex];
    self.deleteButtons=[self.deleteButtons arrayByAddingObject:button];
    [self.scrollView addSubview:button];
    newField.alpha=ALPHA;
    newField.returnKeyType=UIReturnKeyDone;
    
    self.textFields=[self.textFields arrayByAddingObject:newField];
    [self.scrollView addSubview:newField];
    [self updateInfo];
    
    self.title=[self.brain listDisplayAtIndex:self.listIndex];
}

- (UITextField *)fieldWithFrame:(CGRect)frame {
    UITextField *newField = [[UITextField alloc] initWithFrame:frame];
    newField.borderStyle=UITextBorderStyleRoundedRect;
    
    self.scrollView.contentSize=CGSizeMake(self.scrollView.bounds.size.width, frame.origin.y+frame.size.height);
    
    [[NSNotificationCenter defaultCenter] addObserverForName:UITextFieldTextDidChangeNotification object:newField queue:[[NSOperationQueue alloc] init] usingBlock:^(NSNotification *note) {
        [[NSOperationQueue mainQueue] addOperationWithBlock:^{
            UITextField *changedField = note.object;
            NSString *newText = changedField.text;
            
            int index = [self.textFields indexOfObject:changedField];
            if (index==self.textFields.count-1) {
                [self appendValue];
            }
            [self.brain input:newText atIndex:index inList:self.listIndex];
            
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
    
    for (UITextField *field in self.textFields) {
        [self.scrollView addSubview:field];
    }
    for (UIButton *button in self.deleteButtons) {
        [self.scrollView addSubview:button];
    }
}

- (UIButton *)deleteButtonAtIndex:(unsigned int)index {
    UIView *view = [[UIView alloc] initWithFrame:[self frameForFieldAtIndex:index]];
    CGPoint center = view.center;
    center.x+=63;
    return [self deleteButtonWithCenter:center];
}

- (UIButton *)deleteButtonWithCenter:(CGPoint)center {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
    [button setImage:[UIImage imageNamed:@"DeleteButton.png"] forState:UIControlStateNormal];
    button.bounds=CGRectMake(0, 0, 25, 25);
    button.center=center;
    button.opaque=YES;
    [button addTarget:self action:@selector(deleteValue:) forControlEvents:UIControlEventTouchUpInside];
    return button;
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    int index = [self.textFields indexOfObject:textField];
    if (textField.text.length) {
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
            UITextField *field = [self fieldWithFrame:[self frameForFieldAtIndex:n]];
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
        NSString *median = [NSString stringWithFormat:@"Median: %@", [self.brain medianForList:self.listIndex]];
        NSString *mode = [NSString stringWithFormat:@"Mode: %@", [self.brain modeForList:self.listIndex]];
        NSString *arithmeticMean = [NSString stringWithFormat:@"Mean: %@", [self.brain arithmeticMeanForList:self.listIndex]];
        NSString *geometricMean = [NSString stringWithFormat:@"Geometric Mean: %@", [self.brain geometricMeanForList:self.listIndex]];
        NSString *harmonicMean = [NSString stringWithFormat:@"Harmonic Mean: %@", [self.brain harmonicMeanForList:self.listIndex]];
        NSString *sum = [NSString stringWithFormat:@"Sum: %@", [self.brain sumForList:self.listIndex]];
        NSString *pop = [NSString stringWithFormat:@"Population SD: %@", [self.brain populationStandardDeviationForList:self.listIndex]];
        NSString *sample = [NSString stringWithFormat:@"Sample SD: %@", [self.brain sampleStandardDeviationForList:self.listIndex]];
        [[NSOperationQueue mainQueue] addOperationWithBlock:^{
            self.medianLabel.text=median;
            self.modeLabel.text=mode;
            self.arithmeticMeanLabel.text=arithmeticMean;
            self.geometricMeanLabel.text=geometricMean;
            self.popStandardDeviationLabel.text=pop;
            self.sampleStandardDeviationLabel.text=sample;
            self.harmonicMeanLabel.text=harmonicMean;
            self.sumLabel.text=sum;
        }];
    }];
    
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [self.scrollView flashScrollIndicators];
    
    self.outputScrollView.contentSize=[self.sampleStandardDeviationLabel bottomRight];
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
