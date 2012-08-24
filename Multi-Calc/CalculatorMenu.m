//
//  CalculatorMenu.m
//  Calculator
//
//  Created by Lee Danilek on 8/23/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "CalculatorMenu.h"
#import "ProgramList.h"
#import "SettingsTableViewController.h"
#import "Variables.h"
#import "UIViewController+Convenience.h"

#import "Setting.h"

#define NEW_APP @"Multi-Calc is a new App"

static double angleForXY(double x, double y) {
    if (!x&&!y) {
        x=1;
    }
    double positiveX=x;
    double positiveY=y;
    if (positiveX<0) {
        positiveX*=-1;
    }
    if (positiveY<0) {
        positiveY*=-1;
    }
    double referenceAngle = atan(positiveY/positiveX);
    if (x<0) {
        if (y<0) {//III
            referenceAngle+=M_PI;
        } else {//II
            referenceAngle=M_PI-referenceAngle;
        }
    } else {
        if (y<0) {//IV
            referenceAngle=2*M_PI-referenceAngle;
        }
    }
    referenceAngle+=M_PI/2;
    referenceAngle*=-1;
    return referenceAngle;
}

@interface CalculatorMenu()

@property (weak, nonatomic) IBOutlet ConwayDrawView *conwayLifeView;

@property (strong, nonatomic) NSString *currentOption;

- (CGRect)buttonFrameForColumn:(unsigned int)column Row:(unsigned int)row;//column 0-1, row 0-3
@property (strong, nonatomic) NSArray *buttons;

@end

@implementation CalculatorMenu

@synthesize popularityTimer=_popularityTimer;
@synthesize currentOption=_currentOption;

+ (unsigned long long)timeSpentInOption:(NSString *)optionName {
    NSString *defaultKey = optionName;
    NSNumber *timeValue = [[NSUserDefaults standardUserDefaults] objectForKey:defaultKey];
    unsigned long long time = [timeValue unsignedLongLongValue];
    return time;
}

+ (void)setTime:(unsigned long long)time spentInOption:(NSString *)optionName {
    NSString *defaultKey = optionName;
    NSNumber *timeValue = [NSNumber numberWithUnsignedLongLong:time];
    [[NSUserDefaults standardUserDefaults] setObject:timeValue forKey:defaultKey];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

+ (NSSet *)options {
    return [NSSet setWithObjects:@"Scientific Calculator", @"Graphing Calculator", @"Advanced", @"BasicProgram", @"Convert", @"Basic Calculator from Menu", nil];//identifiers of segues
}

+ (void)addTime:(NSTimeInterval)time toOption:(NSString *)option {
    unsigned long long oldTime = [self timeSpentInOption:option];
    unsigned long long newTime = oldTime + (unsigned long long)time;
    [self setTime:newTime spentInOption:option];
}

@synthesize easterEggSwipeCount=_easterEggSwipeCount;


#pragma mark - Shake
@synthesize currentViewController=_currentViewController;

@synthesize histeresisExcited=_histeresisExcited;

- (double)sensitivity {
    double user=[Setting valueForSettingTitle:@"Shake Sensitivity"];//0-10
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
        if (!_histeresisExcited && L0AccelerationIsShaking(self.lastAcceleration, acceleration, [self sensitivity])) {
            _histeresisExcited = YES;
            
            /* SHAKE DETECTED. DO HERE WHAT I WANT. */
            [self.currentViewController performSegueWithIdentifier:@"Settings" sender:nil];
        } else if (_histeresisExcited && !L0AccelerationIsShaking(self.lastAcceleration, acceleration, 0.2)) {
            _histeresisExcited = NO;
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

#define OPTION_KEY @"option"
#define START_DATE_KEY @"start date"

- (void)updatePopularity:(NSTimer *)timer {
    NSMutableDictionary *info = timer.userInfo;
    NSDate *startDate = [info objectForKey:START_DATE_KEY];
    NSString *option = [info objectForKey:OPTION_KEY];
    NSDate *dateNow = [NSDate date];
    NSTimeInterval time = [dateNow timeIntervalSinceDate:startDate];
    [info setObject:dateNow forKey:START_DATE_KEY];
    [self.class addTime:(NSTimeInterval)time toOption:(NSString *)option];
}

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    if ([segue.identifier isEqualToString:@"Basic Calculator from Menu"]) {
        BasicViewController *basicViewController = segue.destinationViewController;
        self.currentViewController=basicViewController;
    } else if ([segue.identifier isEqualToString:@"Graphing Calculator"]) {
        UITabBarController *grapherTabBar = segue.destinationViewController;
        CalculatorBrain *brain = [[CalculatorBrain alloc] init];
        for (UIViewController *viewController in grapherTabBar.viewControllers) {
            UIViewController *controller = viewController;
            self.currentViewController=viewController;
            if ([viewController isKindOfClass:[UINavigationController class]]) {
                controller = [[(UINavigationController *)viewController viewControllers] lastObject];
            }
            if ([controller respondsToSelector:@selector(setBrain:)]) {
                [(id)controller setBrain:(id)brain];
            }
        }
    } else if ([segue.identifier isEqualToString:@"Scientific Calculator"]) {
        ScientificCalcController *scientific = segue.destinationViewController;
        self.currentViewController=scientific;
    } else if ([segue.identifier isEqualToString:@"Variables"]) {
        UINavigationController *nav = segue.destinationViewController;
        VariablesTableViewController *variables = [[nav viewControllers]objectAtIndex:0];
        if (![[NSUserDefaults standardUserDefaults] dictionaryForKey:@"Variables"]) {
            [Variables setStarterVariables];
        }
        variables.variableDictionary=[Variables variables];
        self.currentViewController=variables;
    } else if ([segue.identifier isEqualToString:@"Convert"]) {
        UINavigationController *nav = segue.destinationViewController;
        nav.navigationBar.barStyle = UIBarStyleBlackOpaque;
        ProgramList *list = [[nav viewControllers] lastObject];
        self.currentViewController=list;
        list.practical=YES;
        list.conversions=YES;
    } else if ([segue.identifier isEqualToString:@"Advanced"]) {
        UINavigationController *navcon = segue.destinationViewController;
        ProgramList *list = [[navcon viewControllers] lastObject];
        navcon.navigationBar.barStyle = UIBarStyleBlackOpaque;
        self.currentViewController=list;
        list.practical=NO;
        list.conversions=NO;
    } else if ([segue.identifier isEqualToString:@"BasicProgram"]) {
        UINavigationController *navcon = segue.destinationViewController;
        ProgramList *list = [[navcon viewControllers] lastObject];
        navcon.navigationBar.barStyle=UIBarStyleDefault;
        self.currentViewController=list;
        list.practical = YES;
        list.conversions=NO;
    } else if ([segue.identifier isEqualToString:@"Settings"]) {
        
    } else {
        NSLog(@"Segue Identifier from Menu Unrecognized %@", segue.identifier);
    }
    if ([Setting valueForSettingTitle:GO_TO_POPULAR_OPTION]) {
        if ([[self.class options] containsObject:segue.identifier]) {
            NSDate *currentTime = [NSDate date];
            NSMutableDictionary *info = [NSMutableDictionary dictionaryWithObjectsAndKeys:segue.identifier, OPTION_KEY, currentTime, START_DATE_KEY, nil];
            NSTimer *popTimer = [NSTimer scheduledTimerWithTimeInterval:10 target:self selector:@selector(updatePopularity:) userInfo:info repeats:YES];
            self.popularityTimer=popTimer;
            [popTimer fire];
        }
    }
    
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

- (void)changeButtonsForRotationDuration:(NSTimeInterval)duration rotate:(double)angle {
    CGAffineTransform rotated = CGAffineTransformMakeRotation(angle);
    for (id buttonOrLabel in self.buttons) {
        UIView *button=buttonOrLabel;
        if (duration) {
            [UIView animateWithDuration:duration
                                  delay:0
                                options:UIViewAnimationOptionBeginFromCurrentState|UIViewAnimationOptionAllowUserInteraction
                             animations:^{
                                 button.transform=rotated;
                             }
                             completion:nil];
        } else {
            button.transform=rotated;
        }
    }
        
}

- (void)setUpButtons
{
    [self.buttons makeObjectsPerformSelector:@selector(removeFromSuperview)];
    self.buttons=nil;
    
   _GrapherButton.frame = [self buttonFrameForColumn:0 Row:0];
    [self addPicture:@"GrapherIcon.png" highlighted:@"SecondGrapherIcon.png" toButton:_GrapherButton];
    [self labelWithTitle:@"Graphing Calculator" button:_GrapherButton];
    
    _scientificButton.frame = [self buttonFrameForColumn:0 Row:1];
    [self addPicture:@"ScientificIcon.png" highlighted:@"SecondScientificIcon.png" toButton:_scientificButton];
    [self labelWithTitle:@"Scientific Calculator" button:_scientificButton];
    
    _basicCalcButton.frame = [self buttonFrameForColumn:0 Row:2];
    [self addPicture:@"BasicCalcIcon.png" highlighted:@"SecondBasicCalcIcon.png" toButton:_basicCalcButton];
    [self labelWithTitle:@"4-Function Calculator" button:_basicCalcButton];
    
    _advancedButton.frame = [self buttonFrameForColumn:1 Row:0];
    [self addPicture:@"AdvancedIcon.png" highlighted:@"SecondTheoreticalIcon.png" toButton:_advancedButton];
    [self labelWithTitle:@"Theoretical Programs" button:_advancedButton];
    
    _convertButton.frame = [self buttonFrameForColumn:1 Row:1];
    [self addPicture:@"ConvertIcon.png" highlighted:@"SecondConvertIcon.png" toButton:_convertButton];
    [self labelWithTitle:@"Conversions" button:_convertButton];
    
    _basicProgramButton.frame = [self buttonFrameForColumn:1 Row:2];
    [self addPicture:@"BasicProgramIcon.png" highlighted:@"SecondPracticalIcon.png" toButton:_basicProgramButton];
    [self labelWithTitle:@"Practical Programs" button:_basicProgramButton];
    
    _variablesButton.frame = [self buttonFrameForColumn:0 Row:3];
    [self addPicture:@"VariableIcon.png" highlighted:@"SecondVariableIcon.png" toButton:_variablesButton];
    [self labelWithTitle:@"Variables" button:_variablesButton];
    
    _settingsHelpButton.frame = [self buttonFrameForColumn:1 Row:3];
    [self addPicture:@"HelpIcon.png" highlighted:@"SecondHelpIcon.png"toButton:_settingsHelpButton];
    [self labelWithTitle:@"Settings/Help" button:_settingsHelpButton];
}

- (void)iPadSetUpButtons
{
    [self.buttons makeObjectsPerformSelector:@selector(removeFromSuperview)];
    self.buttons=nil;
    
    _GrapherButton.frame = [self iPadButtonFrameForColumn:0 Row:0];
    [self addPicture:@"GrapherIcon.png" highlighted:@"SecondGrapherIcon.png" toButton:_GrapherButton];
    [self labelWithTitle:@"Graphing Calculator" button:_GrapherButton];
    
    _scientificButton.frame = [self iPadButtonFrameForColumn:0 Row:1];
    [self addPicture:@"ScientificIcon.png" highlighted:@"SecondScientificIcon.png" toButton:_scientificButton];
    [self labelWithTitle:@"Scientific Calculator" button:_scientificButton];
    
    _basicCalcButton.frame = [self iPadButtonFrameForColumn:0 Row:2];
    [self addPicture:@"BasicCalcIcon.png" highlighted:@"SecondBasicCalcIcon.png" toButton:_basicCalcButton];
    [self labelWithTitle:@"4-Function Calculator" button:_basicCalcButton];
    
    _advancedButton.frame = [self iPadButtonFrameForColumn:1 Row:0];
    [self addPicture:@"AdvancedIcon.png" highlighted:@"SecondTheoreticalIcon.png" toButton:_advancedButton];
    [self labelWithTitle:@"Theoretical Programs" button:_advancedButton];
    
    _convertButton.frame = [self iPadButtonFrameForColumn:1 Row:1];
    [self addPicture:@"ConvertIcon.png" highlighted:@"SecondConvertIcon.png" toButton:_convertButton];
    [self labelWithTitle:@"Conversions" button:_convertButton];
    
    _basicProgramButton.frame = [self iPadButtonFrameForColumn:1 Row:2];
    [self addPicture:@"BasicProgramIcon.png" highlighted:@"SecondPracticalIcon.png" toButton:_basicProgramButton];
    [self labelWithTitle:@"Practical Programs" button:_basicProgramButton];
    
    _variablesButton.frame = [self iPadButtonFrameForColumn:0 Row:3];
    [self addPicture:@"VariableIcon.png" highlighted:@"SecondVariableIcon.png" toButton:_variablesButton];
    [self labelWithTitle:@"Variables" button:_variablesButton];
    
    _settingsHelpButton.frame = [self iPadButtonFrameForColumn:1 Row:3];
    [self addPicture:@"HelpIcon.png" highlighted:@"SecondHelpIcon.png"toButton:_settingsHelpButton];
    [self labelWithTitle:@"Settings/Help" button:_settingsHelpButton];
}
#pragma mark - Life

@synthesize conwayLifeView = _conwayLifeView;

- (void)dismissModalViewControllerAnimated:(BOOL)animated {
    [super dismissModalViewControllerAnimated:animated];
    [self.popularityTimer invalidate];
}
/*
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
}*/
- (void)randomInfo {
    int randomint = rand()%10;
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
            fileName=@"SteveJobs.html";
            break;
        
        case 4:
            fileName=@"Description.rtf";
            break;
            
        case 5:
            fileName=@"SteveJobs.html";
            break;
            
        default:
            fileName=@"Todo.html";
            break;
    }
    controller.fileName=fileName;
    controller.title=fileName;
    controller.navigationItem.leftBarButtonItem=[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone target:self action:@selector(dismissModalViewControllerAnimated:)];
    UINavigationController *navcontroller=[[UINavigationController alloc] initWithRootViewController:controller];
    navcontroller.navigationBar.barStyle=UIBarStyleBlackTranslucent;
    [self presentModalViewController:navcontroller animated:YES];
}

- (void)lifeSwipe:(UISwipeGestureRecognizer *)gesture {
    if (gesture.state==UIGestureRecognizerStateEnded) {
        self.easterEggSwipeCount++;
        NSLog(@"Swipe %d", self.easterEggSwipeCount);
        if (self.easterEggSwipeCount>2) {
            NSLog(@"Swipe");
            [self randomInfo];
            self.easterEggSwipeCount=0;
        }
    }
}

- (UIGestureRecognizer *)tapForReloadingWithFingers:(unsigned int)touches {
    UITapGestureRecognizer *reloadGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(reloadLife:)];
    reloadGesture.numberOfTapsRequired=2;
    reloadGesture.numberOfTouchesRequired=touches;
    return reloadGesture;
}

- (void)reloadLife:(UIGestureRecognizer *)gesture {
    [self.conwayLifeView reLoadLife];
}

- (void)backgroundViewAdd {
    UISwipeGestureRecognizer *(^gestureForDirection)(UISwipeGestureRecognizerDirection) = ^(UISwipeGestureRecognizerDirection direction) {
        UISwipeGestureRecognizer *gesture = [[UISwipeGestureRecognizer alloc] initWithTarget:self action:@selector(lifeSwipe:)];
        gesture.direction=direction;
        return gesture;
    };
    [self.view addGestureRecognizer:gestureForDirection(UISwipeGestureRecognizerDirectionDown)];
    [self.view addGestureRecognizer:gestureForDirection(UISwipeGestureRecognizerDirectionLeft)];
    [self.view addGestureRecognizer:gestureForDirection(UISwipeGestureRecognizerDirectionRight)];
    [self.view addGestureRecognizer:gestureForDirection(UISwipeGestureRecognizerDirectionUp)];
    if ([Setting valueForSettingTitle:LIFEBACKGROUNDACTIVATED]) {
        ConwayDrawView *myLifeView=[[ConwayDrawView alloc] initWithFrame:[[self view] bounds] width:LIFEWIDTH height:LIFEHEIGHT framesPerSecond:100];//3:4 good ratio
        myLifeView.userInteractionEnabled=NO;
        myLifeView.liveColor=[UIColor blackColor];
        myLifeView.backgroundColor=[UIColor colorWithRed:0 green:0 blue:.5 alpha:1];
        myLifeView.wraps=[Setting valueForSettingTitle:CONWAYWRAPS];
        [self.view addGestureRecognizer:[self tapForReloadingWithFingers:1]];
        [self.view addGestureRecognizer:[self tapForReloadingWithFingers:2]];
        [self.view addGestureRecognizer:[self tapForReloadingWithFingers:3]];
        
        [myLifeView go];
        [self.view addSubview:myLifeView];
        self.conwayLifeView=myLifeView;
    }
}

- (void)resetRandom {
    NSTimeInterval veryRandomInterval = [[NSDate date] timeIntervalSince1970];
    int randint = veryRandomInterval;
    int veryRandom = randint%500;
    for (int n=0; n<veryRandom; n++) {
        int uselessRandom = rand();
        uselessRandom/=5;//do something so no warning
    }
}

#pragma mark - View lifecycle

- (void)setUp {
    [self resetRandom];
    self.view.backgroundColor = [UIColor colorWithRed:0 green:0 blue:.5 alpha:1];
    [self backgroundViewAdd];
    if (UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad) {
        [self iPadSetUpButtons];
    } else {
        [self setUpButtons];
    }
}

#define MIN_POPULAR_TIME 20

- (void)goToPopularOption {
    unsigned long long topTime=0;
    NSString *topString = nil;
    for (NSString *option in [self.class options]) {
        unsigned long long timeForOption = [self.class timeSpentInOption:option];
        if (timeForOption>topTime) {
            topTime=timeForOption;
            topString=option;
        }
    }
    if (topTime>MIN_POPULAR_TIME) {
        [self performSegueWithIdentifier:topString sender:self];
    }
}

- (void)viewDidAppear:(BOOL)animated {
    [self.conwayLifeView go];
    [[UIDevice currentDevice] beginGeneratingDeviceOrientationNotifications];
    
}

- (void)loadVariables {
    if (![[NSUserDefaults standardUserDefaults] dictionaryForKey:@"Variables"]) {
        [Variables setStarterVariables];
    } else {
        NSDictionary *variables = [Variables variables];
        NSString *randomVariable = [[variables allKeys] lastObject];
        id randomVariableValue = [variables objectForKey:randomVariable];
        if ([randomVariableValue isKindOfClass:[NSString class]]) {
            [Variables setStarterVariables];
        } else {//should be nsdictionary
            NSDictionary *variableValue = randomVariableValue;
            @try {
                id value = [Variables valueForStoredVariable:variableValue];
                NSLog(@"Testing value:%@",value);
            }
            @catch (NSException *exception) {
                NSLog(@"Exception %@", exception);
                [Variables setStarterVariables];
            }
        }
    }
}

- (void)removeAllPopularStats {
    for (NSString *option in [self.class options]) {
        [self.class setTime:0 spentInOption:option];
    }
}

- (void)viewDidLoad
{
    [[UIApplication sharedApplication] setIdleTimerDisabled:[Setting valueForSettingTitle:DISABLE_AUTO_SLEEP]];
    if (![[NSUserDefaults standardUserDefaults] boolForKey:NEW_APP]) {
        [[NSUserDefaults standardUserDefaults] setBool:YES forKey:NEW_APP];
        [[NSUserDefaults standardUserDefaults] synchronize];
        [Variables setStarterVariables];
    }
    NSOperationQueue *queue = [[NSOperationQueue alloc] init];
    [[NSNotificationCenter defaultCenter] addObserverForName:@"Pause" object:nil queue:queue usingBlock:^(NSNotification *note) {
        self.currentOption=[self.popularityTimer.userInfo objectForKey:OPTION_KEY];
        [self.popularityTimer invalidate];
    }];
    [[NSNotificationCenter defaultCenter] addObserverForName:@"Resume" object:nil queue:queue usingBlock:^(NSNotification *note) {
        if (self.currentOption) {
            NSDate *currentTime = [NSDate date];
            NSMutableDictionary *info = [NSMutableDictionary dictionaryWithObjectsAndKeys:self.currentOption, OPTION_KEY, currentTime, START_DATE_KEY, nil];
            NSTimer *popTimer = [NSTimer scheduledTimerWithTimeInterval:10 target:self selector:@selector(updatePopularity:) userInfo:info repeats:YES];
            self.popularityTimer=popTimer;
            [popTimer fire];
            self.currentOption=nil;
        }
    }];
    
    [self loadVariables];
    [self setUp];
    [super viewDidLoad];
    
    if ([Setting valueForSettingTitle:GO_TO_POPULAR_OPTION]) {
        [self performSelector:@selector(goToPopularOption) withObject:nil afterDelay:.5];
    } else {
        [self removeAllPopularStats];
    }
    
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
    [self setConwayLifeView:nil];
    [super viewDidUnload];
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

- (BOOL)shouldAutorotate {
    return YES;//(BOOL)[self presentedViewController];
}

#ifdef __IPHONE_6_0

- (NSUInteger)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskPortrait;
}
 

// Returns interface orientation masks.
- (UIInterfaceOrientation)preferredInterfaceOrientationForPresentation {
    return UIInterfaceOrientationPortrait;
}
#endif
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
    [self changeButtonsForRotationDuration:1 rotate:angle];
}


- (void)didReceiveMemoryWarning
{
    // Releases the view if it doesn't have a superview.
    [self.conwayLifeView removeFromSuperview];
    self.conwayLifeView=nil;
    [super didReceiveMemoryWarning];
    
    // Release any cached data, images, etc that aren't in use.
}

- (void(^)(CMAccelerometerData *,NSError *))accelerometerHandler {
    __weak CalculatorMenu *weakSelf = self;
    return ^(CMAccelerometerData *accelerometerData, NSError *error) {
        if (error) {
            NSLog(@"Error: %@", error);
        } else {
            CMAcceleration acceleration = accelerometerData.acceleration;//from looking down at iphone
            
            double x=acceleration.x;
            double y=acceleration.y;
            double angle = angleForXY(x, y);
            
            [[NSOperationQueue mainQueue] addOperationWithBlock:^{
                [weakSelf changeButtonsForRotationDuration:.1 rotate:angle];
            }];
            
        }
    };
}

@synthesize motionManager=_motionManager;

- (CMMotionManager *)motionManager {
    if (!_motionManager) {
        _motionManager=[[CMMotionManager alloc] init];
    }
    return _motionManager;
}

- (void)viewWillAppear:(BOOL)animated
{
    if ([Setting valueForSettingTitle:@"Shake for Settings"]){
        [UIAccelerometer sharedAccelerometer].delegate = self;
    }
    BOOL rotateWithDevice = NO;;//self.motionManager.accelerometerAvailable;
    if (!rotateWithDevice)[[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(deviceOrientationChanged:) name:UIDeviceOrientationDidChangeNotification object:[UIDevice currentDevice]];
    if (rotateWithDevice) {
        self.motionManager.accelerometerUpdateInterval=.1;
        NSOperationQueue *operationQueue = [[NSOperationQueue alloc] init];
        [self.motionManager startAccelerometerUpdatesToQueue:operationQueue withHandler:[self accelerometerHandler]];
        
    }
    self.currentViewController=self;
    [super viewWillAppear:animated];
    self.view.window.rootViewController=self;
}

- (void)viewWillDisappear:(BOOL)animated
{
    //[self.motionManager stopAccelerometerUpdates];
    [self.conwayLifeView stop];
    [[UIDevice currentDevice] endGeneratingDeviceOrientationNotifications];
    [super viewWillDisappear:animated];
}

@end
