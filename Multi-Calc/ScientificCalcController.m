//
//  ScientificCalcController.m
//  Calculator
//
//  Created by Lee Danilek on 9/9/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "ScientificCalcController.h"
#import "CalculatorViewController.h"
#define CURSOR_BLINK_TIME .56

@interface ScientificCalcController() <UITableViewDelegate, UITableViewDataSource>
@property (retain, readonly) ScientificBrain *brain;
@end

@implementation ScientificCalcController

@synthesize shouldBlinkCursor;

@synthesize brain=_brain;

- (void)blinkCursor
{
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(blinkCursor) object:nil];
    BOOL cursorOnScreen = [self.display1.text containsString:@"|"];
    if (self.shouldBlinkCursor && !cursorOnScreen) {
        [self addToDisplayCharacter:@"|"];
    } else {
        [self deleteCursor];
    }
    [self performSelector:@selector(blinkCursor) withObject:nil afterDelay:CURSOR_BLINK_TIME];
}

- (void)viewDidAppear:(BOOL)animated
{
    [self blink];
    [super viewDidAppear:animated];
}

- (void)viewDidDisappear:(BOOL)animated
{
    self.shouldBlinkCursor=NO;
    [self deleteCursor];
    [super viewDidDisappear:animated];
}


- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    self.modalTransitionStyle=UIModalTransitionStyleFlipHorizontal;
    return self;
}

@synthesize spinner;

@synthesize delegate=_delegate;

@synthesize display;

- (IBAction)modePressed:(UIButton *)sender
{
    NSString *mode = sender.titleLabel.text;
    if ([mode isEqualToString:@"Menu"]) {
        [self.delegate dismissModalViewControllerAnimated:YES];
    } else if ([mode isEqual:@"Ans"]) {
        [self addToDisplayCharacter:@"Ans"];
    } else if ([mode isEqualToString:@"Vars"]) {
        RotatableTableViewController *tablecontroller = [[RotatableTableViewController alloc] initWithStyle:UITableViewStylePlain delegate:self];
        UIBarButtonItem *button = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemCancel target:self action:@selector(dismissModalViewControllerAnimated:)];
        tablecontroller.navigationItem.leftBarButtonItem=button;
        tablecontroller.title=@"Vars";
        UINavigationController *navcon = [[UINavigationController alloc] initWithRootViewController:tablecontroller];
        navcon.navigationBar.barStyle=UIBarStyleBlackTranslucent;
        [self presentModalViewController:navcon animated:YES];
    }
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    BOOL storing= [self.display1.text hasSuffix:STORE];
    if (section&&!storing) {
        return [_delegate constants].count;
    }
    return [_delegate variables].count;
}

- (int)numberOfSectionsInTableView:(UITableView *)tableView {
    BOOL storing= [self.display1.text hasSuffix:STORE];
    if (storing) {
        return 1;
    }
    return 2;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    if (section) {
        return @"Constants";
        
    }
    
    return @"Variables";
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellIdentifier = @"ConstVarCell";

    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    if (cell == nil) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:cellIdentifier];
    }
    NSDictionary *dict = [_delegate variables];
    if (indexPath.section) dict = [_delegate constants];
    NSArray *organized = [[dict allKeys] sortedArrayUsingSelector:@selector(localizedCaseInsensitiveCompare:)];
    NSString *varorconst = [organized objectAtIndex:indexPath.row];
    NSString *value = [dict objectForKey:varorconst];
    cell.textLabel.text = varorconst;
    cell.detailTextLabel.text=[NSString stringWithFormat:@"%@", value];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    NSString *varorconst = [[tableView cellForRowAtIndexPath:indexPath] textLabel].text;
    [self addToDisplayCharacter:varorconst];
    [self dismissModalViewControllerAnimated:YES];
}

- (BOOL)newExpression
{
    NSString *display1WithoutCursor = [self.display1.text stringByReplacingOccurrencesOfString:@"|" withString:@""];
    BOOL isNew = ([display1WithoutCursor isEqual:@""] || !self.isEdittingEquation);
    return isNew;
    [self addToDisplayCharacter:@"|"]; self.shouldBlinkCursor=YES;
}

- (NSSet *)operationsWhichNeedArgumentBefore
{
    if (!operationsWhichNeedArgumentBefore) {
        operationsWhichNeedArgumentBefore=[[NSSet alloc] initWithObjects:@"=", @"+", @"×", @"÷", @"^", @")", @"²", @"→", @"-", nil];
    }
    return operationsWhichNeedArgumentBefore;
}

- (void)addToDisplayCharacter:(NSString *)character
{
    self.shouldBlinkCursor=NO;
    [self deleteCursor];
    if ([[self operationsWhichNeedArgumentBefore] containsObject:character]) {//uses Ans
        if ([self newExpression]) {
            character = [@"Ans" stringByAppendingString:character];
        }
    }
    if ([character isEqualToString:@"±"]) {
        character=@"-";
    }
    if (self.isEdittingEquation) {
        self.display1.text = [self.display1.text stringByAppendingString:character];
    } else {
        self.display1.text = character;
    }
    
     self.isEdittingEquation=YES;
    self.shouldBlinkCursor=YES;
    if (![character isEqualToString:@"|"])  [self blink];
}

- (void)displayAnswer:(NumberValue)answer
{
    NSString *answerString = [NSString displayOfValue:answer delegate:self.brain.computeDelegate];
    self.display2.text = answerString;
}

- (void)blink
{
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(blinkCursor) object:nil];
    [self addToDisplayCharacter:@"|"];
    self.shouldBlinkCursor=YES;
    [self performSelector:@selector(blinkCursor) withObject:nil afterDelay:CURSOR_BLINK_TIME];
}

@synthesize isEdittingEquation;

- (void)releaseOutlets {
    self.display1 = nil;
    self.display2 = nil;
}

@synthesize display1, display2;

- (NSString *)display
{
    NSString *firstLine = self.display1.text;
    NSString *theDisplay = firstLine;
    return theDisplay;
}

- (ScientificBrain *)brain{
    if (!_brain) {
        _brain = [[ScientificBrain alloc] init];
        _brain.computeDelegate=self.delegate;
    }
    return _brain;
}

- (IBAction)easterEgg:(id)sender {
    [self addToDisplayCharacter:@"42"];
}

- (IBAction)digitPressed:(UIButton *)sender
{
    NSString *digit = sender.titleLabel.text;
    [self addToDisplayCharacter:digit];
}

- (void)deleteCursor
{
    self.display1.text = [self.display1.text stringByReplacingOccurrencesOfString:@"|" withString:@""];
}

- (NSString *)deleteLastCharacter//returns character deleted
{
    self.shouldBlinkCursor=NO;
    [self deleteCursor];
    NSString *deleted = nil;

    if (self.display1.text.length) deleted = [self.display1.text substringFromIndex:(self.display1.text.length-1)];
    if (self.display1.text.length) self.display1.text = [self.display1.text substringToIndex:(self.display1.text.length-1)];
    [self addToDisplayCharacter:@"|"];
    self.shouldBlinkCursor=YES;
    return deleted;
}

- (void)deleteLetter {
    [self.brain deleteCharacter:[self deleteLastCharacter]];
}

- (IBAction)operationPressed:(UIButton *)sender
{
    NSString *operation = sender.currentTitle;//sender.titleLabel.text
    if ([operation isEqual:@"C"])
    {
        [self.display1 setText:@""];
        [self.display2 setText:@""];
        self.brain.nestedParenthesis=0;
        [self blink];
        self.shouldBlinkCursor=YES;
        
    } else if ([operation isEqualToString:@"del"]) {//del
        [self.brain deleteCharacter:[self deleteLastCharacter]];
    } else if ([operation isEqualToString:@"="]) {
        if ([self.delegate supportsBlocks]) {
            self.shouldBlinkCursor=NO;
            [self deleteCursor];
            self.isEdittingEquation=NO;
            NSString *toCalculate = self.display;
            [spinner startAnimating];
            dispatch_queue_t calculateQueue = dispatch_queue_create("Calculate on Scientific Calculator", NULL);//create queue
            dispatch_async(calculateQueue, ^{
                NumberValue answer = [self.brain computeExpression:toCalculate];//may take a while, send to other queue (allow other interface to work)
                
                dispatch_async(dispatch_get_main_queue(), ^{//update UI in main thread
                    
                    BOOL hasNotChanged = NO;
                    NSString *mayBeChanged = self.display;
                    hasNotChanged = [mayBeChanged isEqualToString:toCalculate];
                    if (hasNotChanged) {//if user hasn't changed equation
                        [self displayAnswer:answer];
                        [[NSString stringWithFormat:@"%@→Ans", [NSString replacementForValue:answer delegate:self.delegate]] analyzeVariableSetterDelegate:self.delegate];
                    }
                    [spinner stopAnimating];//stop spinning
                });
            });
            dispatch_release(calculateQueue);
        } else {
            self.shouldBlinkCursor=NO;
            [self deleteCursor];
            self.isEdittingEquation=NO;
            NSString *toCalculate = self.display;
            NumberValue answer = [self.brain computeExpression:toCalculate];
            [self displayAnswer:answer];
            [[NSString stringWithFormat:@"%@→Ans", [NSString replacementForValue:answer delegate:self.delegate]] analyzeVariableSetterDelegate:self.delegate];
        }
        
    } else if ([operation isEqual:@"⬅"]) {
        [self deleteLetter];
    } else if ([operation isEqual:@"Del"]) {
        [self deleteLetter];
    } else {
        if ([operation isEqual:@"√"]) {
            [self addToDisplayCharacter:@"√("];
            self.brain.nestedParenthesis++;
        } else if ([operation isEqualToString:@")"]) {
            [self addToDisplayCharacter:@")"];
            self.brain.nestedParenthesis--;
        } else if ([operation isEqualToString:@"("]) {
            [self addToDisplayCharacter:@"("];
            self.brain.nestedParenthesis++;
        } else {
            [self addToDisplayCharacter:operation];
        }
    }
}

- (void)dealloc
{
    [self releaseOutlets];
    /*[brain release];
    [super dealloc];
    [operationsWhichNeedArgumentBefore release];*/
}

- (void)didReceiveMemoryWarning
{
    // Releases the view if it doesn't have a superview.
    [super didReceiveMemoryWarning];
    
    // Release any cached data, images, etc that aren't in use.
}

#pragma mark - View lifecycle


// Implement viewDidLoad to do additional setup after loading the view, typically from a nib.
- (void)viewDidLoad
{
    self.isEdittingEquation=YES;
    self.display1.text = @"";
    [self displayAnswer:value(0)];
    [super viewDidLoad];
}


- (void)viewDidUnload
{
    [self releaseOutlets];
    [super viewDidUnload];
    // Release any retained subviews of the main view.
    // e.g. self.myOutlet = nil;
}



- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    // Return YES for supported orientations
    return ((interfaceOrientation == UIInterfaceOrientationPortrait)||(interfaceOrientation == UIInterfaceOrientationPortraitUpsideDown));
}
@end

