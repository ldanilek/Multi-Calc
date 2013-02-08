//
//  VectorViewController.m
//  Multi-Calc
//
//  Created by Lee Danilek on 10/13/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "VectorViewController.h"
#import "VectorBrain.h"
#import "VectorTableViewController.h"

#import "UIView+Drawing.h"

@interface VectorViewController () <UITextFieldDelegate, VectorPickerDelegate>

@property (nonatomic) OperationOnVector operationToPerformOnVector;
@property (nonatomic, strong) UIPopoverController *popover;

@end

@implementation VectorViewController

- (void)updateSecondaryOutputs {
    self.fieldAzimuth.text=[self.brain outputForType:VectorTypeAzimuth forVector:self.vectorIndex];
    self.fieldElevation.text=[self.brain outputForType:VectorTypeElevation forVector:self.vectorIndex];
    self.fieldMagnitude.text=[self.brain outputForType:VectorTypeMagnitude forVector:self.vectorIndex];
}

- (void)updatePrimaryOutputs {
    self.fieldX.text=[self.brain outputForType:VectorTypeX forVector:self.vectorIndex];
    self.fieldY.text=[self.brain outputForType:VectorTypeY forVector:self.vectorIndex];
    self.fieldZ.text=[self.brain outputForType:VectorTypeZ forVector:self.vectorIndex];
}

- (void)typeWasInputted:(VectorInputOutputType)type {
    if (type==VectorTypeX||type==VectorTypeY||type==VectorTypeZ) {
        [self updateSecondaryOutputs];
    } else {
        [self updatePrimaryOutputs];
    }
}

- (BOOL)textFieldShouldBeginEditing:(UITextField *)textField {
    textField.keyboardType=UIKeyboardTypeNumbersAndPunctuation;
    textField.returnKeyType=UIReturnKeyDone;
    textField.clearButtonMode=UITextFieldViewModeWhileEditing;
    if ([textField.text hasPrefix:@"0"]&&textField.text.length<=2) {//0 or 0 degrees
        textField.text=[NSString string];
    }
    return YES;
}

- (void)textFieldDidBeginEditing:(UITextField *)textField {
    
    VectorInputOutputType type;
    if (textField==self.fieldAzimuth) type=VectorTypeAzimuth;
    else if (textField==self.fieldElevation) type=VectorTypeElevation;
    else if (textField==self.fieldMagnitude) type=VectorTypeMagnitude;
    else if (textField==self.fieldX) type=VectorTypeX;
    else if (textField==self.fieldY) type=VectorTypeY;
    else type=VectorTypeZ; //only z is left
    
    [[NSNotificationCenter defaultCenter] addObserverForName:UITextFieldTextDidChangeNotification object:textField queue:[NSOperationQueue mainQueue] usingBlock:^(NSNotification *note) {
        [self.brain input:[note.object text] type:type forVector:self.vectorIndex];
        [self typeWasInputted:type];
    }];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [textField resignFirstResponder];
    return YES;
}

- (void)textFieldDidEndEditing:(UITextField *)textField {
    [[NSNotificationCenter defaultCenter] removeObserver:self name:UITextFieldTextDidChangeNotification object:textField];
}

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

#define PORTRAIT_HEIGHT 160
#define LANDSCAPE_HEIGHT 120

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    if (UIUserInterfaceIdiomPhone==UI_USER_INTERFACE_IDIOM()) {
        if (UIInterfaceOrientationIsLandscape(self.interfaceOrientation)) {
            if (self.scrollView.frame.size.height==PORTRAIT_HEIGHT) {
                [self.scrollView setSize:CGSizeMake(self.scrollView.frame.size.width, LANDSCAPE_HEIGHT)];
            }
        } else {
            if (self.scrollView.frame.size.height==LANDSCAPE_HEIGHT) {
                [self.scrollView setSize:CGSizeMake(self.scrollView.frame.size.width, PORTRAIT_HEIGHT)];
            }
        }
    }
}

- (void)viewWillAppear:(BOOL)animated {
    self.title=[self.brain nameOfVector:self.vectorIndex];
    [self updatePrimaryOutputs];
    [self updateSecondaryOutputs];
}

- (void)viewDidLoad
{
    self.scrollView.contentSize = [self.fieldElevation bottomRight];
    [super viewDidLoad];
    
	// Do any additional setup after loading the view.
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (VectorTableViewController *)vectorPicker {
    VectorTableViewController *picker = [[VectorTableViewController alloc] init];
    picker.pickingVector=YES;
    picker.vectorIndexNotPickable=self.vectorIndex;
    picker.delegate=self;
    NSString *vectorTitle = [self.brain vectorTitle:self.vectorIndex];
    if (self.operationToPerformOnVector==VectorOperationAdd) picker.title=[vectorTitle stringByAppendingString:@" plus:"];
    else if (self.operationToPerformOnVector==VectorOperationSubtract) picker.title = [vectorTitle stringByAppendingString:@" minus:"];
    else if (self.operationToPerformOnVector==VectorOperationCross) picker.title=[vectorTitle stringByAppendingString:@" cross with:"];
    else if (self.operationToPerformOnVector==VectorOperationDot) picker.title=[vectorTitle stringByAppendingString:@" dot with:"];
    return picker;
}

- (void)presentVectorPickerFromView:(UIView *)view {
    VectorTableViewController *picker = [self vectorPicker];
    if (UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad) {
        picker.contentSizeForViewInPopover=CGSizeMake(600, 500);
        UIPopoverController *popover = [[UIPopoverController alloc] initWithContentViewController:picker];
        [popover presentPopoverFromRect:view.frame inView:self.view permittedArrowDirections:UIPopoverArrowDirectionUp animated:YES];
        self.popover=popover;
    } else {
        UINavigationController *navigation = [[UINavigationController alloc] initWithRootViewController:picker];
        navigation.navigationBar.barStyle=self.navigationController.navigationBar.barStyle;
        [self presentViewController:navigation animated:YES completion:^{
            
        }];
    }
}

- (IBAction)dotProduct:(id)sender {
    self.operationToPerformOnVector=VectorOperationDot;
    [self presentVectorPickerFromView:sender];
}

- (IBAction)crossProduct:(id)sender {
    self.operationToPerformOnVector=VectorOperationCross;
    [self presentVectorPickerFromView:sender];
}

- (IBAction)addVector:(id)sender {
    self.operationToPerformOnVector=VectorOperationAdd;
    [self presentVectorPickerFromView:sender];
}

- (IBAction)subtractVector:(id)sender {
    self.operationToPerformOnVector=VectorOperationSubtract;
    [self presentVectorPickerFromView:sender];
}

- (void)cancelVectorPicker:(UIViewController <VectorPicker> *)picker {
    if (picker.navigationController) {
        [self dismissViewControllerAnimated:YES completion:^{
            
        }];
    } else {
        [self.popover dismissPopoverAnimated:YES];
        self.popover=nil;
    }
}

- (void)presentResult:(id <NumberWrapper>)result {
    UIAlertView *alert = [[UIAlertView alloc] initWithTitle:result.display message:nil delegate:nil cancelButtonTitle:@"OK" otherButtonTitles:nil];
    [alert show];
}

- (void)vectorPicker:(id<VectorPicker>)picker pickedVector:(unsigned int)vectorIndex {
    [self cancelVectorPicker:picker];
    id <NumberWrapper> result = [self.brain performOperation:self.operationToPerformOnVector withVector:self.vectorIndex andVector:vectorIndex];
    if (result) {
        [self presentResult:result];
    } else {
        [self.navigationController popViewControllerAnimated:YES];
    }
    
}

@end
