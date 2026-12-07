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

@property (copy, nonatomic) NSArray<UIButton *> *buttons;
@property (copy, nonatomic) NSArray<UILabel *> *buttonLabels;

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

- (void)didAccelerate:(CMAcceleration)acceleration {
    
    if ([Setting valueForSettingTitle:@"Shake for Settings"]){
        if (self.lastAcceleration.x||self.lastAcceleration.y||self.lastAcceleration.z) {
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

- (void)layoutMenuButtons {
    CGRect area = CGRectInset(self.view.safeAreaLayoutGuide.layoutFrame, 4, 8);
    BOOL iPad = self.traitCollection.userInterfaceIdiom == UIUserInterfaceIdiomPad;
    CGFloat columnWidth = CGRectGetWidth(area) / 2;
    CGFloat rowHeight = CGRectGetHeight(area) / 4;
    CGFloat labelHeight = MIN(iPad ? 40 : 28, rowHeight / 3);
    CGFloat side = MAX(0, MIN(iPad ? 180 : 80, MIN(columnWidth, rowHeight - labelHeight)));
    [self.buttons enumerateObjectsUsingBlock:^(UIButton *button, NSUInteger index, BOOL *stop) {
        CGFloat centerX = CGRectGetMinX(area) + (index / 4 + 0.5) * columnWidth;
        CGFloat top = CGRectGetMinY(area) + (index % 4) * rowHeight
            + (rowHeight - side - labelHeight) / 2;
        button.bounds = CGRectMake(0, 0, side, side);
        button.center = CGPointMake(centerX, top + side / 2);
        self.buttonLabels[index].frame = CGRectMake(centerX - columnWidth / 2, top + side, columnWidth, labelHeight);
    }];
}

- (void)addPicture:(NSString *)name highlighted:(NSString *)otherName toButton:(UIButton *)button {
    UIImage *image = [UIImage imageNamed:name];
    [button setBackgroundImage:image forState:UIControlStateNormal];
    UIImage *highlightedImage = [UIImage imageNamed:otherName];
    [button setBackgroundImage:highlightedImage forState:UIControlStateSelected];
    [button setBackgroundImage:highlightedImage forState:UIControlStateHighlighted];
    button.backgroundColor=[UIColor clearColor];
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

- (void)setUpButtons {
    self.buttons = @[
        self.GrapherButton, self.scientificButton, self.basicCalcButton, self.variablesButton,
        self.advancedButton, self.convertButton, self.basicProgramButton, self.settingsHelpButton
    ];
    NSArray *titles = @[
        @"Graphing Calculator", @"Scientific Calculator", @"4-Function Calculator", @"Variables",
        @"Theoretical Programs", @"Conversions", @"Practical Programs", @"Settings/Help"
    ];
    NSArray *icons = @[@"Grapher", @"Scientific", @"BasicCalc", @"Variable", @"Advanced", @"Convert", @"BasicProgram", @"Help"];
    NSArray *highlighted = @[@"Grapher", @"Scientific", @"BasicCalc", @"Variable", @"Theoretical", @"Convert", @"Practical", @"Help"];
    BOOL iPad = self.traitCollection.userInterfaceIdiom == UIUserInterfaceIdiomPad;
    NSMutableArray *labels = [NSMutableArray arrayWithCapacity:self.buttons.count];
    [self.buttons enumerateObjectsUsingBlock:^(UIButton *button, NSUInteger index, BOOL *stop) {
        button.accessibilityLabel = titles[index];
        [self addPicture:[NSString stringWithFormat:@"%@Icon.png", icons[index]]
             highlighted:[NSString stringWithFormat:@"Second%@Icon.png", highlighted[index]] toButton:button];
        [self.view addSubview:button];
        UILabel *label = [[UILabel alloc] init];
        label.text = titles[index];
        label.isAccessibilityElement = NO;
        label.textColor = [UIColor colorWithRed:0.9 green:0.9 blue:1 alpha:1];
        label.textAlignment = NSTextAlignmentCenter;
        label.font = [UIFont fontWithName:@"Marker Felt" size:iPad ? 35 : 18];
        label.adjustsFontSizeToFitWidth = YES;
        label.minimumScaleFactor = 0.5;
        [self.view addSubview:label];
        [labels addObject:label];
    }];
    self.buttonLabels = labels;
}

- (UIStatusBarStyle)preferredStatusBarStyle {
    return UIStatusBarStyleLightContent;
}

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
    [self presentViewController:navcontroller animated:YES completion:nil];
}

- (void)rotate:(UIRotationGestureRecognizer *)gesture {
    if (gesture.state==UIGestureRecognizerStateEnded) {
        [self randomInfo];
    }
}

- (void)dismissModalViewControllerAnimated:(BOOL)animated {
    @try {
        [super dismissModalViewControllerAnimated:animated];
    }
    @catch (NSException *exception) {
        [self.currentViewController performSegueWithIdentifier:@"Settings" sender:nil];
    }
    @finally {
        
    }
    
    [self.popularityTimer invalidate];
}


#pragma mark - Conway's game of Life

@synthesize conwayLifeView = _conwayLifeView;

#pragma mark - Conways Game of Life

- (UIGestureRecognizer *)tapForReloadingWithFingers:(unsigned int)touches {
    UITapGestureRecognizer *reloadGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(reloadLife:)];
    reloadGesture.numberOfTapsRequired=2;
    reloadGesture.numberOfTouchesRequired=touches;
    return reloadGesture;
}

- (void)reloadLife:(UIGestureRecognizer *)gesture {
    [self.conwayLifeView reLoadLife];
}

#define SPEED_FACTOR 2

- (void)swipeOnLife:(UISwipeGestureRecognizer *)swipe {
    if (swipe.direction==UISwipeGestureRecognizerDirectionUp) {
        NSLog(@"Speed Up");
        self.conwayLifeView.framesPerSecond*=SPEED_FACTOR;
    } else if (swipe.direction==UISwipeGestureRecognizerDirectionDown) {
        NSLog(@"Slow Down");
        self.conwayLifeView.framesPerSecond/=SPEED_FACTOR;
    }
}

static int heightForWidth(int width) {
    CGSize screenSize = [[UIScreen mainScreen] bounds].size;
    screenSize.height-=20;
    int height = width/screenSize.width * screenSize.height;
    return height;
}

#define LIFE_WIDTH 50
#define LIFE_HEIGHT heightForWidth(LIFE_WIDTH)

- (void)backgroundViewAdd {
    [self.view addGestureRecognizer:[[UIRotationGestureRecognizer alloc] initWithTarget:self action:@selector(rotate:)]];
    
    if ([Setting valueForSettingTitle:LIFEBACKGROUNDACTIVATED]) {
        CGRect frame = [[UIScreen mainScreen] bounds];
        if (!iOS7()) {
            frame.size.height-=20;
        }
        ConwayDrawView *myLifeView=[[ConwayDrawView alloc] initWithFrame:frame width:LIFE_WIDTH height:LIFE_HEIGHT framesPerSecond:50];//3:4 good ratio
        myLifeView.userInteractionEnabled=NO;
        myLifeView.liveColor=[UIColor blackColor];
        myLifeView.backgroundColor=[UIColor colorWithRed:0 green:0 blue:.5 alpha:1];
        [self.view addGestureRecognizer:[self tapForReloadingWithFingers:1]];
        [self.view addGestureRecognizer:[self tapForReloadingWithFingers:2]];
        [self.view addGestureRecognizer:[self tapForReloadingWithFingers:3]];
        
        [myLifeView go];
        [self.view addSubview:myLifeView];
        self.conwayLifeView=myLifeView;
        
        UISwipeGestureRecognizer *swipeUp = [[UISwipeGestureRecognizer alloc] initWithTarget:self action:@selector(swipeOnLife:)];
        swipeUp.direction=UISwipeGestureRecognizerDirectionUp;
        UISwipeGestureRecognizer *swipeDown = [[UISwipeGestureRecognizer alloc] initWithTarget:self action:@selector(swipeOnLife:)];
        swipeDown.direction = UISwipeGestureRecognizerDirectionDown;
        [self.view addGestureRecognizer:swipeDown];
        [self.view addGestureRecognizer:swipeUp];
    }
}

//the following method takes one millisecond to complete (on the simulator)
//this method makes the rand() start producing random numbers (not the same ones every time the app runs).
- (void)resetRandom {
    NSTimeInterval veryRandomInterval = [[NSDate date] timeIntervalSince1970];
    int randint = veryRandomInterval;
    int veryRandom = randint%500;
    for (int n=0; n<veryRandom; n++) {
        rand();//don't need the number, just need to run the function a few times
    }
}

#pragma mark - View lifecycle

- (void)setUp {
    [self resetRandom];
    self.view.backgroundColor = [UIColor colorWithRed:0 green:0 blue:.5 alpha:1];
    [self backgroundViewAdd];
    [self setUpButtons];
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

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    if (!self.loaded) {
        self.lastAcceleration=self.motionManager.accelerometerData.acceleration;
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
    self.loaded=YES;
    [self layoutMenuButtons];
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

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskPortrait;
}
 

// Returns interface orientation masks.
- (UIInterfaceOrientation)preferredInterfaceOrientationForPresentation {
    return UIInterfaceOrientationPortrait;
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
            [self didAccelerate:acceleration];
            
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
    
    BOOL rotateWithDevice = NO;;//self.motionManager.accelerometerAvailable;
    if (!rotateWithDevice)[[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(deviceOrientationChanged:) name:UIDeviceOrientationDidChangeNotification object:[UIDevice currentDevice]];
    if (rotateWithDevice) {
        self.motionManager.accelerometerUpdateInterval=.1;
        NSOperationQueue *operationQueue = [[NSOperationQueue alloc] init];
        [self.motionManager startAccelerometerUpdatesToQueue:operationQueue withHandler:[self accelerometerHandler]];
        
    }
    self.currentViewController=self;
    [super viewWillAppear:animated];
}

- (void)viewWillDisappear:(BOOL)animated
{
    //[self.motionManager stopAccelerometerUpdates];
    [self.conwayLifeView stop];
    [[UIDevice currentDevice] endGeneratingDeviceOrientationNotifications];
    [super viewWillDisappear:animated];
}

@end
