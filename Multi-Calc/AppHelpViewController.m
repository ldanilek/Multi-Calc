//
//  AppHelpViewController.m
//  Multi-Calc
//
//  Created by Lee Danilek on 5/9/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "AppHelpViewController.h"

@interface AppHelpViewController ()

@end

@implementation AppHelpViewController

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        if (BETA_TESTING) {
            [TestFlight passCheckpoint:@"Opened app Help"];
        }
        // Custom initialization
    }
    return self;
}

- (void)viewWillAppear:(BOOL)animated {
    self.helpView.frame=self.view.bounds;
    [super viewWillAppear:animated];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
}

- (void)viewDidLoad
{
    self.helpView.frame=self.view.bounds;
    [self.view addSubview:self.helpView];
    
    [super viewDidLoad];
	// Do any additional setup after loading the view.
}

- (void)viewDidUnload
{
    [super viewDidUnload];
    // Release any retained subviews of the main view.
}

- (NSUInteger)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskPortrait;
}

- (BOOL)shouldAutorotate {
    return NO;
}

- (void)didRotateFromInterfaceOrientation:(UIInterfaceOrientation)fromInterfaceOrientation {
    self.helpView.frame=self.view.bounds;
}

- (UIInterfaceOrientation)preferredInterfaceOrientationForPresentation {
    return UIInterfaceOrientationPortrait;
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    return (interfaceOrientation == UIInterfaceOrientationPortrait)||(interfaceOrientation == UIInterfaceOrientationPortraitUpsideDown);
}

@synthesize helpView=_helpView;

@synthesize helpPage=_helpPage;

- (void)loadFile:(NSString *)fileName {
    [self.class loadDocument:fileName inWebView:self.helpView];
}

- (UIWebView *)helpView {
    if (!_helpView) {
        UIWebView *help = [[UIWebView alloc] initWithFrame:[[UIScreen mainScreen] bounds]];
        [self.view addSubview:help];
        _helpView=help;
    }
    return _helpView;
}

- (void)setHelpPage:(unsigned int)helpPage {
    NSString *helpName = [NSString stringWithFormat:@"Help%d.html", helpPage+1];
    [self loadFile:(NSString *)helpName];
    _helpPage=helpPage;
}

+ (UIWebView *)loadDocument:(NSString*)documentName inWebView:(UIWebView *)webView
{
    NSString *path = [[NSBundle mainBundle] pathForResource:documentName ofType:nil];
    NSURL *url = [NSURL fileURLWithPath:path];
    NSString *basePath = [[NSBundle mainBundle] bundlePath];
    NSURL *baseURL = [NSURL fileURLWithPath:basePath];
    NSString *htmlString = [NSString stringWithContentsOfURL:url encoding:NSUTF8StringEncoding error:NULL];
    [webView loadHTMLString:htmlString baseURL:baseURL];
    return webView;
}

@end
