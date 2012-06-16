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

@interface GraphViewController ()

@end

#import "AxesView.h"

@implementation GraphViewController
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

- (void)viewDidLoad
{
    if (!self.axesView) {
        AxesView *graphView = [[AxesView alloc] initWithFrame:self.view.frame];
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
    if ([self.axesView changedOrientation]) {//reloads graph values
        CGPoint newOrigin = CGPointMake(self.fractionHorizontal*self.axesView.bounds.size.width, self.fractionVertical*self.axesView.bounds.size.height);
        self.axesView.graphOrigin=newOrigin;
        self.axesView.graph.graphOrigin=newOrigin;
        [self storeOriginRelativePosition];
    }
    [self.axesView setNeedsDisplay];
    [self.axesView.graph setNeedsDisplay];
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
    return YES;
}

- (void)viewDidLayoutSubviews {
    [self reloadGraph];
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
}

@end
