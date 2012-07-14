///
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
#import "NSArray+Convenience.h"

@interface GraphViewController ()
@property BOOL fullScreen;
@end

#import "AxesView.h"

@implementation GraphViewController
@synthesize fullScreen=_fullScreen;
@synthesize brain=_brain;
@synthesize axesView = _axesView;

- (void)setUpGestures {
    UIPanGestureRecognizer *pangesture = [[UIPanGestureRecognizer alloc] initWithTarget:self.axesView action:@selector(scroll:)];
    UIPinchGestureRecognizer *pinchgesture = [[UIPinchGestureRecognizer alloc] initWithTarget:self.axesView action:@selector(zoom:)];
    UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self.axesView action:@selector(doubleTap:)];
    tapGesture.numberOfTapsRequired=2;
    UITapGestureRecognizer *zoomOutTapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self.axesView action:@selector(doubleTap:)];
    zoomOutTapGesture.numberOfTapsRequired=2;
    zoomOutTapGesture.numberOfTouchesRequired=2;
    [self.axesView addGestureRecognizer:zoomOutTapGesture];
    [self.axesView addGestureRecognizer:tapGesture];
    [self.axesView addGestureRecognizer:pangesture];
    [self.axesView addGestureRecognizer:pinchgesture];
    
    UITapGestureRecognizer *toggleFullScreen = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(toggleFullScreen:)];
    toggleFullScreen.numberOfTapsRequired=1;
    toggleFullScreen.numberOfTouchesRequired=1;
    [toggleFullScreen requireGestureRecognizerToFail:tapGesture];//only single tap when not double tap
    [self.axesView addGestureRecognizer:toggleFullScreen];
}

- (void)toggleZoom {
    self.fullScreen=!self.fullScreen;
    if (self.fullScreen) {
        [self fullScreenDuration:1];
    } else {
        [self notFullScreenDuration:1];
    }
}

- (BOOL)shouldAutorotate {
    return YES;
}

- (NSUInteger)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskAll;
}

- (void)toggleFullScreen:(UITapGestureRecognizer *)tap {//only want to if tap once
    [self toggleZoom];
}

- (IBAction)backToMenu:(id)sender {
    [[self presentingViewController] dismissModalViewControllerAnimated:YES];
}

- (void)setGraphSettings {
    self.axesView.tStep= [Setting valueForSettingTitle:@"T Increment"];
    self.axesView.tMin = [Setting valueForSettingTitle:@"T Min"];
    self.axesView.tMax = [Setting valueForSettingTitle:@"T Max"];
    self.axesView.thetaStep= [Setting valueForSettingTitle:@"θ Increment"];
    self.axesView.thetaMin = [Setting valueForSettingTitle:@"Min θ"];
    self.axesView.thetaMax = [Setting valueForSettingTitle:@"Max θ"];
}

@synthesize fractionVertical=_fractionVertical;
@synthesize fractionHorizontal=_fractionHorizontal;

- (UINavigationBar *)navBar {
    UINavigationBar *navBar = [self.view.subviews objectOfClass:[UINavigationBar class]];
    if (!navBar) {
        navBar=self.navigationController.navigationBar;
    }
    return navBar;
}

- (void)fullScreenDuration:(double)seconds {
    if (self.tabBarController) {
        self.fullScreen=YES;
        //[[UIApplication sharedApplication] setStatusBarHidden:YES withAnimation:UIStatusBarAnimationSlide];
        UINavigationBar *navBar = [self navBar];
        [UIView animateWithDuration:seconds 
                              delay:0 
                            options:UIViewAnimationOptionBeginFromCurrentState|UIViewAnimationOptionAllowUserInteraction 
                         animations:^{
                             navBar.frame=CGRectMake(0, 0-navBar.bounds.size.height, navBar.bounds.size.width, navBar.bounds.size.height);
                             self.axesView.frame=CGRectMake(0, 0, self.axesView.bounds.size.width, self.axesView.bounds.size.height+navBar.bounds.size.height);
                             double fractionOrigin = self.axesView.bounds.size.height/self.axesView.graphOrigin.y;
                             self.axesView.graphOrigin=CGPointMake(self.axesView.graphOrigin.x, self.axesView.graphOrigin.y+navBar.bounds.size.height/fractionOrigin);
                         }
                         completion:^(BOOL finished) {
                             if (finished) {
                                 [self.axesView.functionGraph recalcDrawingValues];
                                 [self.axesView.functionGraph setNeedsDisplay];
                                 [self.axesView.graph recalcDrawingValues];
                                 [self.axesView.graph setNeedsDisplay];
                             }
                         }];
    }
}

- (void)setTitle:(NSString *)title {
    super.title=@"Graph";
}

- (void)notFullScreenDuration:(double)seconds {
    if (self.tabBarController) {
        self.fullScreen=NO;
        /*if (seconds)[[UIApplication sharedApplication] setStatusBarHidden:NO withAnimation:UIStatusBarAnimationSlide];
        else {
            [[UIApplication sharedApplication] setStatusBarHidden:NO];
        }*/
        UINavigationBar *navBar = [self navBar];
        [UIView animateWithDuration:seconds 
                              delay:0 
                            options:UIViewAnimationOptionBeginFromCurrentState|UIViewAnimationOptionAllowUserInteraction 
                         animations:^{
                             navBar.frame=CGRectMake(0, 0, navBar.bounds.size.width, navBar.bounds.size.height);
                             self.axesView.frame=CGRectMake(0, navBar.bounds.size.height, self.axesView.bounds.size.width, self.axesView.bounds.size.height-navBar.bounds.size.height);
                             double fractionOrigin = self.axesView.bounds.size.height/self.axesView.graphOrigin.y;
                             self.axesView.graphOrigin=CGPointMake(self.axesView.graphOrigin.x, self.axesView.graphOrigin.y-navBar.bounds.size.height/fractionOrigin);
                         }
                         completion:^(BOOL finished) {
                             if (finished) {
                                 [self.axesView.functionGraph recalcDrawingValues];
                                 [self.axesView.functionGraph setNeedsDisplay];
                                 [self.axesView.graph recalcDrawingValues];
                                 [self.axesView.graph setNeedsDisplay];
                             }
                         }];
    }
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    if (self.fullScreen) {
        [self notFullScreenDuration:0];
    }
    
}

- (void)viewDidLoad
{
    if (!self.axesView) {
        AxesView *graphView = [[AxesView alloc] initWithFrame:self.view.bounds];
        self.axesView=graphView;
        self.axesView.autoresizingMask=UIViewAutoresizingFlexibleWidth|UIViewAutoresizingFlexibleHeight;
        graphView.backgroundColor=[UIColor whiteColor];
        [self.view addSubview:graphView];
        [self.axesView setBrain:[[[self navigationController] viewControllers] objectAtIndex:1]];
    } else {
        self.axesView.brain=self.brain;
    }
    [self setUpGestures];
    [self setGraphSettings];
    [super viewDidLoad];
	// Do any additional setup after loading the view.
}

- (void)viewDidUnload
{
    [self setAxesView:nil];
    [super viewDidUnload];
    // Release any retained subviews of the main view.
}
/*
- (void)refreshGraphLater {
    [self.graphView performSelector:@selector(setNeedsDisplay) withObject:nil afterDelay:.1];
}
*/
- (void)reloadGraph {
    [self.axesView refresh];
    [self maybeRotateOrigin];
    [self.axesView setNeedsDisplay];
    [self.axesView.functionGraph setNeedsDisplay];
    [self.axesView.graph setNeedsDisplay];
    self.axesView.graph.transform=CGAffineTransformIdentity;
    self.axesView.functionGraph.transform=CGAffineTransformIdentity;
}

- (void)maybeRotateOrigin {
    if ([self.axesView changedOrientation]) {//reloads graph values
        CGPoint newOrigin = CGPointMake(self.fractionHorizontal*self.axesView.bounds.size.width, self.fractionVertical*self.axesView.bounds.size.height);
        self.axesView.graphOrigin=newOrigin;
        [self storeOriginRelativePosition];
    }
}

- (void)viewDidLayoutSubviews {//called too often
    [super viewDidLayoutSubviews];
    [self maybeRotateOrigin];
}

- (IBAction)refresh:(id)sender {
    //[self.graphView reloadEquations];
    [self setGraphSettings];
    [self reloadGraph];
}

- (void)storeOriginRelativePosition {
    self.fractionHorizontal = self.axesView.graphOrigin.x/self.axesView.bounds.size.width;
    self.fractionVertical = self.axesView.graphOrigin.y/self.axesView.bounds.size.height;
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    [self storeOriginRelativePosition];
    [self performSelector:@selector(reloadGraph) withObject:nil afterDelay:.1];
    return YES;
}

- (void)viewWillAppear:(BOOL)animated {
    if (!self.tabBarController) {
        if (BETA_TESTING) {
            [TestFlight passCheckpoint:@"Started graphing from program"];
        }
        self.axesView.frame=self.view.frame;
    } else if (BETA_TESTING) {
        [TestFlight passCheckpoint:@"Started Graphing"];
    }
    [self storeOriginRelativePosition];
    [self reloadGraph];
    [super viewWillAppear:YES];
    if (!self.fullScreen) {
        [self fullScreenDuration:0];
    }
    
}

@end
