//
//  MatrixViewController.m
//  Multi-Calc
//
//  Created by Lee Danilek on 8/23/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "MatrixViewController.h"
#import "MatrixBrain.h"
#import "NSArray+Convenience.h"
#import "MatricesTableViewController.h"

@interface MatrixViewController () <UIAlertViewDelegate, UIActionSheetDelegate>

@property (strong, nonatomic) NSArray *possibleOperatorMatricesNames;
@property (nonatomic) BOOL adding;
@property (strong, nonatomic) UIPopoverController *popover;

@end

@implementation MatrixViewController

- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex {
    if (buttonIndex!=alertView.cancelButtonIndex) {
        NSString *input = [alertView textFieldAtIndex:0].text;
        [self.brain multiplyMatrix:self.matrixIndex byScalarInput:input];
        [self.navigationController popViewControllerAnimated:YES];
    }
}

- (BOOL)alertViewShouldEnableFirstOtherButton:(UIAlertView *)alertView {
    NSString *input = [alertView textFieldAtIndex:0].text;
    return input.length;
}

- (void)cancel {
    if (self.popover) {
        [self.popover dismissPopoverAnimated:YES];
    } else {
        [self dismissViewControllerAnimated:YES completion:^{
            
        }];
    }
}

- (unsigned int)matrixCount {
    return self.possibleOperatorMatricesNames.count;
}

- (NSString *)nameOfMatrixAtIndex:(unsigned int)index {
    return [self.possibleOperatorMatricesNames objectAtIndex:index];
}

- (void)matrixPicker:(UIViewController <MatrixPicker> *)picker pickedMatrixAtIndex:(unsigned int)index {
    [self cancel];
    if (self.adding) {//add
        [self.brain addMatrix:self.matrixIndex toPickedMatrix:index];
    } else {
        [self.brain multiplyMatrix:(unsigned int)self.matrixIndex byMatrix:(unsigned int)index];
    }
    
    [self.navigationController popViewControllerAnimated:YES];
}

#define SCROLL_VIEW_LANDSCAPE_HEIGHT 106
#define SCROLL_VIEW_PORTRAIT_HEIGHT 200

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    if (UIUserInterfaceIdiomPhone==UI_USER_INTERFACE_IDIOM()) {
        if (UIInterfaceOrientationIsLandscape(self.interfaceOrientation)) {
            if (self.scrollView.frame.size.height==SCROLL_VIEW_PORTRAIT_HEIGHT) {//still has height for vertical
                self.scrollView.frame=CGRectMake(self.scrollView.frame.origin.x, self.scrollView.frame.origin.y, self.scrollView.frame.size.width, SCROLL_VIEW_LANDSCAPE_HEIGHT);
            }
        } else {
            if (self.scrollView.frame.size.height==SCROLL_VIEW_LANDSCAPE_HEIGHT) {
                self.scrollView.frame=CGRectMake(self.scrollView.frame.origin.x, self.scrollView.frame.origin.y, self.scrollView.frame.size.width, SCROLL_VIEW_PORTRAIT_HEIGHT);
            }
        }
    }
    [self.scrollView flashScrollIndicators];
}

#define OPTION_INVERT @"Invert"
#define OPTION_SOLVE_AUGMENTED @"Solve as Augmented Matrix"
#define OPTION_COFACTOR @"Cofactor"
#define OPTION_ADJOINT @"Adjoint"
#define OPTION_TRANSPOSE @"Transpose"

- (IBAction)moreOptions:(UIButton *)sender {
    NSString *firstOption;
    NSString *secondOption;
    NSString *thirdOption;
    NSString *fourthOption;
    NSString *fifthOption;
    if ([self.brain canInvertMatrix:self.matrixIndex]) {
        firstOption=OPTION_INVERT;
    }
    if ([self.brain canSolveAugmentedMatrix:self.matrixIndex]) {
        if (!firstOption) {
            firstOption=OPTION_SOLVE_AUGMENTED;
        } else {
            secondOption=OPTION_SOLVE_AUGMENTED;
        }
    }
    if ([self.brain canCofactorMatrix:self.matrixIndex]) {
        if (!firstOption) {
            firstOption=OPTION_COFACTOR;
        } else if (!secondOption) {
            secondOption=OPTION_COFACTOR;
        } else {
            thirdOption=OPTION_COFACTOR;
        }
    }
    if ([self.brain canAdjointMatrix:self.matrixIndex]) {
        if (!firstOption) {
            firstOption=OPTION_ADJOINT;
        } else if (!secondOption) {
            secondOption=OPTION_ADJOINT;
        } else if (!thirdOption) {
            thirdOption=OPTION_ADJOINT;
        } else {
            fourthOption=OPTION_ADJOINT;
        }
    }
    if (!firstOption) {
        firstOption=OPTION_TRANSPOSE;
    } else if (!secondOption) {
        secondOption=OPTION_TRANSPOSE;
    } else if (!thirdOption) {
        thirdOption=OPTION_TRANSPOSE;
    } else if (!fourthOption) {
        fourthOption=OPTION_TRANSPOSE;
    } else {
        fifthOption=OPTION_TRANSPOSE;
    }
    
    UIActionSheet *optionsSheet = [[UIActionSheet alloc] initWithTitle:@"Matrix Options" delegate:self cancelButtonTitle:@"Cancel" destructiveButtonTitle:nil otherButtonTitles:firstOption, secondOption, thirdOption, fourthOption, fifthOption, nil];
    
    [optionsSheet showFromRect:sender.frame inView:self.view animated:YES];
}

- (void)scrollToBottom {
    //this is really hacky
}

- (void)actionSheet:(UIActionSheet *)actionSheet clickedButtonAtIndex:(NSInteger)buttonIndex {
    NSString *buttonTitle = [actionSheet buttonTitleAtIndex:buttonIndex];
    if ([buttonTitle isEqualToString:OPTION_TRANSPOSE]) {
        [self.brain transposeMatrix:self.matrixIndex];
    } else if ([buttonTitle isEqualToString:OPTION_ADJOINT]) {
        [self.brain adjointMatrix:self.matrixIndex];
    } else if ([buttonTitle isEqualToString:OPTION_COFACTOR]) {
        [self.brain cofactorMatrix:self.matrixIndex];
    } else if ([buttonTitle isEqualToString:OPTION_INVERT]) {
        [self.brain invertMatrix:self.matrixIndex];
    } else if ([buttonTitle isEqualToString:OPTION_SOLVE_AUGMENTED]) {
        [self.brain solveAugmentedMatrix:self.matrixIndex];
    }
    
    if (buttonIndex!=actionSheet.cancelButtonIndex) {
        for (id controller in [self.navigationController viewControllers]) {
            if ([controller respondsToSelector:@selector(scrollToBottom)]) {
                [controller scrollToBottom];
            }
        
        }
        
        [self.navigationController popViewControllerAnimated:YES];
        
    }

}

- (IBAction)multiply:(UIView *)sender {
    self.adding=NO;
    self.possibleOperatorMatricesNames=[self.brain matrixNamesForMultiplyingBy:self.matrixIndex];
    
    MatricesTableViewController <MatrixPicker> *picker = (MatricesTableViewController <MatrixPicker> *)[[MatricesTableViewController alloc] init];
    picker.dataSource=self;
    picker.title=@"Multiply by:";
    if (UIUserInterfaceIdiomPad==[[UIDevice currentDevice] userInterfaceIdiom]) {
        picker.contentSizeForViewInPopover=CGSizeMake(400, 500);
        UIPopoverController *popover = [[UIPopoverController alloc] initWithContentViewController:picker];
        [popover presentPopoverFromRect:sender.frame inView:self.view permittedArrowDirections:UIPopoverArrowDirectionAny animated:YES];
        self.popover=popover;
    } else {
        UINavigationController *navigation = [[UINavigationController alloc] initWithRootViewController:picker];
        [self presentViewController:navigation animated:YES completion:^{
            picker.navigationItem.rightBarButtonItem=nil;
            picker.navigationItem.leftBarButtonItem=[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemCancel target:self action:@selector(dismissModalViewControllerAnimated:)];
        }];
    }
}

- (IBAction)add:(UIView *)sender {
    self.adding=YES;
    self.possibleOperatorMatricesNames=[self.brain matrixNamesForAddingTo:self.matrixIndex];
    
    MatricesTableViewController <MatrixPicker> *picker = (MatricesTableViewController <MatrixPicker> *)[[MatricesTableViewController alloc] init];
    picker.dataSource=self;
    picker.title=@"Add Matrix:";
    if (UIUserInterfaceIdiomPad==[[UIDevice currentDevice] userInterfaceIdiom]) {
        picker.contentSizeForViewInPopover=CGSizeMake(400, 500);
        UIPopoverController *popover = [[UIPopoverController alloc] initWithContentViewController:picker];
        [popover presentPopoverFromRect:sender.frame inView:self.view permittedArrowDirections:UIPopoverArrowDirectionAny animated:YES];
        self.popover=popover;
    } else {
        UINavigationController *navigation = [[UINavigationController alloc] initWithRootViewController:picker];
        [self presentViewController:navigation animated:YES completion:^{
            picker.navigationItem.rightBarButtonItem=nil;
            picker.navigationItem.leftBarButtonItem=[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemCancel target:self action:@selector(dismissModalViewControllerAnimated:)];
        }];
    }
}

- (IBAction)scalarMultiply:(id)sender {
    self.adding=NO;
    UIAlertView *scalarQuestion = [[UIAlertView alloc] initWithTitle:@"Input Scalar:" message:nil delegate:self cancelButtonTitle:@"Cancel" otherButtonTitles:@"Enter", nil];
    scalarQuestion.alertViewStyle=UIAlertViewStylePlainTextInput;
    [scalarQuestion textFieldAtIndex:0].keyboardType=UIKeyboardTypeNumbersAndPunctuation;
    [scalarQuestion show];
}

- (void)appendColumn {
    self.columns++;
    
    for (int rowIndex=0; rowIndex<=self.rows; rowIndex++) {
        NSMutableArray *row = [self.textFieldRows objectAtIndex:rowIndex];
        UITextField *field = [self textFieldForRow:rowIndex+1 column:self.columns+1 extra:YES];
        [row addObject:field];
        [self.scrollView addSubview:field];
    }
    [self setScrollViewSize];
    [self resetBorders];
}

- (void)appendRow {
    NSMutableArray *newRow = [NSMutableArray array];
    self.rows++;
    for (int column=1; column<=self.columns+1; column++) {
        UITextField *field = [self textFieldForRow:self.rows+1 column:column extra:YES];
        [newRow addObject:field];
        [self.scrollView addSubview:field];
    }
    [self.textFieldRows addObject:newRow];
    [self setScrollViewSize];
    [self resetBorders];
}

- (void)textChanged:(NSNotification *)note {
    UITextField *field = [note object];
    unsigned int row = 0;//default values to check if field has been found
    unsigned int column = 0;
    for (NSMutableArray *rowArray in self.textFieldRows) {
        if ([rowArray containsObject:field]) {
            row = [self.textFieldRows indexOfObject:rowArray]+1;
            column = [rowArray indexOfObject:field]+1;
        }
    }
    //check if field has not been found
    if (!row||!column) {
        return;//text may have changed, but not in any text field I care about
    }
    if (row>self.rows) {
        [self appendRow];
    }
    if (column>self.columns) {
        [self appendColumn];
    }
    NSString *newText = field.text;
    [self.brain setInput:newText forRow:row column:column inMatrix:self.matrixIndex];
    [self updateMatrixInfo];
}

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        
        // Custom initialization
    }
    return self;
}

- (CGRect)frameForTextFieldAtRow:(unsigned int)row column:(unsigned int)column {
    int startingX = 10;
    int startingY = 10;
    int xChange = 100;
    int yChange = 40;
    int xSize = 90;
    int ySize = 30;
    int x = startingX + xChange*(column-1);
    int y = startingY + yChange*(row-1);
    CGRect frame = CGRectMake(x, y, xSize, ySize);
    return frame;
}

- (UITextField *)textFieldForRow:(unsigned int)row column:(unsigned int)column extra:(BOOL)extraField {
    CGRect frame = [self frameForTextFieldAtRow:row column:column];
    UITextField *field = [[UITextField alloc] initWithFrame:frame];
    field.delegate=self;
    field.borderStyle=UITextBorderStyleRoundedRect;
    field.backgroundColor=[UIColor whiteColor];
    field.keyboardType=UIKeyboardTypeNumbersAndPunctuation;
    field.returnKeyType=UIReturnKeyDone;
    field.textAlignment=NSTextAlignmentCenter;
    
    field.clearButtonMode=UITextFieldViewModeWhileEditing;
    
    field.placeholder=[NSString stringWithFormat:@"%d, %d", (int)row, (int)column];
    field.text = [self.brain outputForRow:row column:column inMatrix:self.matrixIndex];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(textChanged:) name:UITextFieldTextDidChangeNotification object:field];
    
    if (extraField) {
        field.alpha=.5;
    }
    
    return field;
}

- (NSMutableArray *)textFieldRows {
    if (!_textFieldRows) {
        NSMutableArray *rows = [NSMutableArray array];
        
        for (int rowIndex = 1; rowIndex <= [self.brain rowCountForMatrix:self.matrixIndex]+1; rowIndex++) {
            NSMutableArray *row = [NSMutableArray array];
            BOOL lastRow = rowIndex==([self.brain rowCountForMatrix:self.matrixIndex]+1);
            
            for (int columnIndex=1; columnIndex<=[self.brain columnCountForMatrix:self.matrixIndex]+1; columnIndex++) {
                BOOL lastColumn = columnIndex==([self.brain columnCountForMatrix:self.matrixIndex]+1);
                
                BOOL extra = lastColumn||lastRow;
                
                UITextField *field = [self textFieldForRow:rowIndex column:columnIndex extra:extra];
                [row addObject:field];
            }
            
            [rows addObject:row];
        }
        
        _textFieldRows=rows;
    }
    return _textFieldRows;
}

#define START_X 5
#define START_Y 5
#define SMALL_BORDER 15
#define BORDER_WIDTH 2

#define OFFSET 5

- (UIView *)topLeftBorder {
    UIView *topLeft = [[UIView alloc] initWithFrame:CGRectMake(START_X, START_Y, SMALL_BORDER, BORDER_WIDTH)];
    topLeft.backgroundColor=[UIColor blackColor];
    return topLeft;
}

- (int)endX {
    CGRect lastTextFieldFrame = [self frameForTextFieldAtRow:self.rows column:self.columns];
    return lastTextFieldFrame.origin.x + lastTextFieldFrame.size.width + OFFSET;
}

- (int)endY {
    CGRect lastTextFieldFrame = [self frameForTextFieldAtRow:self.rows column:self.columns];
    return lastTextFieldFrame.origin.y + lastTextFieldFrame.size.height + OFFSET;
}

- (UIView *)topRightBorder {
    UIView *topRight = [[UIView alloc] initWithFrame:CGRectMake([self endX]-SMALL_BORDER, START_Y, SMALL_BORDER, BORDER_WIDTH)];
    topRight.backgroundColor=[UIColor blackColor];
    return topRight;
}

- (UIView *)bottomLeftBorder {
    UIView *bottomLeft = [[UIView alloc] initWithFrame:CGRectMake(START_X, [self endY], SMALL_BORDER, BORDER_WIDTH)];
    bottomLeft.backgroundColor=[UIColor blackColor];
    return bottomLeft;
}

- (UIView *)bottomRightBorder {
    UIView *bottomRight = [[UIView alloc] initWithFrame:CGRectMake([self endX]-SMALL_BORDER, [self endY], SMALL_BORDER, BORDER_WIDTH)];
    bottomRight.backgroundColor=[UIColor blackColor];
    return bottomRight;
}

- (UIView *)leftBorder {
    UIView *left = [[UIView alloc] initWithFrame:CGRectMake(START_X, START_Y, BORDER_WIDTH, [self endY]-START_Y)];
    left.backgroundColor=[UIColor blackColor];
    return left;
}

- (UIView *)rightBorder {
    UIView *right = [[UIView alloc] initWithFrame:CGRectMake([self endX], START_Y, BORDER_WIDTH, [self endY]-START_Y+BORDER_WIDTH)];
    right.backgroundColor=[UIColor blackColor];
    return right;
}

- (void)updateMatrixInfo {
    self.determinantLabel.text=@"Determinant: ...";
    [[[NSOperationQueue alloc] init] addOperation:[NSBlockOperation blockOperationWithBlock:^{
        NSString *determinant = [self.brain determinantForMatrix:self.matrixIndex];
        [[NSOperationQueue mainQueue] addOperation:[NSBlockOperation blockOperationWithBlock:^{
            if (!determinant) {
                self.determinantLabel.text=@"No Determinant";
            } else {
                self.determinantLabel.text=[@"Determinant: " stringByAppendingString:determinant];
            }
        }]];
        
    }]];
    
}

- (IBAction)deleteRowOrColumn:(UIButton *)sender {
    if ([self.columnDeleteButtons containsObject:sender]) {
        if (self.columnDeleteButtons.count>1) {
            int index = [self.columnDeleteButtons indexOfObject:sender];
            [self.brain removeMatrix:self.matrixIndex column:index+1];
        }
        
    } else if ([self.rowDeleteButtons containsObject:sender]) {
        if (self.rowDeleteButtons.count>1) {
            int index = [self.rowDeleteButtons indexOfObject:sender];
            [self.brain removeMatrix:self.matrixIndex row:index+1];
        }
        
    }
    [self reloadAllMatrixValue];
}

- (void)reloadAllMatrixValue {
    [[self.scrollView.subviews copy] performOnObjects:^(UIView *subview) {
        if ([subview isKindOfClass:[[self.columnDeleteButtons lastObject] class]]) {
            [subview removeFromSuperview];
        } else if (subview.frame.size.width==BORDER_WIDTH) {
            [subview removeFromSuperview];
        } else if (subview.frame.size.height==BORDER_WIDTH) {
            [subview removeFromSuperview];
        } else if ([subview isKindOfClass:[[[self.textFieldRows lastObject] lastObject] class]]) {
            [subview removeFromSuperview];
        }
    }];
    self.textFieldRows=nil;
    self.rowDeleteButtons=nil;
    self.columnDeleteButtons=nil;
    
    self.rows=[self.brain rowCountForMatrix:self.matrixIndex];
    self.columns=[self.brain columnCountForMatrix:self.matrixIndex];
    
    self.title=[self.brain nameOfMatrix:self.matrixIndex];
    
    for (NSMutableArray *row in self.textFieldRows) {
        for (UITextField *field in row) {
            [self.scrollView addSubview:field];
        }
    }
    
    [self resetBorders];
    [self updateMatrixInfo];
    
    [self setScrollViewSize];
}

- (UIButton *)deleteButtonWithCenter:(CGPoint)center {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
    [button setImage:[UIImage imageNamed:@"DeleteButton.png"] forState:UIControlStateNormal];
    button.bounds=CGRectMake(0, 0, 30, 30);
    button.center=center;
    button.opaque=YES;
    [button addTarget:self action:@selector(deleteRowOrColumn:) forControlEvents:UIControlEventTouchUpInside];
    return button;
}

- (NSArray *)columnDeleteButtons {
    if (!_columnDeleteButtons) {
        NSMutableArray *mutableButtons = [NSMutableArray array];
        
        for (int column=1; column<=self.columns; column++) {
            UITextField *field = [self textFieldForRow:self.rows column:column extra:NO];
            CGPoint center = field.center;
            center.y+=70;
            UIView *button = [self deleteButtonWithCenter:center];
            button.hidden=(self.columns<=1);
            [mutableButtons addObject:button];
        }
        
        _columnDeleteButtons = [mutableButtons copy];
    }
    return _columnDeleteButtons;
}

- (NSArray *)rowDeleteButtons {
    if (!_rowDeleteButtons) {
        NSMutableArray *mutableButtons = [NSMutableArray array];
        
        for (int row=1; row<=self.rows; row++) {
            UITextField *field = [self textFieldForRow:row column:self.columns extra:NO];
            CGPoint center = field.center;
            center.x+=160;
            UIView *button = [self deleteButtonWithCenter:center];
            button.hidden=(self.rows<=1);
            [mutableButtons addObject:button];
        }
        
        _rowDeleteButtons = [mutableButtons copy];
    }
    return _rowDeleteButtons;
}

- (void)setScrollViewSize {
    CGRect rightFrame = [[self.rowDeleteButtons lastObject] frame];
    double right = rightFrame.origin.x+rightFrame.size.width;
    
    CGRect bottomFrame = [[self.columnDeleteButtons lastObject] frame];
    double bottom = bottomFrame.origin.y+bottomFrame.size.height;
    
    self.scrollView.contentSize=CGSizeMake(right, bottom);
    [self.scrollView flashScrollIndicators];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
}

- (void)viewDidLoad
{
    [self reloadAllMatrixValue];
    
    [super viewDidLoad];
	// Do any additional setup after loading the view.
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (unsigned int)rows {
    if (!_rows) {
        _rows=[self.brain rowCountForMatrix:self.matrixIndex];
    }
    return _rows;
}

- (unsigned int)columns {
    if (!_columns) {
        _columns=[self.brain columnCountForMatrix:self.matrixIndex];
    }
    return _columns;
}

- (void)resetBorders {
    [[self.scrollView.subviews filter:^BOOL(UIView *view) {
        return ((view.frame.size.height==BORDER_WIDTH)||(view.frame.size.width==BORDER_WIDTH)||[view isMemberOfClass:[UIButton class]]);//just a view
    }] makeObjectsPerformSelector:@selector(removeFromSuperview)];
    self.columnDeleteButtons=nil;
    self.rowDeleteButtons=nil;
    [self.scrollView addSubview:self.topLeftBorder];
    [self.scrollView addSubview:self.topRightBorder];
    [self.scrollView addSubview:self.bottomLeftBorder];
    [self.scrollView addSubview:self.bottomRightBorder];
    
    for (UIView *deleteColumn in self.columnDeleteButtons) {
        [self.scrollView addSubview:deleteColumn];
    }
    for (UIView *deleteRows in self.rowDeleteButtons) {
        [self.scrollView addSubview:deleteRows];
    }
    
    [self setScrollViewSize];
    
    [self.scrollView addSubview:self.leftBorder];
    [self.scrollView addSubview:self.rightBorder];
    
    CGRect border = CGRectMake(0, 0, self.rightBorder.frame.origin.x+self.rightBorder.frame.size.width, self.rightBorder.frame.origin.y+self.rightBorder.frame.size.height);
    
    NSArray *fieldsWhichShouldBeOpaque = [self.scrollView.subviews filter:^BOOL(UIView *view) {
        return [view isMemberOfClass:[UITextField class]]&&CGRectIntersectsRect(border, view.frame);
    }];
    for (UITextField *field in fieldsWhichShouldBeOpaque) {
        field.alpha=1;
        if (!field.text.length) {
            field.text=@"0";
        }
    }
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [textField resignFirstResponder];
    return YES;
}

- (BOOL)textFieldShouldBeginEditing:(UITextField *)textField {
    if ([textField.text isEqualToString:@"0"]) {
        textField.text=[NSString string];
    }
    return YES;
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    return YES;
}
- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskAll;
}

- (BOOL)shouldAutorotate {
    return YES;
}

@end
