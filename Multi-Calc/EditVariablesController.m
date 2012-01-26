//
//  EditVariablesController.m
//  Calculator
//
//  Created by Lee Danilek on 9/18/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "EditVariablesController.h"
#import "ProgramBrain.h"

@implementation EditVariablesController

/*#define TUTORIALDONE @"VariableEditTutorialDone"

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

- (BOOL)textFieldShouldBeginEditing:(UITextField *)textField
{
    if ([textField isEqual:self.variableValue]) {
        textField.keyboardType=UIKeyboardTypeDecimalPad;
    }
    textField.autocapitalizationType=UITextAutocapitalizationTypeNone;
    textField.autocorrectionType=UITextAutocorrectionTypeNo;
    textField.returnKeyType=UIReturnKeyDone;
    textField.secureTextEntry=NO;
    textField.keyboardAppearance=UIKeyboardAppearanceDefault;
    return YES;
}

- (void)textFieldDidBeginEditing:(UITextField *)textField{
    
}



- (void)textFieldDidEndEditing:(UITextField *)textField{
    
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField{
    if (self.variableValue.text.length&&self.variableName.text.length) {
        [self finished];
        return YES;
    } else {
        return NO;
    }
}

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (void)didReceiveMemoryWarning
{
    // Releases the view if it doesn't have a superview.
    [super didReceiveMemoryWarning];
    
    // Release any cached data, images, etc that aren't in use.
}

#pragma mark - View lifecycle

@synthesize variableName;
@synthesize variableValue;

@synthesize oldVariable;
@synthesize oldValue;




@synthesize delegate;

- (void)dealloc
{/*
    [variableName release];
    [variableValue release];
    [super dealloc];*/
}



// Implement viewDidLoad to do additional setup after loading the view, typically from a nib.
- (void)viewDidLoad
{
    self.title = @"Edit";
    self.view.backgroundColor=[UIColor blueColor];
    self.variableName = [[UITextField alloc] initWithFrame:CGRectMake(100, 60, 200, 30)];
    self.variableName.delegate=self;
    self.variableName.borderStyle=UITextBorderStyleRoundedRect;
    self.variableValue = [[UITextField alloc] initWithFrame:CGRectMake(100, 100, 200, 30)];
    self.variableValue.delegate=self;
    self.variableName.placeholder=@"Name";
    self.variableName.text = self.oldVariable;
    self.variableValue.borderStyle=UITextBorderStyleRoundedRect;
    self.variableValue.placeholder=@"Value";
    self.variableValue.text = [NSString stringWithFormat:@"%g", self.oldValue];
    [self.view addSubview:variableName];
    [self.view addSubview:variableValue];
    UIBarButtonItem *button = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone target:self action:@selector(finished)];
    self.navigationItem.rightBarButtonItem=button;
    //[button release];
    UILabel *name = [[UILabel alloc] initWithFrame:CGRectMake(10, 60, 100, 30)];
    UILabel *value = [[UILabel alloc] initWithFrame:CGRectMake(10, 100, 100, 30)];
    name.text=@"Variable:";
    value.text=@"Value:";
    name.backgroundColor=[UIColor clearColor];
    value.backgroundColor=[UIColor clearColor];
    name.textColor=[UIColor whiteColor];
    value.textColor=[UIColor whiteColor];
    [self.view addSubview:name];
    [self.view addSubview:value];
    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(40, 10, 200, 40)];
    title.backgroundColor=[UIColor clearColor];
    title.textColor=[UIColor whiteColor];
    title.font=[UIFont fontWithName:@"Courier" size:30];
    title.text=@"Variable";
    title.textAlignment=UITextAlignmentCenter;
    [self.view addSubview:title];
    //[name release];
    //[value release];
    //[title release];
    [super viewDidLoad];
}

@synthesize calculateDelegate;

- (void)finished
{
    if (self.variableName.text.length) {
        [self.delegate editVariableController:(EditVariablesController *)self changedVariable:(NSString *)self.oldVariable toVariable:(NSString *)self.variableName.text andValue:(double)self.oldValue toValue:[ProgramBrain maybeAnalyzeInput:self.variableValue.text delegate:self.calculateDelegate]];
    }
}


- (void)viewDidUnload
{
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
