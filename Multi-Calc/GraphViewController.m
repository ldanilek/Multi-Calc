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
#import "Graph3DViewController.h"
#import "GraphView3D.h"

@interface GraphViewController () <UIActionSheetDelegate>
@property BOOL fullScreen;
@end

#import "GraphView.h"

@implementation GraphViewController
@synthesize fullScreen=_fullScreen;
@synthesize brain=_brain;

- (void)setUpGestures {
    SEL scrollSelector = sel_registerName("scroll:");
    UIPanGestureRecognizer *pangesture = [[UIPanGestureRecognizer alloc] initWithTarget:self.graphView action:scrollSelector];
    SEL zoomSelector = sel_registerName("zoom:");
    UIPinchGestureRecognizer *pinchgesture = [[UIPinchGestureRecognizer alloc] initWithTarget:self.graphView action:zoomSelector];
    SEL doubleTapSelector = sel_registerName("doubleTap:");
    UITapGestureRecognizer *doubleTap = [[UITapGestureRecognizer alloc] initWithTarget:self.graphView action:doubleTapSelector];
    doubleTap.numberOfTapsRequired=2;
    UITapGestureRecognizer *zoomOutTapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self.graphView action:doubleTapSelector];
    zoomOutTapGesture.numberOfTapsRequired=2;
    zoomOutTapGesture.numberOfTouchesRequired=2;
    [self.graphView addGestureRecognizer:zoomOutTapGesture];
    [self.graphView addGestureRecognizer:doubleTap];
    [self.graphView addGestureRecognizer:pangesture];
    [self.graphView addGestureRecognizer:pinchgesture];
    
    UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapOptions:)];
    singleTap.numberOfTapsRequired=1;
    singleTap.numberOfTouchesRequired=1;
    [singleTap requireGestureRecognizerToFail:doubleTap];//only <single tap> when not <double tap>
    [self.graphView addGestureRecognizer:singleTap];
}

- (void)tapOptions:(UITapGestureRecognizer *)tap {
    if (!self.navigationController) {
        UIActionSheet *options = [[UIActionSheet alloc] initWithTitle:nil delegate:self cancelButtonTitle:@"Cancel" destructiveButtonTitle:nil otherButtonTitles:@"Toggle Full Screen", nil];
        if (self.tabBarController.tabBar) {
            [options showFromTabBar:self.tabBarController.tabBar];
        } else {
            [options showInView:self.view];
        }
        
        self.graphView.tracePoint=[tap locationInView:self.graphView];
    }
}

- (void)actionSheet:(UIActionSheet *)actionSheet clickedButtonAtIndex:(NSInteger)buttonIndex {
    if (buttonIndex!=actionSheet.cancelButtonIndex) {
        NSString *titleOfButton = [actionSheet buttonTitleAtIndex:buttonIndex];
        if ([[titleOfButton lowercaseString] isEqualToString:@"trace"]) {
            [self trace];
        } else if ([[titleOfButton lowercaseString] containsString:@"full screen"]) {
            [self toggleZoom];
        }
    }
}

- (void)trace {
    
}

#define DURATION .3

- (void)toggleZoom {
    self.fullScreen=!self.fullScreen;
    if (self.fullScreen) {
        [self fullScreenDuration:DURATION];
    } else {
        [self notFullScreenDuration:DURATION];
    }
}

- (BOOL)shouldAutorotate {
    return YES;
}
- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskAll;
}

- (IBAction)backToMenu:(id)sender {
    [[self presentingViewController] dismissViewControllerAnimated:YES completion:nil];
}

- (void)setGraphSettings {
    self.graphView.tStep= [Setting valueForSettingTitle:@"T Increment"];
    self.graphView.tMin = [Setting valueForSettingTitle:@"T Min"];
    self.graphView.tMax = [Setting valueForSettingTitle:@"T Max"];
    self.graphView.thetaStep= [Setting valueForSettingTitle:@"θ Increment"];
    self.graphView.thetaMin = [Setting valueForSettingTitle:@"Min θ"];
    self.graphView.thetaMax = [Setting valueForSettingTitle:@"Max θ"];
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
                             self.graphView.frame=CGRectMake(0, 0, self.graphView.bounds.size.width, self.graphView.bounds.size.height+navBar.bounds.size.height);//taller
                             double fractionOrigin = self.graphView.bounds.size.height/self.graphView.graphOrigin.y;
                             self.graphView.graphOrigin=CGPointMake(self.graphView.graphOrigin.x, self.graphView.graphOrigin.y+navBar.bounds.size.height/fractionOrigin);
                         }
                         completion:^(BOOL finished) {
                             if (finished) {
                                 [self.graphView refresh];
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
                             self.graphView.frame=CGRectMake(0, navBar.bounds.size.height, self.graphView.bounds.size.width, self.graphView.bounds.size.height-navBar.bounds.size.height);
                             double fractionOrigin = self.graphView.bounds.size.height/self.graphView.graphOrigin.y;
                             self.graphView.graphOrigin=CGPointMake(self.graphView.graphOrigin.x, self.graphView.graphOrigin.y-navBar.bounds.size.height/fractionOrigin);
                         }
                         completion:^(BOOL finished) {
                             if (finished) {
                                 [self.graphView refresh];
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

#define SCALE_CHANGE_ON_ROTATE 2.5

- (void)viewDidLoad
{
    if (!self.graphView) {
        GraphView *graphView = [[GraphView alloc] initWithFrame:self.view.bounds];
        self.graphView=graphView;
        self.graphView.autoresizingMask=UIViewAutoresizingFlexibleWidth|UIViewAutoresizingFlexibleHeight;
        graphView.backgroundColor=[UIColor whiteColor];
        [self.view addSubview:graphView];
        [self.graphView setBrain:[[[self navigationController] viewControllers] objectAtIndex:1]];
    } else {
        self.graphView.brain=self.brain;
    }
    if (UIInterfaceOrientationIsLandscape(self.interfaceOrientation)) {
        //self.graphView.yScale*=SCALE_CHANGE_ON_ROTATE;
        [self.graphView moveTranslation:CGPointMake(70, -340)];
    }
    [self setUpGestures];
    [self setGraphSettings];
    [super viewDidLoad];
    
    if ([Setting valueForSettingTitle:GRAPHING3D]) {
        GraphView3D *graph3D = [[GraphView3D alloc] initWithFrame:self.view.bounds];
        [self.view addSubview:graph3D];
    }
    
	// Do any additional setup after loading the view.
}

- (void)didRotateFromInterfaceOrientation:(UIInterfaceOrientation)fromInterfaceOrientation {
    [super didRotateFromInterfaceOrientation:fromInterfaceOrientation];
    self.graphView.pointToScaleAround=self.graphView.graphOrigin;
    if (UIInterfaceOrientationIsLandscape(self.interfaceOrientation)&&UIInterfaceOrientationIsPortrait(fromInterfaceOrientation)) {
        //self.graphView.yScale*=SCALE_CHANGE_ON_ROTATE;
    } else if (UIInterfaceOrientationIsPortrait(self.interfaceOrientation)&&UIInterfaceOrientationIsLandscape(fromInterfaceOrientation)) {
        //self.graphView.yScale/=SCALE_CHANGE_ON_ROTATE;
    }
    [self reloadGraph];
}

- (void)willRotateToInterfaceOrientation:(UIInterfaceOrientation)toInterfaceOrientation duration:(NSTimeInterval)duration {
    [self storeOriginRelativePosition];
    [self performSelector:@selector(reloadGraph) withObject:nil afterDelay:duration];
    [super willRotateToInterfaceOrientation:toInterfaceOrientation duration:duration];
}

- (void)reloadGraph {
    [self.graphView refresh];
    [self maybeRotateOrigin];
}

- (void)maybeRotateOrigin {
    if ([self.graphView changedOrientation]) {//reloads graph values
        CGPoint newOrigin = CGPointMake(self.fractionHorizontal*self.graphView.bounds.size.width, self.fractionVertical*self.graphView.bounds.size.height);
        self.graphView.graphOrigin=newOrigin;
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
    self.fractionHorizontal = self.graphView.graphOrigin.x/self.graphView.bounds.size.width;
    self.fractionVertical = self.graphView.graphOrigin.y/self.graphView.bounds.size.height;
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    [self storeOriginRelativePosition];
    [self performSelector:@selector(reloadGraph) withObject:nil afterDelay:.1];
    return YES;
}

- (void)viewWillAppear:(BOOL)animated {
    if (!self.tabBarController) {
        self.graphView.bounds=self.view.frame;
    }
    [self storeOriginRelativePosition];
    [self reloadGraph];
    [super viewWillAppear:YES];
    if (!self.fullScreen) {
        [self fullScreenDuration:0];
    }
    
}

@end
