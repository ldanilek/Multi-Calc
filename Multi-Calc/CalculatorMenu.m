//
//  CalculatorMenu.m
//  Calculator
//
//  Created by Lee Danilek on 8/23/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//
#import <AudioToolbox/AudioToolbox.h>
#import "CalculatorMenu.h"
#import "ProgramList.h"

#include <sys/types.h>
#include <sys/sysctl.h>

#import "HelpViewController.h"
#import "SettingsTableViewController.h"

#import "Setting.h"

#define NEW_APP @"Multi-Calc is a new App"

@interface CalculatorMenu() {
    //UIDeviceOrientation oldOrientation;
    CGAffineTransform transform;
}

- (CGRect)buttonFrameForColumn:(unsigned int)column Row:(unsigned int)row;//column 0-1, row 0-3
@property (strong, nonatomic) NSArray *buttons;

@end


@implementation CalculatorMenu

#pragma mark - Shake

- (double)sensitivity {
    double user=[self valueForSettingTitle:@"Shake Sensitivity"];//0-10
    if (user>10) {
        user=10;
    } else if (user<0) {
        user=0;
    }
    double rawsensitivity=3-(3*user/10);
    return rawsensitivity;
}

@synthesize lastAcceleration=_lastAcceleration;

- (void) accelerometer:(UIAccelerometer *)accelerometer didAccelerate:(UIAcceleration *)acceleration {
    
    if (self.lastAcceleration) {
        if (!histeresisExcited && L0AccelerationIsShaking(self.lastAcceleration, acceleration, [self sensitivity])) {
            histeresisExcited = YES;
            
            /* SHAKE DETECTED. DO HERE WHAT I WANT. */
            SettingsTableViewController *settings = [[SettingsTableViewController alloc] init];
            settings.delegate = (CalculatorMenu <MathematicAnalyzationDelegate> *) self;
            settings.returnTo=self.delegate.currentViewController;
            UINavigationController *navcon = [[UINavigationController alloc] initWithRootViewController:settings];
            [self.delegate.currentViewController presentModalViewController:navcon animated:YES];
            //[settings release];
            
        } else if (histeresisExcited && !L0AccelerationIsShaking(self.lastAcceleration, acceleration, 0.2)) {
            histeresisExcited = NO;
        }
    }
    
    self.lastAcceleration = acceleration;
}

#pragma mark - Buttons, Segues, Methods

@synthesize GrapherButton=_GrapherButton;
@synthesize advancedButton=_advancedButton;
@synthesize scientificButton=_scientificButton;
@synthesize convertButton=_convertButton;
@synthesize basicCalcButton=_basicCalcButton;
@synthesize basicProgramButton=_basicProgramButton;
@synthesize variablesButton=_variablesButton;
@synthesize settingsHelpButton=_settingsHelpButton;

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if ([segue.identifier isEqualToString:@"Basic Calculator from Menu"]) {
        [self stopLife];
        BasicViewController *basicViewController = segue.destinationViewController;
        basicViewController.delegate = (id <BasicCalculatorDelegateProtocol>)self;
        [self.delegate setCurrentViewController:(UIViewController <CalculatorViewControllerDelegate> *)basicViewController];
    } else if ([segue.identifier isEqualToString:@"Graphing Calculator"]) {
        CalculatorViewController *grapher = segue.destinationViewController;
        grapher.delegate=(id <CalculatorViewControllerDelegateProtocol, MathematicAnalyzationDelegate>)self;
        grapher.type=GraphingCalculatorTypeDefault;
        [self.delegate setCurrentViewController:(UIViewController <CalculatorViewControllerDelegate> *)grapher];
    } else if ([segue.identifier isEqualToString:@"Scientific Calculator"]) {
        ScientificCalcController *scientific = segue.destinationViewController;
        scientific.delegate = (id<MenuProtocol, MathematicAnalyzationDelegate>)self;
        [self.delegate setCurrentViewController:(UIViewController <CalculatorViewControllerDelegate> *)scientific];
    } else if ([segue.identifier isEqualToString:@"Variables"]) {
        UINavigationController *nav = segue.destinationViewController;
        VariablesTableViewController *variables = [[nav viewControllers]objectAtIndex:0];
        if (![[NSUserDefaults standardUserDefaults] dictionaryForKey:@"Variables"]) {
            [self setStarterVariables];
        }
        variables.variableDictionary=[self variables];
        variables.delegate=(id <WorksWithVariables>)self;
        [self.delegate setCurrentViewController:(UIViewController <CalculatorViewControllerDelegate> *)variables];
    } else if ([segue.identifier isEqualToString:@"Convert"]) {
        UINavigationController *nav = segue.destinationViewController;
        nav.navigationBar.barStyle = UIBarStyleBlackTranslucent;
        ProgramList *list = [[nav viewControllers] lastObject];
        [self.delegate setCurrentViewController:(UIViewController <CalculatorViewControllerDelegate> *)list];
        list.delegate = (id <MenuProtocol>)self;
        list.basic=YES;
        list.conversions=YES;
    } else if ([segue.identifier isEqualToString:@"Advanced"]) {
        UINavigationController *navcon = segue.destinationViewController;
        ProgramList *list = [[navcon viewControllers] lastObject];
        navcon.navigationBar.barStyle = UIBarStyleBlackTranslucent;
        [self.delegate setCurrentViewController:(UIViewController <CalculatorViewControllerDelegate> *)list];
        list.delegate = (id <MenuProtocol>)self;
        list.basic=NO;
        list.conversions=NO;
    } else if ([segue.identifier isEqualToString:@"BasicProgram"]) {
        UINavigationController *navcon = segue.destinationViewController;
        ProgramList *list = [[navcon viewControllers] lastObject];
        navcon.navigationBar.barStyle=UIBarStyleDefault;
        [self.delegate setCurrentViewController:(UIViewController <CalculatorViewControllerDelegate> *)list];
        list.delegate = (id <MenuProtocol>)self;
        list.basic = YES;
        list.conversions=NO;
    }/* else if ([segue.identifier isEqualToString:@"Settings"]) {
        UISplitViewController *splitView = segue.destinationViewController;
        UINavigationController *masterNavigationController = [splitView.viewControllers objectAtIndex:0];
        SettingsTableViewController *settingsTableViewController = [[masterNavigationController viewControllers] lastObject];
        settingsTableViewController.delegate=(CalculatorMenu <ProgramBrainDelegateProtocol> *) self;
      *///discovered that splitViewControllers can't be presented modally.
    else if ([segue.identifier isEqualToString:@"Settings"]) {
        UINavigationController *navigation = segue.destinationViewController;
        SettingsTableViewController *settings = [[navigation viewControllers] lastObject];
        settings.delegate = (CalculatorMenu <MathematicAnalyzationDelegate> *)self;
    } else {
        NSLog(@"Segue Identifier Unrecognized");
    }
}


- (IBAction)basicProgram
{
    [self stopLife];
    ProgramList *cvc = [[ProgramList alloc] init];
    UINavigationController *navcon = [[UINavigationController alloc] initWithRootViewController:cvc];
    navcon.navigationBar.barStyle = UIBarStyleDefault;
    [self.delegate setCurrentViewController:(UIViewController <CalculatorViewControllerDelegate> *)cvc];
    cvc.delegate = (id <MenuProtocol>)self;
    cvc.basic = YES;
    cvc.conversions=NO;
    [self presentModalViewController:navcon animated:YES];
    //[navcon release];
    //[cvc release];
}

- (void)help//:(UISwipeGestureRecognizer *)swipe
{
    [self.delegate performSelector:@selector(helpViewController:) withObject:self];
}

- (IBAction)convertProgram
{
    [self stopLife];
    ProgramList *cvc = [[ProgramList alloc] init];
    UINavigationController *navcon = [[UINavigationController alloc] initWithRootViewController:cvc];
    navcon.navigationBar.barStyle = UIBarStyleBlackTranslucent;
    [self.delegate setCurrentViewController:(UIViewController <CalculatorViewControllerDelegate> *)cvc];
    cvc.delegate = (id <MenuProtocol>)self;
    cvc.basic=YES;
    cvc.conversions=YES;
    [self presentModalViewController:navcon animated:YES];
    //[navcon release];
    //[cvc release];
}

- (IBAction)program
{
    [self stopLife];
    ProgramList *cvc = [[ProgramList alloc] init];
    UINavigationController *navcon = [[UINavigationController alloc] initWithRootViewController:cvc];
    navcon.navigationBar.barStyle = UIBarStyleBlackTranslucent;
    [self.delegate setCurrentViewController:(UIViewController <CalculatorViewControllerDelegate> *)cvc];
    cvc.delegate = (id <MenuProtocol>)self;
    cvc.basic=NO;
    cvc.conversions=NO;
    [self presentModalViewController:navcon animated:YES];
}

- (void)presentModalViewController:(UIViewController *)modalViewController animated:(BOOL)animated {
    [self stopLife];
    [super presentModalViewController:modalViewController animated:animated];
}

- (void)dismissModalViewControllerAnimated:(BOOL)animated
{
    [self.delegate setCurrentViewController:(UIViewController <CalculatorViewControllerDelegate> *)self];
    [super dismissModalViewControllerAnimated:animated];
}


- (IBAction)graphing
{
    [self stopLife];
    CalculatorViewController *cvc = [[CalculatorViewController alloc] init];
    [self.delegate setCurrentViewController:(UIViewController <CalculatorViewControllerDelegate> *)cvc];
    cvc.delegate = (id <CalculatorViewControllerDelegateProtocol, MathematicAnalyzationDelegate>)self;
    cvc.type = GraphingCalculatorTypeDefault;
    [self presentModalViewController:cvc animated:YES];
}

- (IBAction)scientific
{
    [self stopLife];
    ScientificCalcController *cvc = [[ScientificCalcController alloc] init];
    [self.delegate setCurrentViewController:(UIViewController <CalculatorViewControllerDelegate> *)cvc];
    cvc.delegate = (id <MenuProtocol,MathematicAnalyzationDelegate>)self;
    [self presentModalViewController:cvc animated:YES];
}

- (IBAction)basic
{
    [self stopLife];
    BasicViewController *bvc = [[BasicViewController alloc] init];
    [self.delegate setCurrentViewController:(UIViewController <CalculatorViewControllerDelegate> *)bvc];
    bvc.delegate = (CalculatorMenu <BasicCalculatorDelegateProtocol> *) self;
    [self presentModalViewController:bvc animated:YES];
}

- (void)settings
{
    SettingsTableViewController *svc = [[SettingsTableViewController alloc] init];
    svc.delegate=(CalculatorMenu <MathematicAnalyzationDelegate> *) self;
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:svc];
    [self presentModalViewController:nav animated:YES];
}

#define BUTTONSIDE 80.0
#define PADWIDTH 40
#define PADTOP 15
#define PADBOTTOM 30
#define COLUMNS 2
#define ROWS 4

- (CGRect)buttonFrameForColumn:(unsigned int)column Row:(unsigned int)row//column 0-1, row 0-3
{
    CGRect fullScreen = self.view.bounds;
    double totalHeight = fullScreen.size.height;
    double totalWidth = fullScreen.size.width;
    double workingHeight = totalHeight-PADTOP-PADBOTTOM;
    //double workingWidth = totalWidth-2*PADSIDES;
    double x = 0;
    double y = 0;
    switch (column) {
        case 0:
            x=PADWIDTH;
            break;
            
        case 1:
            x=totalWidth-PADWIDTH-BUTTONSIDE;
            break;
            
        default:
            x=PADWIDTH;
            break;
    }
    //double center = (workingHeight/(ROWS-1))*row;
    double spacesBetweenCount = ROWS-1;
    double spaceTakenUpByButtons = ROWS*BUTTONSIDE;
    double spacesBetweenTotal = workingHeight-spaceTakenUpByButtons;
    double sizeOfSpace = spacesBetweenTotal/spacesBetweenCount;
    switch (row) {
        case 0:
            y=PADTOP;
            break;
            
        case 1:
            y=PADTOP + BUTTONSIDE + sizeOfSpace;
            break;
            
        case 2:
            y=PADTOP + BUTTONSIDE + sizeOfSpace + BUTTONSIDE + sizeOfSpace;
            break;
            
        case 3:
            y=totalHeight-PADBOTTOM-BUTTONSIDE;
            break;
            
        default:
            y=PADTOP;
            break;
    }
    
    return CGRectMake(x, y, BUTTONSIDE, BUTTONSIDE);
}

#define BUTTONSIDE_IPAD 180.0
#define PADWIDTH_IPAD 100
#define PADTOP_IPAD 20
#define PADBOTTOM_IPAD 45
#define COLUMNS_IPAD 2
#define ROWS_IPAD 4

- (CGRect)iPadButtonFrameForColumn:(unsigned int)column Row:(unsigned int)row//column 0-1, row 0-3
{
    CGRect fullScreen = self.view.bounds;
    double totalHeight = fullScreen.size.height;
    double totalWidth = fullScreen.size.width;
    double workingHeight = totalHeight-PADTOP_IPAD-PADBOTTOM_IPAD;
    //double workingWidth = totalWidth-2*PADSIDES;
    double x = 0;
    double y = 0;
    switch (column) {
        case 0:
            x=PADWIDTH_IPAD;
            break;
            
        case 1:
            x=totalWidth-PADWIDTH_IPAD-BUTTONSIDE_IPAD;
            break;
            
        default:
            x=PADWIDTH;
            break;
    }
    //double center = (workingHeight/(ROWS-1))*row;
    double spacesBetweenCount = ROWS_IPAD-1;
    double spaceTakenUpByButtons = ROWS_IPAD*BUTTONSIDE_IPAD;
    double spacesBetweenTotal = workingHeight-spaceTakenUpByButtons;
    double sizeOfSpace = spacesBetweenTotal/spacesBetweenCount;
    switch (row) {
        case 0:
            y=PADTOP_IPAD;
            break;
            
        case 1:
            y=PADTOP_IPAD + BUTTONSIDE_IPAD + sizeOfSpace;
            break;
            
        case 2:
            y=PADTOP_IPAD + BUTTONSIDE_IPAD + sizeOfSpace + BUTTONSIDE_IPAD + sizeOfSpace;
            break;
            
        case 3:
            y=totalHeight-PADBOTTOM_IPAD-BUTTONSIDE_IPAD;
            break;
            
        default:
            y=PADTOP;
            break;
    }
    
    return CGRectMake(x, y, BUTTONSIDE_IPAD, BUTTONSIDE_IPAD);
}

#define DIFFERENCE_HEIGHT_BUTTON_TO_LABEL_IPAD 2
#define LABEL_X_DIFFERENT_FROM_BUTTON_IPAD 65
#define LABEL_HEIGHT_IPAD 40

- (CGRect)iPadLabelFrameForButton:(UIButton *)button {
    CGRect newFrame = button.frame;
    newFrame.origin.y+=newFrame.size.height;
    newFrame.origin.y+=DIFFERENCE_HEIGHT_BUTTON_TO_LABEL_IPAD;
    newFrame.origin.x-=LABEL_X_DIFFERENT_FROM_BUTTON_IPAD;
    newFrame.size.width+=2*LABEL_X_DIFFERENT_FROM_BUTTON_IPAD;
    newFrame.size.height = LABEL_HEIGHT_IPAD;
    return newFrame;
}

#define DIFFERENCE_HEIGHT_BUTTON_TO_LABEL 0
#define LABEL_X_DIFFERENT_FROM_BUTTON 45
#define LABEL_HEIGHT 18

- (CGRect)labelFrameForButton:(UIButton *)button {
    if (UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad) {
        return [self iPadLabelFrameForButton:(UIButton *)button];
    }
    CGRect newFrame = button.frame;
    newFrame.origin.y+=newFrame.size.height;
    newFrame.origin.y+=DIFFERENCE_HEIGHT_BUTTON_TO_LABEL;
    newFrame.origin.x-=LABEL_X_DIFFERENT_FROM_BUTTON;
    newFrame.size.width+=2*LABEL_X_DIFFERENT_FROM_BUTTON;
    newFrame.size.height = LABEL_HEIGHT;
    return newFrame;
}

- (unsigned int)sizeOfLabelText {
    if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM()) {
        return 35;
    }
    else {
        return 18;
    }
}

- (void)labelWithTitle:(NSString *)title button:(UIButton *)button {
    CGRect frame = [self labelFrameForButton:button];
    UIColor *textColorOfButtons = [UIColor colorWithRed:0.9 green:0.9 blue:1 alpha:1];
    UIFont *fontOfButtons = [UIFont fontWithName:@"Marker Felt" size:[self sizeOfLabelText]];
    UILabel *label = [[UILabel alloc] initWithFrame:frame];
    label.text=title;
    label.textColor = textColorOfButtons;
    label.textAlignment = UITextAlignmentCenter;
    label.font=fontOfButtons;
    label.backgroundColor = [UIColor clearColor];
    UIView *viewWithBoth=[[UIView alloc] initWithFrame:button.frame];
    CGRect newButtonFrame=button.frame;
    CGRect newLabelFrame=label.frame;
    newLabelFrame.origin.x-=newButtonFrame.origin.x;
    newLabelFrame.origin.y-=newButtonFrame.origin.y;
    newButtonFrame.origin.x=0;
    newButtonFrame.origin.y=0;
    label.frame=newLabelFrame;
    button.frame=newButtonFrame;
    [viewWithBoth addSubview:label];
    [viewWithBoth addSubview:button];
    
    [self.view addSubview:viewWithBoth];
    self.buttons=[self.buttons arrayByAddingObject:button];
}

- (void)addPicture:(NSString *)name highlighted:(NSString *)otherName toButton:(UIButton *)button {
    UIImage *image = [UIImage imageNamed:name];
    [button setBackgroundImage:image forState:UIControlStateNormal];
    UIImage *highlightedImage = [UIImage imageNamed:otherName];
    [button setBackgroundImage:highlightedImage forState:UIControlStateSelected];
    [button setBackgroundImage:highlightedImage forState:UIControlStateHighlighted];
    button.backgroundColor=[UIColor clearColor];
}

@synthesize buttons=_buttons;

- (void)setButtons:(NSArray *)buttons {
    for (id mayBeButton in buttons) {
        BOOL isButton=[mayBeButton isKindOfClass:[UIView class]];
        if (!(isButton)) {
            return;
        }
    }
    _buttons=buttons;
}

- (NSArray *)buttons {
    if (!_buttons) {
        _buttons=[[NSArray alloc] init];
    }
    return _buttons;
}



- (void)iPadChangeButtonsForRotationDuration:(NSTimeInterval)duration rotate:(double)angle{
    for (id buttonOrLabel in self.buttons) {
        UIView *button=buttonOrLabel;
        [UIView animateWithDuration:duration 
                              delay:0 
                            options:UIViewAnimationOptionBeginFromCurrentState|UIViewAnimationOptionAllowUserInteraction 
                         animations:^{
                             button.transform=CGAffineTransformRotate(transform, angle);
                                 //rotate button 90 degrees 
                             }
                         completion:nil];
    }
    
}

- (void)changeButtonsForRotationDuration:(NSTimeInterval)duration rotate:(double)angle {
    for (id buttonOrLabel in self.buttons) {
        UIView *button=buttonOrLabel;
        [UIView animateWithDuration:duration 
                              delay:0 
                            options:UIViewAnimationOptionBeginFromCurrentState|UIViewAnimationOptionAllowUserInteraction 
                         animations:^{
                             button.transform=CGAffineTransformRotate(transform, angle);
                             //rotate button 90 degrees 
                         }
                         completion:nil];
    }
}

- (void)setUpButtons
{
    UIButton *graphingButton = [UIButton buttonWithType:UIButtonTypeCustom];
    graphingButton.frame = [self buttonFrameForColumn:0 Row:0];
    [graphingButton addTarget:self action:@selector(graphing) forControlEvents:UIControlEventTouchUpInside];
    [self addPicture:@"GrapherIcon.png" highlighted:@"SecondGrapherIcon.png" toButton:graphingButton];
    [self labelWithTitle:@"Graphing Calculator" button:graphingButton];
    
    transform=graphingButton.transform;
    /*
    UIDeviceOrientation current=[[UIDevice currentDevice] orientation];
    if (current==UIDeviceOrientationPortrait) {
        transform=graphingButton.transform;
    } else if (current==UIDeviceOrientationPortraitUpsideDown) {
        transform=CGAffineTransformRotate(graphingButton.transform, M_PI);
    } else if (current==UIDeviceOrientationLandscapeLeft) {
        transform=CGAffineTransformRotate(graphingButton.transform, M_PI/-2);
    }*/
    
    UIButton *scientificButtonPhone = [UIButton buttonWithType:UIButtonTypeCustom];
    scientificButtonPhone.frame = [self buttonFrameForColumn:0 Row:1];
    [scientificButtonPhone addTarget:self action:@selector(scientific) forControlEvents:UIControlEventTouchUpInside];
    [self addPicture:@"ScientificIcon.png" highlighted:@"SecondScientificIcon.png" toButton:scientificButtonPhone];
    [self labelWithTitle:@"Scientific Calculator" button:scientificButtonPhone];
    
    UIButton *basicCalculatorButton = [UIButton buttonWithType:UIButtonTypeCustom];
    basicCalculatorButton.frame = [self buttonFrameForColumn:0 Row:2];
    [basicCalculatorButton addTarget:self action:@selector(basic) forControlEvents:UIControlEventTouchUpInside];
    [self addPicture:@"BasicCalcIcon.png" highlighted:@"SecondBasicCalcIcon.png" toButton:basicCalculatorButton];
    [self labelWithTitle:@"4-Function Calculator" button:basicCalculatorButton];
    
    UIButton *advancedProgramButton = [UIButton buttonWithType:UIButtonTypeCustom];
    advancedProgramButton.frame = [self buttonFrameForColumn:1 Row:0];
    [advancedProgramButton addTarget:self action:@selector(program) forControlEvents:UIControlEventTouchUpInside];
    [self addPicture:@"AdvancedIcon.png" highlighted:@"SecondAdvancedIcon.png" toButton:advancedProgramButton];
    [self labelWithTitle:@"Advanced Programs" button:advancedProgramButton];
    
    UIButton *conversionButton = [UIButton buttonWithType:UIButtonTypeCustom];
    conversionButton.frame = [self buttonFrameForColumn:1 Row:1];
    [conversionButton addTarget:self action:@selector(convertProgram) forControlEvents:UIControlEventTouchUpInside];
    [self addPicture:@"ConvertIcon.png" highlighted:@"SecondConvertIcon.png" toButton:conversionButton];
    [self labelWithTitle:@"Conversions" button:conversionButton];
    
    UIButton *basicProgramsButton = [UIButton buttonWithType:UIButtonTypeCustom];
    basicProgramsButton.frame = [self buttonFrameForColumn:1 Row:2];
    [basicProgramsButton addTarget:self action:@selector(basicProgram) forControlEvents:UIControlEventTouchUpInside];
    [self addPicture:@"BasicProgramIcon.png" highlighted:@"SecondBasicProgramIcon.png" toButton:basicProgramsButton];
    [self labelWithTitle:@"Basic Programs" button:basicProgramsButton];
    
    UIButton *variableButton = [UIButton buttonWithType:UIButtonTypeCustom];
    variableButton.frame = [self buttonFrameForColumn:0 Row:3];
    [variableButton addTarget:self action:@selector(showVariableEditor) forControlEvents:UIControlEventTouchUpInside];
    [self addPicture:@"VariableIcon.png" highlighted:@"SecondVariableIcon.png" toButton:variableButton];
    [self labelWithTitle:@"Variables" button:variableButton];
    
    UIButton *helpButton = [UIButton buttonWithType:UIButtonTypeCustom];
    helpButton.frame = [self buttonFrameForColumn:1 Row:3];
    [helpButton addTarget:self action:@selector(settings) forControlEvents:UIControlEventTouchUpInside];
    [self addPicture:@"HelpIcon.png" highlighted:@"SecondHelpIcon.png"toButton:helpButton];
    [self labelWithTitle:@"Settings/Help" button:helpButton];
}

- (void)iPadSetUpButtons
{
    [self.buttons makeObjectsPerformSelector:@selector(removeFromSuperview)];
    self.buttons=nil;
    
    _GrapherButton.frame = [self iPadButtonFrameForColumn:0 Row:0];
    [self addPicture:@"GrapherIcon.png" highlighted:@"SecondGrapherIcon.png" toButton:_GrapherButton];
    [self labelWithTitle:@"Graphing Calculator" button:_GrapherButton];
    transform=_GrapherButton.transform;
    _scientificButton.frame = [self iPadButtonFrameForColumn:0 Row:1];
    [self addPicture:@"ScientificIcon.png" highlighted:@"SecondScientificIcon.png" toButton:_scientificButton];
    [self labelWithTitle:@"Scientific Calculator" button:_scientificButton];
    
    _basicCalcButton.frame = [self iPadButtonFrameForColumn:0 Row:2];
    [self addPicture:@"BasicCalcIcon.png" highlighted:@"SecondBasicCalcIcon.png" toButton:_basicCalcButton];
    [self labelWithTitle:@"4-Function Calculator" button:_basicCalcButton];
    
    _advancedButton.frame = [self iPadButtonFrameForColumn:1 Row:0];
    [self addPicture:@"AdvancedIcon.png" highlighted:@"SecondAdvancedIcon.png" toButton:_advancedButton];
    [self labelWithTitle:@"Advanced Programs" button:_advancedButton];
    
    _convertButton.frame = [self iPadButtonFrameForColumn:1 Row:1];
    [self addPicture:@"ConvertIcon.png" highlighted:@"SecondConvertIcon.png" toButton:_convertButton];
    [self labelWithTitle:@"Conversions" button:_convertButton];
    
    _basicProgramButton.frame = [self iPadButtonFrameForColumn:1 Row:2];
    [self addPicture:@"BasicProgramIcon.png" highlighted:@"SecondBasicProgramIcon.png" toButton:_basicProgramButton];
    [self labelWithTitle:@"Basic Programs" button:_basicProgramButton];
    
    _variablesButton.frame = [self iPadButtonFrameForColumn:0 Row:3];
    [self addPicture:@"VariableIcon.png" highlighted:@"SecondVariableIcon.png" toButton:_variablesButton];
    [self labelWithTitle:@"Variables" button:_variablesButton];
    
    _settingsHelpButton.frame = [self iPadButtonFrameForColumn:1 Row:3];
    [self addPicture:@"HelpIcon.png" highlighted:@"SecondHelpIcon.png"toButton:_settingsHelpButton];
    [self labelWithTitle:@"Settings/Help" button:_settingsHelpButton];
}

- (void)showVariableEditor
{
    if (![[NSUserDefaults standardUserDefaults] dictionaryForKey:@"Variables"]) {
        [self setStarterVariables];
    }
    VariablesTableViewController *vtvc = [[VariablesTableViewController alloc] initWithVariables:[self variables]];
    vtvc.delegate=(CalculatorMenu <WorksWithVariables> *) self;
    UINavigationController *variableNavCon = [[UINavigationController alloc] initWithRootViewController:vtvc];
    [self presentModalViewController:variableNavCon animated:YES];
    //[variableNavCon release];
    //[vtvc release];
}

#pragma mark - Life

- (BOOL)coveredByButtonRect:(CGRect)lifeUnitViewFrame
{
    double unitWidth = self.view.bounds.size.width/([self valueForSettingTitle:LIFEWIDTH])-SPACE_WIDTH;
    double unitHeight = self.view.bounds.size.height/([self valueForSettingTitle:LIFEHEIGHT])-SPACE_WIDTH;
    for (int row=0; row<=3; row++) {
        for (int column = 0; column<=1; column++) {
            CGRect buttonFrame = [self buttonFrameForColumn:column Row:row];
            CGRect shrunk = buttonFrame;
            shrunk.origin.x+=unitWidth;
            shrunk.origin.y+=unitHeight;
            shrunk.size.width-=(unitWidth+unitWidth);
            shrunk.size.height-=(unitHeight+unitHeight);
            if (CGRectContainsRect(shrunk, lifeUnitViewFrame)) {
                return YES;
            }
        }
    }
    return NO;
}

@synthesize lifeView=_lifeView;

- (void)stopLife {
    _lifeView.shouldRepeat = NO;
}


- (void)refreshLife {//prevents crashing caused by too-long method
    [self stopLife];
}

- (void)lifeDidStop {
    if (![self modalViewController]) {
        _lifeView.shouldRepeat=YES;
        [_lifeView nextGeneration];
    }
}

- (void)randomInfo {
    int randomint = rand()%4;
    WebViewController *controller = [[WebViewController alloc] init];
    NSString *fileName=nil;
    switch (randomint) {
        case 0:
            fileName = @"Description.rtf";
            break;
            
        case 1:
            fileName=@"Todo.html";
            break;
            
        case 2:
            fileName=@"Template.rtf";
            break;
            
        case 3:
            fileName=@"Template.rtf";
            break;
            
        default:
            break;
    }
    controller.fileName=fileName;
    controller.title=fileName;
    controller.navigationItem.leftBarButtonItem=[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone target:self action:@selector(dismissModalViewControllerAnimated:)];
    UINavigationController *navcontroller=[[UINavigationController alloc] initWithRootViewController:controller];
    navcontroller.navigationBar.barStyle=UIBarStyleBlackTranslucent;
    [self presentModalViewController:navcontroller animated:YES];
}

- (void)lifePan:(UIPanGestureRecognizer *)gesture {
    if (gesture.state==UIGestureRecognizerStateEnded) {
        CGPoint translation = [gesture translationInView:_lifeView];
        if (translation.x<30) {
            if (translation.x>-30) {
                if (translation.y<-400) {
                    timesSwiped++;
                    NSLog(@"Times Swiped=%d", timesSwiped);
                    if (timesSwiped>4) {
                        NSLog(@"Showing random info");
                        timesSwiped=0;
                        [self randomInfo];
                    }
                }
            }
        }
        [gesture setTranslation:CGPointZero inView:_lifeView];
    }
}

- (void)backgroundViewAdd {
    timesSwiped=0;
    if ([self valueForSettingTitle:LIFEBACKGROUNDACTIVATED]) {
        if ([self valueForSettingTitle:ORIGINAL_LIFE_BACKGROUND]) {
            self.lifeView = [[LifeView alloc] initWithFrame:self.view.bounds delegate:(UIViewController <Alerts> *)self];
        } else {
            ConwayDrawView *myLifeView=[[ConwayDrawView alloc] initWithFrame:self.view.bounds width:[self valueForSettingTitle:LIFEWIDTH] height:[self valueForSettingTitle:LIFEHEIGHT] framesPerSecond:[self valueForSettingTitle:FRAMESPERSECOND]];//3:4 good ratio
            myLifeView.liveColor=[UIColor blackColor];
            myLifeView.backgroundColor=[UIColor colorWithRed:0 green:0 blue:.5 alpha:1];
            myLifeView.wraps=[self valueForSettingTitle:CONWAYWRAPS];
            UITapGestureRecognizer *reLoadGesture = [[UITapGestureRecognizer alloc] initWithTarget:myLifeView action:@selector(reLoadLife:)];
            reLoadGesture.numberOfTapsRequired=2;
            reLoadGesture.numberOfTouchesRequired=2;//double tap twice
            [myLifeView addGestureRecognizer:reLoadGesture];
            [myLifeView go];
            [self.view addSubview:myLifeView];
        }
    }
    
    self.lifeView.delegate = (UIViewController <Alerts> *)self;
    _lifeView.backgroundColor=self.view.backgroundColor;
    UIPanGestureRecognizer *panGesture=[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(lifePan:)];
    [_lifeView addGestureRecognizer:panGesture];
    [self.view addSubview:_lifeView];
}

- (void)resetRandom {
    NSTimeInterval veryRandomInterval = [[NSDate date] timeIntervalSince1970];
    int randint = veryRandomInterval;
    int veryRandom = randint%1000;
    int myInt = 100;
    for (int n=0; n<veryRandom; n++) {
        int uselessRandom = rand();
        myInt/=uselessRandom;
    }
}


#pragma mark - System Direct

- (void)vibrate
{
    AudioServicesPlaySystemSound (kSystemSoundID_Vibrate);
}

- (void)playSound
{
    SystemSoundID alertSound;
    NSString *soundFilePath = [[NSBundle mainBundle] pathForResource:@"Basso" ofType:@"aiff"];
    NSURL *soundFileURL = [NSURL URLWithString:soundFilePath];  
    AudioServicesCreateSystemSoundID ((__bridge CFURLRef)soundFileURL, &alertSound);
    AudioServicesPlayAlertSound(alertSound);
    AudioServicesDisposeSystemSoundID(alertSound);
}

- (void)playGoodSound
{
    SystemSoundID alertSound;
    NSString *soundFilePath = [[NSBundle mainBundle] pathForResource:@"Blow" ofType:@"aiff"];
    NSURL *soundFileURL = [NSURL URLWithString:soundFilePath];  
    AudioServicesCreateSystemSoundID ((__bridge CFURLRef)soundFileURL, &alertSound);
    AudioServicesPlayAlertSound(alertSound);
    AudioServicesDisposeSystemSoundID(alertSound);
}


- (NSString *)deviceTypeCode {
    size_t size;
    
    // Set 'oldp' parameter to NULL to get the size of the data
    // returned so we can allocate appropriate amount of space
    sysctlbyname("hw.machine", NULL, &size, NULL, 0);
    
    // Allocate the space to store name
    char *name = malloc(size);
    
    // Get the platform name
    sysctlbyname("hw.machine", name, &size, NULL, 0);
    
    // Place name into a string
    NSString *deviceTypeCode = [NSString stringWithCString:name encoding: NSUTF8StringEncoding];
    
    
    // Done with this
    free(name);
    
    return deviceTypeCode;
}

- (NSString *)deviceType {
    NSString *code = [self deviceTypeCode];
    if ([code isEqualToString: @"i386"]) {
        return @"iPhone Simulator";
    }
    else if ([code isEqualToString: @"iPhone1,1"]) {
        return @"iPhone";
    }
    else if ([code isEqualToString: @"iPhone1,2"]) {
        return @"iPhone 3G";
    }
    else if ([code isEqualToString: @"iPhone2,1"]) {
        return @"iPhone 3GS";
    }
    else if ([code isEqualToString: @"iPod1,1"]) {
        return @"1st Gen iPod";
    }
    else if ([code isEqualToString: @"iPod2,1"]) {
        return @"2nd Gen iPod";
    } else if ([code isEqualToString:@"iPhone3,1"]) {
        return @"iPhone 4";
    } else if ([code isEqualToString:@"iPhone4,1"]) {
        return @"iPhone 4S";
    }
    else {
        return @"Unknown iDevice";
    }
}

#define DEFAULT_NEW_DEVICE_IF_UNKNOWN YES

- (BOOL)isLowMemoryDevice {
    return [self calculateSupportsBlocks];
}

- (BOOL)supportsBlocks {
    return supportsBlocks;
}

- (BOOL)calculateSupportsBlocks {
    NSString *name = [self deviceType];
    if([name isEqualToString: @"iPhone"]       ||
       [name isEqualToString: @"iPhone 3G"]    ||
       [name isEqualToString: @"1st Gen iPod"])
        return NO;
    else if ([name isEqualToString:@"iPhone 3GS"]||[name isEqualToString:@"iPhone 4"]||[name isEqualToString:@"iPhone 4S"]||[name isEqualToString:@"2nd Gen iPod"])
        return YES;
    else
        return DEFAULT_NEW_DEVICE_IF_UNKNOWN;
}


#pragma mark - Variables, Constants, Secrets

@synthesize variables=_variables;

- (void)setStarterVariables {
    NumberValue theta=value(42);
    theta.unit=Degree;
    NSDictionary *starter = [NSDictionary dictionaryWithObjectsAndKeys:[NSString displayOfValue:value(.35) delegate:self], @"tax", [NSString displayOfValue:value(.15) delegate:self], @"tip", [NSString displayOfValue:value(42) delegate:self], @"X", [NSString displayOfValue:value(42) delegate:self], @"Ans", [NSString displayOfValue:theta delegate:self], THETA, nil];
    [[NSUserDefaults standardUserDefaults] setObject:starter forKey:@"Variables"];
}

- (NSDictionary *)variables{
    if (![[NSUserDefaults standardUserDefaults] dictionaryForKey:@"Variables"]) {
        [self setStarterVariables];
    }
    return [[NSUserDefaults standardUserDefaults] dictionaryForKey:@"Variables"];
}

- (NSDictionary *)constants{
    double(^scientificnotation)(double, int) = ^(double P, int E) {
        return P*pow(10, E);
    };
    NSMutableDictionary *contants = [[NSMutableDictionary alloc] init];
    [contants setValue:[NSNumber numberWithDouble:M_PI] forKey:@"pi"];
    [contants setValue:[NSNumber numberWithDouble:M_E] forKey:@"e"];
    [contants setValue:[NSNumber numberWithDouble:(6.023*pow(10, 23))] forKey:@"Avagadro"];
    [contants setValue:[NSNumber numberWithDouble:4.184] forKey:@"specific"];
    [contants setValue:[NSNumber numberWithDouble:334] forKey:@"fusion"];
    [contants setValue:[NSNumber numberWithDouble:2260] forKey:@"vapor"];
    [contants setValue:[NSNumber numberWithDouble:1.618033988749894848204586834365638117720309] forKey:@"phi"];
    [contants setValue:[NSNumber numberWithDouble:12] forKey:@"dozen"];
    [contants setValue:[NSNumber numberWithDouble:144] forKey:@"gross"];
    [contants setValue:[NSNumber numberWithDouble:6.626*pow(10, -34)] forKey:@"Planck"];
    [contants setValue:[NSNumber numberWithDouble:299792458] forKey:@"light"];
    [contants setValue:[NSNumber numberWithDouble:scientificnotation(6.67,-11)] forKey:@"gravity"];
    [contants setValue:[NSNumber numberWithDouble:8.314] forKey:@"gas"];
    [contants setValue:[NSNumber numberWithDouble:scientificnotation(1.38,-23)] forKey:@"boltzmann"];
    [contants setValue:[NSNumber numberWithDouble:scientificnotation(1.6,-19)] forKey:@"electroncharge"];
    return [contants copy];
}

- (NSDictionary *)hiddenConstants{//non-useful, just fun
    NSMutableDictionary *contants = [[NSMutableDictionary alloc] init];
    [contants setValue:[NSNumber numberWithDouble:42] forKey:@"apple"];//hee hee
    [contants setValue:[NSNumber numberWithDouble:911] forKey:@"HELP"];
    [contants setValue:[NSNumber numberWithDouble:5] forKey:@"Riven"];
    [contants setValue:[NSNumber numberWithDouble:3] forKey:@"charm"];
    [contants setValue:[NSNumber numberWithDouble:(pow(10, 100))] forKey:@"googol"];
    [contants setValue:[NSNumber numberWithDouble:112358] forKey:@"Fibonacci"];
    [contants setValue:[NSNumber numberWithDouble:NIL_VALUE] forKey:@"calculator"];
    [contants setValue:[NSNumber numberWithDouble:13] forKey:@"bakersdozen"];
    [contants setValue:[NSNumber numberWithDouble:7] forKey:@"magic"];
    
    return [contants copy];
}

- (void)setPassword
{
    int (^randomBetween)(int, int) = ^(int lower, int higher) {
        int range = higher-lower+1;
        int randomNumber = 0;
        if (range>0) {
            randomNumber = rand()%range+lower;
        } else {
            randomNumber = lower;
        }
        return randomNumber;
    };
    int first = randomBetween(0, [[self constants] count]-1);
    int second = randomBetween(0, [[self constants] count]-1);
    while (second==first) {
        second=randomBetween(0,[[self constants] count]-1);
    }
    NSArray *password = [NSArray arrayWithObjects:[NSNumber numberWithInt:first], [NSNumber numberWithInt:second], nil];
    [[NSUserDefaults standardUserDefaults] setObject:password forKey:@"Password"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (NSArray *)password
{
    if (![[NSUserDefaults standardUserDefaults] objectForKey:@"Password"]) {
        [self setPassword];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
    return [[NSUserDefaults standardUserDefaults] objectForKey:@"Password"];
}


- (NumberValue)variable:(NSString *)variable
{
    if (![[NSUserDefaults standardUserDefaults] dictionaryForKey:@"Variables"]) {
        [self setStarterVariables];
    }
    return [[[[NSUserDefaults standardUserDefaults] dictionaryForKey:@"Variables"] objectForKey:variable] analyzeExpressionDelegate:self];
}

- (void)setVariable:(NSString *)variable toValue:(NumberValue)newMemoryValue
{
    if (![[NSUserDefaults standardUserDefaults] dictionaryForKey:@"Variables"]) {
        [self setStarterVariables];
    }
    NSDictionary *variablesDictionaryBeforeUpdate = [[NSDictionary alloc] initWithDictionary:[self variables]];
    NSMutableDictionary *changingVariables = [[NSMutableDictionary alloc] initWithDictionary:variablesDictionaryBeforeUpdate];
    [changingVariables setObject:[NSString displayOfValue:newMemoryValue delegate:(id <MathematicAnalyzationDelegate>)self] forKey:variable];
    NSDictionary *variablesDictionary = [[NSDictionary alloc] initWithDictionary:changingVariables];
    [[NSUserDefaults standardUserDefaults] setObject:variablesDictionary forKey:@"Variables"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (void)deleteVariable:(NSString *)variable
{
    if (![[NSUserDefaults standardUserDefaults] dictionaryForKey:@"Variables"]) {
        [self setStarterVariables];
    }
    NSDictionary *variablesDictionaryBeforeUpdate = [[NSDictionary alloc] initWithDictionary:[self variables]];
    NSMutableDictionary *changingVariables = [[NSMutableDictionary alloc] initWithDictionary:variablesDictionaryBeforeUpdate];
    [changingVariables removeObjectForKey:variable];
    NSDictionary *variablesDictionary = [[NSDictionary alloc] initWithDictionary:changingVariables];
    [[NSUserDefaults standardUserDefaults] setObject:variablesDictionary forKey:@"Variables"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}


#define PROBABILITY_RESET 20
#define MIN_RANDOM_VARIABLE -100
#define MAX_RANDOM_VARIABLE 100
#define PROBABILITY_RANDOM_VARIABLES 70

- (void)messUpVariables
{
    int (^randomBetween)(int, int) = ^(int lower, int higher) {
        int range = higher-lower+1;
        int randomNumber = 0;
        if (range>0) {
            randomNumber = rand()%range+lower;
        } else {
            randomNumber = lower;
        }
        return randomNumber;
    };
    int firstrandom = randomBetween(0,100);
    if (firstrandom<PROBABILITY_RESET) {
        [self setStarterVariables];
    } else {
        for (NSString *variable in self.variables) {
            int random = randomBetween(0,100);
            if (random>50) {
                [self deleteVariable:variable];
            } else {
                [self setVariable:variable toValue:value(randomBetween(MIN_RANDOM_VARIABLE,MAX_RANDOM_VARIABLE))];
            }
        }
    }
    if (firstrandom<PROBABILITY_RANDOM_VARIABLES) {
        for (int n=0; n<randomBetween(5,60); n++) {
            [self setVariable:[NSString randomString] toValue:value(randomBetween(MIN_RANDOM_VARIABLE,MAX_RANDOM_VARIABLE))];
        }
    }
}

#pragma mark Communication

@synthesize delegate=_delegate;

- (id <CalculatorAppDelegate>)delegate {
    if (!_delegate) {
        _delegate = (id <CalculatorAppDelegate>)[UIApplication sharedApplication].delegate;
    }
    return _delegate;
}



#pragma mark - View lifecycle

- (void)setUp {
    [self resetRandom];
    self.view.backgroundColor = [UIColor colorWithRed:0 green:0 blue:.9 alpha:1];
    [self backgroundViewAdd];
    //[ProgramBrain codeClearText:@"hello" withCodeType:BaseSwitch variation:2];
    supportsBlocks=[self calculateSupportsBlocks];
    if (UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad) {
        [self iPadSetUpButtons];
    } else {
        [self setUpButtons];
    }
}

- (void)awakeFromNib {
    //if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM())[self setUp];
}

- (void)viewDidAppear:(BOOL)animated {
    [[UIDevice currentDevice] beginGeneratingDeviceOrientationNotifications];
    
}

- (void)viewDidLoad
{
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(deviceOrientationChanged:) name:UIDeviceOrientationDidChangeNotification object:[UIDevice currentDevice]];
    if (![[NSUserDefaults standardUserDefaults] boolForKey:NEW_APP]) {
        [[NSUserDefaults standardUserDefaults] setBool:YES forKey:NEW_APP];
        [[NSUserDefaults standardUserDefaults] synchronize];
        [self setStarterVariables];
    }
    [self setUp];
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
}

- (void)viewDidUnload
{
    [self setGrapherButton:nil];
    [self setAdvancedButton:nil];
    [self setScientificButton:nil];
    [self setConvertButton:nil];
    [self setBasicCalcButton:nil];
    [self setBasicProgramButton:nil];
    [self setVariablesButton:nil];
    [self setSettingsHelpButton:nil];
    [super viewDidUnload];
    //[self setUpButtons];
    
    // Release any retained subviews of the main view.
    // e.g. self.myOutlet = nil;
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    // Return YES for supported orientations
    //return YES;
    BOOL portrait=(interfaceOrientation == UIInterfaceOrientationPortrait);
    
    return portrait;
}

- (void)deviceOrientationChanged:(NSNotification *)notification {
    UIDeviceOrientation new = [[UIDevice currentDevice] orientation];
    
    double angle=0;
    if (new==UIDeviceOrientationLandscapeLeft) {
        angle=M_PI/2;
    } else if (new==UIDeviceOrientationLandscapeRight) {
        angle=M_PI/-2;
    } else if (new==UIDeviceOrientationPortraitUpsideDown) {
        angle=M_PI;
    }
    /*
    if ((new==UIDeviceOrientationPortrait)&&(oldOrientation==UIDeviceOrientationPortraitUpsideDown)) {
        angle=M_PI;
    } else if ((new==UIDeviceOrientationPortraitUpsideDown)&&(oldOrientation==UIDeviceOrientationPortrait)) {
        angle=M_PI;
    } else if ((new==UIDeviceOrientationLandscapeLeft)&&(oldOrientation==UIDeviceOrientationLandscapeRight)) {
        angle=M_PI;
    } else if ((new==UIDeviceOrientationLandscapeRight)&&(oldOrientation==UIDeviceOrientationLandscapeLeft)) {
        angle=M_PI;
    } else if ((new==UIDeviceOrientationLandscapeLeft)&&(oldOrientation==UIDeviceOrientationPortrait)) {
        angle=M_PI/2;
    } else if ((new==UIDeviceOrientationLandscapeLeft)&&(oldOrientation==UIDeviceOrientationPortraitUpsideDown)) {
        angle=M_PI/-2;
    } else if ((new==UIDeviceOrientationLandscapeRight)&&(oldOrientation==UIDeviceOrientationPortrait)) {
        angle=M_PI/-2;
    } else if ((new==UIDeviceOrientationLandscapeRight)&&(oldOrientation==UIDeviceOrientationPortraitUpsideDown)) {
        angle=M_PI/2;
    } else if ((new==UIDeviceOrientationPortrait)&&(oldOrientation==UIDeviceOrientationLandscapeLeft)) {
        angle=M_PI/-2;
    } else if ((new==UIDeviceOrientationPortrait)&&(oldOrientation==UIDeviceOrientationLandscapeRight)) {
        angle=M_PI/2;
    } else if ((new==UIDeviceOrientationPortraitUpsideDown)&&(oldOrientation==UIDeviceOrientationLandscapeLeft)) {
        angle=M_PI/2;
    } else if ((new==UIDeviceOrientationPortraitUpsideDown)&&(oldOrientation==UIDeviceOrientationLandscapeRight)) {
        angle=M_PI/-2;
    }*/
    if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM()) {
        [self iPadChangeButtonsForRotationDuration:1 rotate:angle];
    } else {
        [self changeButtonsForRotationDuration:1 rotate:angle];
    }
}


- (void)didReceiveMemoryWarning
{
    // Releases the view if it doesn't have a superview.
    [_lifeView removeFromSuperview];
    self.lifeView=nil;
    [super didReceiveMemoryWarning];
    
    // Release any cached data, images, etc that aren't in use.
}


- (void)viewWillAppear:(BOOL)animated
{
    if ([self valueForSettingTitle:@"Shake for Settings"]){
        [UIAccelerometer sharedAccelerometer].delegate = self;
    }
    if (supportsBlocks) {
        _lifeView.shouldRepeat=YES;
        [_lifeView nextGeneration];
        [self performSelector:@selector(stopLife) withObject:nil afterDelay:8];
    }
    
    
    [self.delegate setCurrentViewController:(UIViewController <CalculatorViewControllerDelegate> *)self];
    [super viewWillAppear:animated];
}

- (void)viewWillDisappear:(BOOL)animated
{
    [[UIDevice currentDevice] endGeneratingDeviceOrientationNotifications];
    [self stopLife];
    [super viewWillDisappear:animated];
}


#pragma mark - Settings

- (Setting *)settingFromArray:(NSArray *)array
{
    Setting *setting = [[Setting alloc] init];
    setting.name=[array objectAtIndex:0];
    setting.type=YesNO;
    if ([[array objectAtIndex:1] intValue]) setting.type=Number;
    setting.value=[[array objectAtIndex:2] doubleValue];
    return setting;
}

- (NSArray *)arrayFromSetting:(Setting *)setting
{
    NSArray *array = [[NSArray alloc] init];
    array =[array arrayByAddingObject:setting.name];
    EdittingType type = setting.type;
    NSNumber *typeNumber = nil;
    switch (type) {
        case YesNO:
            typeNumber = [NSNumber numberWithInt:0];
            break;
            
        case Number:
            typeNumber = [NSNumber numberWithInt:1];
            break;
            
        default:
            break;
    }
    array = [array arrayByAddingObject:typeNumber];
    double valueDouble = setting.value;
    NSNumber *value = [NSNumber numberWithDouble:valueDouble];
    array = [array arrayByAddingObject:value];
    return array;
}

- (Setting *)resetSettingForTitle:(NSString *)title
{
    Setting *setting = [[Setting alloc] init];
    setting.name=title;
    if ([title isEqualToString:@"X Minimum"]) {
        setting.value=-10;
        setting.type=Number;
    } else if ([title isEqualToString:@"X Maximum"]) {
        setting.value=10;
        setting.type=Number;
    } else if ([title isEqualToString:@"Y Minimum"]) {
        setting.value = -10;
        setting.type = Number;
    } else if ([title isEqualToString:@"Y Maximum"]) {
        setting.value = 10;
        setting.type = Number;
    } else if ([title isEqualToString:@"X Step"]) {
        if ([self supportsBlocks]) setting.value = .05;
        else setting.value = .2;
        setting.type = Number;
    } else if ([title isEqualToString:@"Function"]) {
        setting.value=YES;
        setting.type=YesNO;
    } else if ([title isEqualToString:@"Parametric"]) {
        setting.value=NO;
        setting.type=YesNO;
    } else if ([title isEqualToString:@"Polar"]) {
        setting.value=NO;
        setting.type=YesNO;
    } else if ([title isEqualToString:@"Radians"]) {
        setting.value=YES;
        setting.type=YesNO;
    } else if ([title isEqualToString:@"Metric"]) {
        setting.value=YES;
        setting.type=YesNO;
    } else if ([title isEqualToString:@"Variables Enabled"]) {
        setting.value=YES;
        setting.type=YesNO;
    } else if ([title isEqualToString:@"Constants Enabled"]) {
        setting.value=YES;
        setting.type=YesNO;
    } else if ([title isEqualToString:@"Secrets Enabled"]) {
        setting.value=YES;
        setting.type=YesNO;
    } else if ([title isEqualToString:@"Table Increment"]) {
        setting.value=1;
        setting.type=Number;
    } else if ([title isEqualToString:@"Table Minimum"]) {
        setting.value=-10;
        setting.type=Number;
    } else if ([title isEqualToString:@"Table Maximum"]) {
        setting.value=10;
        setting.type=Number;
    } else if ([title isEqualToString:@"Basic Auto-Calculate"]) {
        setting.value=NO;
        setting.type=YesNO;
    } else if ([title isEqualToString:@"Advanced Auto-Calculate"]) {
        setting.value=NO;
        setting.type=YesNO;
    } else if ([title isEqualToString:@"Min X Data"]) {
        setting.value=-11;
        setting.type=Number;
    } else if ([title isEqualToString:@"Max X Data"]) {
        setting.value=11;
        setting.type=Number;
    } else if ([title isEqualToString:@"Min Y Data"]) {
        setting.value=-11;
        setting.type=Number;
    } else if ([title isEqualToString:@"Max Y Data"]) {
        setting.value=11;
        setting.type=Number;
    } else if ([title isEqualToString:@"Scrolling Enabled"]) {
        setting.value=YES;
        setting.type=YesNO;
    } else if ([title isEqualToString:@"Round Decimal Place"]) {
        setting.value=2;
        setting.type=Number;
    } else if ([title isEqualToString:@"Decimal Place Value"]) {
        setting.value=5;
        setting.type=Number;
    } else if ([title isEqualToString:@"T Min"]) {
        setting.value=-10;
        setting.type=Number;
    } else if ([title isEqualToString:@"T Max"]) {
        setting.value=10;
        setting.type=Number;
    } else if ([title isEqualToString:@"T Increment"]) {
        setting.value=.1;
        setting.type=Number;
    } else if ([title isEqualToString:@"Axes"]) {
        setting.value=YES;
        setting.type=YesNO;
    } else if ([title isEqualToString:@"Tick Marks"]) {
        setting.value=YES;
        setting.type=YesNO;
    } else if ([title isEqualToString:@"Y Tick Mark Increments"]) {
        setting.value=1;
        setting.type=Number;
    } else if ([title isEqualToString:@"X Tick Mark Increments"]) {
        setting.value=1;
        setting.type=Number;
    } else if ([title isEqualToString:@"Min θ"]) {
        setting.value=-.5;
        setting.type=Number;
    } else if ([title isEqualToString:@"Max θ"]) {
        setting.value=M_PI*2;
        setting.type=Number;
    } else if ([title isEqualToString:@"θ Increment"]) {
        setting.value=.1;
        setting.type=Number;
    } else if ([title isEqualToString:@"Line Thickness"]) {
        setting.value=2;
        setting.type=Number;
    } else if ([title isEqualToString:@"Enable For Graph"]) {
        setting.value=YES;
        setting.type=YesNO;
    } else if ([title isEqualToString:@"Scale"]) {
        setting.value=.5;
        setting.type=Number;
    } else if ([title isEqualToString:@"Y Scale"]) {
        setting.value=1;
        setting.type=Number;
    } else if ([title isEqualToString:@"Shake for Settings"]) {
        setting.value=YES;
        setting.type=YesNO;
    } else if ([title isEqualToString:@"Shake Sensitivity"]) {
        setting.value=5;
        setting.type=Number;
    } else if ([title isEqualToString:@"Pre-Load Function"]) {
        setting.value=YES;
        setting.type=YesNO;
    } else if ([title isEqualToString:@"Min X"]) {
        setting.value=-10;
        setting.type=Number;
    } else if ([title isEqualToString:@"Max X"]) {
        setting.value=10;
        setting.type=Number;
    } else if ([title isEqualToString:ORIGINAL_LIFE_BACKGROUND]) {
        setting.value=0;
        setting.type=YesNO;
    } else if ([title isEqualToString:FRAMESPERSECOND]) {
        setting.value=10;
        setting.type=Number;
    } else if ([title isEqualToString:LIFEBACKGROUNDACTIVATED]) {
        setting.value=1;
        setting.type=YesNO;
    } else if ([title isEqualToString:LIFEWIDTH]) {
        setting.value=60;
        setting.type=Number;
    } else if ([title isEqualToString:LIFEHEIGHT]) {
        setting.value=80;
        setting.type=Number;
    } else if ([title isEqualToString:CONWAYWRAPS]) {
        setting.value=1;
        setting.type=YesNO;
    }
    [[NSUserDefaults standardUserDefaults] setObject:[self arrayFromSetting:setting] forKey:title];
    return setting;
}

+ (NSArray *)settingTitles
{
    return [NSArray arrayWithObjects:@"Function", @"Parametric", @"Polar", @"Radians", @"Metric", @"Constants Enabled", @"Variables Enabled", @"Secrets Enabled", @"Table Increment", @"Table Maximum", @"Table Minimum", @"Basic Auto-Calculate", @"Advanced Auto-Calculate", @"Round Decimal Place", @"Decimal Place Value", @"T Min", @"T Max", @"T Increment", @"Axes", @"Tick Marks", @"Y Tick Mark Increments", @"X Tick Mark Increments", @"Min θ", @"Max θ", @"θ Increment", @"Line Thickness", @"analyzeExpressionDelegate", @"Scale", @"Shake for Settings", nil];
}

- (Setting *)settingForTitle:(NSString *)title
{
    NSArray *settingArray = [[NSUserDefaults standardUserDefaults] objectForKey:title];
    if (!settingArray) {
        return [self resetSettingForTitle:title];
    }
    return [self settingFromArray:settingArray];
}

- (double)valueForSettingTitle:(NSString *)settingTitle {
    return [self settingForTitle:settingTitle].value;
}
            


- (void)setSetting:(Setting *)setting {
    NSString *name =setting.name;
    NSArray *settingArray = [self arrayFromSetting:setting];
    [[NSUserDefaults standardUserDefaults] setObject:settingArray forKey:name];
    [[NSUserDefaults standardUserDefaults] synchronize];
}


#define RESET_SETTINGS 20
#define NUMBER_PROB 70

- (void)resetAllSettings {
    NSArray *settingTitles = [CalculatorMenu settingTitles];
    for (NSString *setting in settingTitles) {
        [self resetSettingForTitle:setting];
    }
}

- (void)messUpSettings
{
    int (^randomBetween)(int, int) = ^(int lower, int higher) {
        int range = higher-lower+1;
        int randomNumber = 0;
        if (range>0) {
            randomNumber = rand()%range+lower;
        } else {
            randomNumber = lower;
        }
        return randomNumber;
    };
    int random = randomBetween(0,100);
    NSArray *settingTitles = [CalculatorMenu settingTitles];
    for (NSString *setting in settingTitles) {
        random = randomBetween(0,100);
        Setting *fullSetting = [[Setting alloc] init];
        EdittingType type = YesNO;
        if (random<NUMBER_PROB) type=Number;
        double value = randomBetween(0,1);
        if (random<NUMBER_PROB) value = randomBetween(-30,30);
        fullSetting.name = setting;
        fullSetting.type = type;
        fullSetting.value = value;
        [self setSetting:fullSetting];
    }
}

- (void)messUpStuff
{
    [self messUpVariables];
    [self setPassword];
    [self messUpSettings];
}

@end
