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


- (BOOL)textFieldShouldBeginEditing:(UITextField *)textField
{
    if ([textField isEqual:self.variableValue]) textField.keyboardType=UIKeyboardTypeNumbersAndPunctuation;
    else textField.keyboardType=UIKeyboardTypeDefault;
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

// Implement viewDidLoad to do additional setup after loading the view, typically from a nib.
- (void)viewDidLoad
{
    double multiplier = 1;
    if (UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad) {
        multiplier=3;
    }
    self.title = @"Edit";
    self.view.backgroundColor=[UIColor blueColor];
    self.variableName = [[UITextField alloc] initWithFrame:CGRectMake(100, 60*multiplier, 200*multiplier, 30*multiplier)];
    self.variableName.delegate=self;
    self.variableName.borderStyle=UITextBorderStyleRoundedRect;
    self.variableValue = [[UITextField alloc] initWithFrame:CGRectMake(100, 100*multiplier, 200*multiplier, 30*multiplier)];
    UIFont *oldFont=self.variableName.font;
    UIFont *font = [UIFont fontWithName:@"It needs a name?" size:oldFont.pointSize*multiplier];
    self.variableName.font=font;
    self.variableValue.font=font;
    self.variableValue.delegate=self;
    self.variableName.placeholder=@"Name";
    self.variableName.text = self.oldVariable;
    self.variableValue.borderStyle=UITextBorderStyleRoundedRect;
    self.variableValue.placeholder=@"Value";
    self.variableValue.text = [ProgramBrain displayForValue:self.oldValue delegate:self.calculateDelegate];
    [self.view addSubview:variableName];
    [self.view addSubview:variableValue];
    UIBarButtonItem *button = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone target:self action:@selector(finished)];
    self.navigationItem.rightBarButtonItem=button;
    //[button release];
    
    UILabel *name = [[UILabel alloc] initWithFrame:CGRectMake(10*multiplier, 60*multiplier, 100*multiplier, 30*multiplier)];
    UILabel *value = [[UILabel alloc] initWithFrame:CGRectMake(10*multiplier, 100*multiplier, 100*multiplier, 30*multiplier)];
    name.text=@"Variable:";
    value.text=@"Value:";
    name.backgroundColor=[UIColor clearColor];
    value.backgroundColor=[UIColor clearColor];
    name.textColor=[UIColor whiteColor];
    value.textColor=[UIColor whiteColor];
    [self.view addSubview:name];
    [self.view addSubview:value];
    UILabel *title = [[UILabel alloc] initWithFrame:CGRectMake(40*multiplier, 10*multiplier, 200*multiplier, 40*multiplier)];
    title.backgroundColor=[UIColor clearColor];
    title.textColor=[UIColor whiteColor];
    title.font=[UIFont fontWithName:@"Courier" size:30*multiplier];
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
        [self.delegate editVariableController:(EditVariablesController *)self changedVariable:(NSString *)self.oldVariable toVariable:(NSString *)self.variableName.text andValue:self.oldValue toValue:[ProgramBrain maybeAnalyzeInput:self.variableValue.text delegate:self.calculateDelegate]];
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
