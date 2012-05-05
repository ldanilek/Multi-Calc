//
//  WebViewController.m
//  Multi-Calc
//
//  Created by Lee Danilek on 2/7/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import "WebViewController.h"

@interface WebViewController()
- (void)reloadWebView;
@end

@implementation WebViewController
@synthesize webView=_webView;
@synthesize fileName=_fileName;
@synthesize html=_html;

- (void)didRotateFromInterfaceOrientation:(UIInterfaceOrientation)fromInterfaceOrientation {
    [self reloadWebView];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    self.webView.backgroundColor=[UIColor blackColor];
    self.view.backgroundColor=self.webView.backgroundColor;
    [self reloadWebView];
}

- (void)reloadWebView {
    NSString *path = [[NSBundle mainBundle] pathForResource:self.fileName ofType:nil];
    NSURL *url = [NSURL fileURLWithPath:path];
    NSString *basePath = [[NSBundle mainBundle] bundlePath];
    NSURL *baseURL = [NSURL fileURLWithPath:basePath];
    NSString *htmlString = [NSString stringWithContentsOfURL:url encoding:NSUTF8StringEncoding error:NULL];
    
    [self.webView loadHTMLString:htmlString baseURL:baseURL];
}

#pragma mark - View lifecycle

- (void)viewDidUnload
{
    [self setWebView:nil];
    [super viewDidUnload];
    // Release any retained subviews of the main view.
    // e.g. self.myOutlet = nil;
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    // Return YES for supported orientations
    return YES;
}

@end
