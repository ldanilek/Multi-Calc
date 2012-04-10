//
//  HelpViewController.m
//  Multi-Calc
//
//  Created by Lee Danilek on 4/10/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "HelpViewController.h"

@interface HelpViewController ()

@end

@implementation HelpViewController

@synthesize helpView=_helpView;

- (void)setHelpView:(UIWebView *)helpView {
    _helpView=helpView;
    [self.view addSubview:helpView];
}

@synthesize helpPage=_helpPage;
 
 - (void)loadFile:(NSString *)fileName {
     [self.class loadDocument:fileName inWebView:self.helpView];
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

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil {
    if (self=[super initWithNibName:nibNameOrNil bundle:nibBundleOrNil]) {
        UIWebView *webView = [[UIWebView alloc] initWithFrame:self.view.frame];
        self.helpView=webView;
    }
    return self;
}

- (void)viewDidLoad
{
    [super viewDidLoad];
	// Do any additional setup after loading the view.
}

- (void)viewDidUnload
{
    [super viewDidUnload];
    // Release any retained subviews of the main view.
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    return (interfaceOrientation == UIInterfaceOrientationPortrait);
}

@end
