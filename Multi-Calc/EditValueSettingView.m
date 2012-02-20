//
//  EditValueSettingView.m
//  Calculator
//
//  Created by Lee Danilek on 10/14/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "EditValueSettingView.h"
#import "ProgramBrain.h"

@implementation EditValueSettingView

/*#define TUTORIALDONE @"EditTutorialDone"

- (UIView *)tutorialView
{
    UIView *tutorialView = nil;
    
    if (![[NSUserDefaults standardUserDefaults] valueForKey:TUTORIALDONE]) {
        
        CGRect rect = self.view.bounds;
        rect.origin.x+=10;
        rect.origin.y+=10;
        rect.size.width-=20;
        rect.size.height-=20;
        tutorialView = [[UIView alloc] initWithFrame:rect];
        rect.origin.x+=5;
        rect.origin.y+=5;
        rect.size.width-=10;
        rect.size.height-=10;
        
        UITextView *textView = [[UITextView alloc] initWithFrame:rect];
        textView.text = @"This is the menu. It is organized with generic calculators on top, organised by complexity, and specialized programs below, also organized by complexity. Tap to access a calculator.";
        tutorialView.backgroundColor = [UIColor colorWithWhite:1 alpha:.4];
        
        [tutorialView addSubview:textView];
        
    }
    [[NSUserDefaults standardUserDefaults] setBool:YES forKey:TUTORIALDONE];
    [[NSUserDefaults standardUserDefaults] synchronize];
    
    return tutorialView;
}*/

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        
        // Custom initialization
    }
    return self;
}

- (BOOL)textFieldShouldBeginEditing:(UITextField *)textField
{
    textField.keyboardType = UIKeyboardTypeNumbersAndPunctuation;//UIKeyboardTypeDecimalPad;
    return YES;
}

@synthesize changing;
@synthesize edittingIndexPath;
@synthesize delegate;

- (void)didReceiveMemoryWarning
{
    // Releases the view if it doesn't have a superview.
    [super didReceiveMemoryWarning];
    
    // Release any cached data, images, etc that aren't in use.
}

#pragma mark - View lifecycle

/*
// Implement loadView to create a view hierarchy programmatically, without using a nib.
- (void)loadView
{
}
*/
@synthesize field;

@synthesize calculateDelegate;

// Implement viewDidLoad to do additional setup after loading the view, typically from a nib.
- (void)viewDidLoad
{
    self.view.backgroundColor = [UIColor blueColor];
    UIBarButtonItem *doneButton = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone target:self action:@selector(done)];
    self.navigationItem.rightBarButtonItem = doneButton;
    //[doneButton release];
    double multiplier = 1;
    if (UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad) {
        multiplier=2.5;
    }
    field=[[UITextField alloc] initWithFrame:CGRectMake(25, 40, 275*multiplier, 30)];
    field.autoresizingMask=UIViewAutoresizingFlexibleWidth;
    field.delegate=self;
    field.backgroundColor=[UIColor whiteColor];
    field.clearButtonMode=UITextFieldViewModeWhileEditing;
    //UITextField
    //field.rightViewMode=UITextFieldViewModeWhileEditing;
    field.borderStyle=UITextBorderStyleBezel;
    self.field.text = [NSString stringWithFormat:@"%g", self.changing];
    [self.view addSubview:field];
    [super viewDidLoad];
}

- (void)done {
    double value = [ProgramBrain maybeAnalyzeInput:field.text delegate:self.calculateDelegate].value;
    [self.delegate returnedWithValue:value forIndexPath:self.edittingIndexPath];
}

- (void)viewDidUnload
{
    //[field release];
    [super viewDidUnload];
    // Release any retained subviews of the main view.
    // e.g. self.myOutlet = nil;
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    // Return YES for supported orientations
    return YES;
}

@end
