//
//  GraphViewController.m
//  Multi-Calc
//
//  Created by Lee Danilek on 3/17/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "GraphViewController.h"
#import "MultiCalcProtocol.h"
#import "NSString+FuntionAnalyzation.h"
#import "NSString+MathematicAnalyzation.h"
#import "CalculatorBrain.h"

@interface GraphViewController ()

@property (nonatomic) double currentProgress;
@property (weak, nonatomic) IBOutlet UILabel *explanationLabel;
@property (weak, nonatomic) IBOutlet UIProgressView *operationProgressBar;
@property (nonatomic) int totalProgress;

@end

@implementation GraphViewController
@synthesize graphView = _graphView;

#pragma mark - Progress
@synthesize explanationLabel=_explanationLabel;
@synthesize operationProgressBar=_operationProgressBar;
@synthesize totalProgress=_totalProgress;
@synthesize currentProgress=_currentProgress;
#define PERCENTSERIOUS 90

- (NSString *)randomFunnyExplanation {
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
    int random = randomBetween(0,10);
    switch (random) {
        case 0:
            return @"Goofing Off";
            break;
            
        case 1:
            return @"Listening to Music";
            break;
            
        case 2:
            return @"Procrastinating";
            break;
            
        case 3:
            return @"Calculating π";
            break;
            
        case 4:
            return @"Referencing internet";
            break;
            
        case 5:
            return @"Taking a nap";
            break;
            
        case 6:
            return @"Crashing device";
            break;
            
        case 7:
            return @"Reading your mind";
            break;
            
        case 8:
            return @"Forgetting what to do";
            break;
            
        case 9:
            return @"Starting over";
            break;
            
        case 10:
            return @"Transferring files";
            break;
            
        default:
            return @"Playing angry birds";
            break;
    }
}

- (NSString *)explanationWord {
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
    NSString *serious = @"Computing Expression";
    if (randomBetween(0,100)<=PERCENTSERIOUS) {
        return serious;
    } else {
        return [self randomFunnyExplanation];
    }
}

- (void)setProgress:(double)newProgress {
    if (self.operationProgressBar.isHidden) self.operationProgressBar.hidden=NO;
    [self.operationProgressBar setProgress:newProgress animated:NO];
    self.explanationLabel.text=[self explanationWord];
    if (newProgress==0||newProgress==1) {
        self.operationProgressBar.hidden=YES;
        self.explanationLabel.hidden=YES;
    } else {
        NSLog(@"Progress %g", newProgress);
    }
}

- (void)processesAllDone {
    NSLog(@"All Done!");
    self.totalProgress=0;
    self.currentProgress=0;
    self.operationProgressBar.hidden = YES;
    self.operationProgressBar.progress = 0;
}

- (void)setUpGestures {
    UIPanGestureRecognizer *pangesture = [[UIPanGestureRecognizer alloc] initWithTarget:self.graphView action:@selector(scroll:)];
    UIPinchGestureRecognizer *pinchgesture = [[UIPinchGestureRecognizer alloc] initWithTarget:self.graphView action:@selector(zoom:)];
    UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self.graphView action:@selector(doubleTap:)];
    tapGesture.numberOfTapsRequired=2;
    UITapGestureRecognizer *zoomOutTapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self.graphView action:@selector(doubleTap:)];
    zoomOutTapGesture.numberOfTapsRequired=2;
    zoomOutTapGesture.numberOfTouchesRequired=2;
    [self.graphView addGestureRecognizer:zoomOutTapGesture];
    [self.graphView addGestureRecognizer:tapGesture];
    [self.graphView addGestureRecognizer:pangesture];
    [self.graphView addGestureRecognizer:pinchgesture];
}

- (IBAction)backToMenu:(id)sender {
    [[self presentingViewController] dismissModalViewControllerAnimated:YES];
}

- (void)setGraphSettings {
    self.graphView.tStep= [Setting valueForSettingTitle:@"T Increment"];
    self.graphView.tMin = [Setting valueForSettingTitle:@"T Min"];
    self.graphView.tMax = [Setting valueForSettingTitle:@"T Max"];
    self.graphView.thetaStep= [Setting valueForSettingTitle:@"θ Increment"];
    self.graphView.thetaMin = [Setting valueForSettingTitle:@"Min θ"];
    self.graphView.thetaMax = [Setting valueForSettingTitle:@"Max θ"];
}

- (void)viewDidLoad
{
    //[[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(totalFunctionProcesses:) name:COMPUTEFUNCTIONTOTALPROGRESS object:self.brain];
    //[[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(startingFunctionProcess:) name:COMPUTEFUNCTIONSTARTPROCESS object:self.brain];
    if (!self.graphView) {
        GraphView *graphView = [[GraphView alloc] initWithFrame:self.view.frame];
        self.graphView=graphView;
        self.graphView.autoresizingMask=UIViewAutoresizingFlexibleWidth|UIViewAutoresizingFlexibleHeight;
        graphView.backgroundColor=[UIColor whiteColor];
        [self.view addSubview:graphView];
        self.graphView.brain=[[[self navigationController] viewControllers] objectAtIndex:1];
    } else {
        CalculatorBrain *brain = [[CalculatorBrain alloc] init];
        self.graphView.brain=brain;
    }
    [self setUpGestures];
    [self setGraphSettings];
    self.graphView.scale=[Setting valueForSettingTitle:@"Scale"];
    [super viewDidLoad];
	// Do any additional setup after loading the view.
}

- (void)viewDidUnload
{
    [self setGraphView:nil];
    [super viewDidUnload];
    // Release any retained subviews of the main view.
}

- (IBAction)refresh:(id)sender {
    [self.graphView reloadEquations];
    [self setGraphSettings];
    [self.graphView setNeedsDisplay];
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    return YES;
}

- (void)viewWillLayoutSubviews {
    [self.graphView setNeedsDisplay];
}

- (void)viewWillAppear:(BOOL)animated {
    if (!self.tabBarController) {
        self.graphView.frame=self.view.frame;
    }
    [self.graphView reloadEquations];
    [self.graphView setNeedsDisplay];
    [super viewWillAppear:YES];
}

/*
 - (void)updateFunctionValuesAndThen:(void(^)(void))block
 {
 if (self.type==GraphingCalculatorTypeGraph)[self.graphView setNeedsDisplay];
 self.brain.selectorToCallOnEnter=nil;
 [self.brain deleteAllFunctionValues];
 BOOL function = [self.delegate valueForSettingTitle:@"Function"];
 BOOL preloadfunction = [self.delegate valueForSettingTitle:@"Pre-Load Function"];
 BOOL parametric = [self.delegate valueForSettingTitle:@"Parametric"];
 BOOL polar = [self.delegate valueForSettingTitle:@"Polar"];
 void(^update)(void) = ^(void) {
 if (function) {
 if (preloadfunction) {
 for (int n=1; n<=[self.brain usefulFunctions]; n++) {
 [self.brain computeFunction:n starting:self.graphView.loadXMin ending:self.graphView.loadXMax step:self.graphView.loadXStep];
 dispatch_async(dispatch_get_main_queue(), ^{
 [self.graphView setNeedsDisplay];
 });
 }
 }
 } else if (parametric) {
 double tMin = [self.delegate valueForSettingTitle:@"T Min"];
 double tMax = [self.delegate valueForSettingTitle:@"T Max"];
 double tIncrement = [self.delegate valueForSettingTitle:@"T Increment"];
 for (int n=1; n<=[self.brain usefulFunctions]; n++) {
 [self.brain compute:n starting:tMin ending:tMax step:tIncrement];
 dispatch_async(dispatch_get_main_queue(), ^{
 [self.graphView setNeedsDisplay];
 });
 }
 } else if (polar) {
 double min= [self.delegate valueForSettingTitle:@"Min θ"];
 double max = [self.delegate valueForSettingTitle:@"Max θ"];
 double increment = [self.delegate valueForSettingTitle:@"θ Increment"];
 for (int n=1; n<=[self.brain usefulFunctions]; n++) {
 [self.brain compute:n starting:min ending:max step:increment];
 dispatch_async(dispatch_get_main_queue(), ^{
 [self.graphView setNeedsDisplay];
 });
 }
 }
 };
 dispatch_queue_t functionValueCompute = dispatch_queue_create("Compute Function Values", NULL);
 dispatch_async(functionValueCompute, ^{
 update();
 dispatch_async(dispatch_get_main_queue(), block);
 });
 }*/

@end
