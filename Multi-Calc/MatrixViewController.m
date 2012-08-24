//
//  MatrixViewController.m
//  Multi-Calc
//
//  Created by Lee Danilek on 8/23/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "MatrixViewController.h"
#import "CalculatorBrain.h"
#import "NSArray+Convenience.h"

@interface MatrixViewController ()

@end

@implementation MatrixViewController

- (void)changeScrollViewSizeWithBottomRightFrame:(CGRect)lastFrame {
    [self.scrollView setContentSize:CGSizeMake(lastFrame.origin.x+lastFrame.size.width+3, lastFrame.origin.y+lastFrame.size.height+3)];
    [self.scrollView flashScrollIndicators];
}

- (void)appendColumn {
    self.columns++;
    
    CGRect lastFrame;
    for (int rowIndex=0; rowIndex<=self.rows; rowIndex++) {
        NSMutableArray *row = [self.textFieldRows objectAtIndex:rowIndex];
        UITextField *field = [self textFieldForRow:rowIndex+1 column:self.columns+1 extra:YES];
        [row addObject:field];
        lastFrame=field.frame;
        [self.scrollView addSubview:field];
    }
    [self changeScrollViewSizeWithBottomRightFrame:lastFrame];
    [self resetBorders];
}

- (void)appendRow {
    NSMutableArray *newRow = [NSMutableArray array];
    self.rows++;
    CGRect lastFrame;
    for (int column=1; column<=self.columns+1; column++) {
        UITextField *field = [self textFieldForRow:self.rows+1 column:column extra:YES];
        [newRow addObject:field];
        lastFrame=field.frame;
        [self.scrollView addSubview:field];
    }
    [self.textFieldRows addObject:newRow];
    [self changeScrollViewSizeWithBottomRightFrame:lastFrame];
    [self resetBorders];
}

- (void)textChanged:(NSNotification *)note {
    UITextField *field = [note object];
    unsigned int row;
    unsigned int column;
    for (NSMutableArray *rowArray in self.textFieldRows) {
        if ([rowArray containsObject:field]) {
            row = [self.textFieldRows indexOfObject:rowArray]+1;
            column = [rowArray indexOfObject:field]+1;
        }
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
    
    field.clearButtonMode=UITextFieldViewModeWhileEditing;
    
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
                
                UITextField *field = [self textFieldForRow:rowIndex column:columnIndex extra:lastRow||lastColumn];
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
    NSString *determinant = [self.brain determinantForMatrix:self.matrixIndex];
    if (!determinant) {
        self.determinantLabel.text=@"No Determinant";
    } else {
        self.determinantLabel.text=[@"Determinant: " stringByAppendingString:determinant];
    }
}

- (void)viewDidLoad
{
    self.title=@"Matrix";
    
    CGRect lastFrame;
    for (NSMutableArray *row in self.textFieldRows) {
        for (UITextField *field in row) {
            [self.scrollView addSubview:field];
            lastFrame=field.frame;
        }
    }
    [self resetBorders];
    [self updateMatrixInfo];
    
    [self changeScrollViewSizeWithBottomRightFrame:lastFrame];
    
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
        return (([view isMemberOfClass:[UIView class]]));//just a view
    }] makeObjectsPerformSelector:@selector(removeFromSuperview)];
    [self.scrollView addSubview:self.topLeftBorder];
    [self.scrollView addSubview:self.topRightBorder];
    [self.scrollView addSubview:self.bottomLeftBorder];
    [self.scrollView addSubview:self.bottomRightBorder];
    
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

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    return YES;
}

- (NSUInteger)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskAll;
}

- (BOOL)shouldAutorotate {
    return YES;
}

@end
