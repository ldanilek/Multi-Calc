//
//  HelpViewController.m
//  Calculator
//
//  Created by Lee Danilek on 9/19/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "HelpViewController.h"
#import "CalculatorMenu.h"
#import "VariablesTableViewController.h"
#import "ProgramViewController.h"
#import "MultiCalcAppDelegate.h"

@implementation HelpViewController

@synthesize spinner;



@synthesize delegate;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        self.modalTransitionStyle=UIModalTransitionStyleFlipHorizontal;
        // Custom initialization
    }
    return self;
}

- (void)didReceiveMemoryWarning
{
    // Releases the view if it doesn't have a superview.
    [super didReceiveMemoryWarning];
    
    // Release any cached data, images, etc that aren't in use.
}

#pragma mark - View lifecycle

-(UIWebView *)loadDocument:(NSString*)documentName inWebView:(UIWebView *)webView
{
    if ([(MultiCalcAppDelegate *)[UIApplication sharedApplication].delegate deviceSupportsBlocks]) {
        dispatch_queue_t helpLoader = dispatch_queue_create("Load Help Documents", NULL);
        [self.spinner startAnimating];
        dispatch_async(helpLoader, ^{
            NSString *path = [[NSBundle mainBundle] pathForResource:documentName ofType:nil];
            NSURL *url = [NSURL fileURLWithPath:path];
            NSString *basePath = [[NSBundle mainBundle] bundlePath];
            NSURL *baseURL = [NSURL fileURLWithPath:basePath];
            NSString *htmlString = [NSString stringWithContentsOfURL:url encoding:NSUTF8StringEncoding error:NULL];
            dispatch_async(dispatch_get_main_queue(), ^{
                [webView loadHTMLString:htmlString baseURL:baseURL];
                [self.spinner stopAnimating];
            });
        });
        dispatch_release(helpLoader);
    } else {
        NSString *path = [[NSBundle mainBundle] pathForResource:documentName ofType:nil];
        NSURL *url = [NSURL fileURLWithPath:path];
        NSString *basePath = [[NSBundle mainBundle] bundlePath];
        NSURL *baseURL = [NSURL fileURLWithPath:basePath];
        NSString *htmlString = [NSString stringWithContentsOfURL:url encoding:NSUTF8StringEncoding error:NULL];
        [webView loadHTMLString:htmlString baseURL:baseURL];
    }
    
    
    return webView;
}
/*
#define TUTORIALDONE @"HelpTutorialDone"

- (UIView *)tutorialView
{
    UIView *tutorialView = nil;
    
    if (![[NSUserDefaults standardUserDefaults] valueForKey:TUTORIALDONE]) {
        
        CGRect rect = self.view.bounds;
        rect.origin.x+=10;
        rect.origin.y+=10;
        rect.size.width-=20;
        rect.size.height-=20;
        tutorialView = [[UIView alloc] initWithFrame:rect];
        rect.origin.x+=5;
        rect.origin.y+=5;
        rect.size.width-=10;
        rect.size.height-=10;
        
        UITextView *textView = [[UITextView alloc] initWithFrame:rect];
        textView.text = @"This is the menu. It is organized with generic calculators on top, organised by complexity, and specialized programs below, also organized by complexity. Tap to access a calculator.";
        tutorialView.backgroundColor = [UIColor colorWithWhite:1 alpha:.4];
        
        [tutorialView addSubview:textView];
        
    }
    [[NSUserDefaults standardUserDefaults] setBool:YES forKey:TUTORIALDONE];
    [[NSUserDefaults standardUserDefaults] synchronize];
    
    return tutorialView;
}*/

- (void)viewDidLoad
{
    
    
    
    UIBarButtonItem *backButton = [[UIBarButtonItem alloc] initWithTitle:@"Back" style:UIBarButtonItemStyleBordered target:self.delegate action:@selector(dismissModalViewControllerAnimated:)];
    self.navigationItem.leftBarButtonItem = backButton;
    //[backButton release];
    if (!self.viewControllers) {
        NSMutableArray *controllers = [[NSMutableArray alloc] init];
        for (unsigned i = 0; i < NUMBER_PAGES; i++)
        {
            [controllers addObject:[NSNull null]];
        }
        self.viewControllers = controllers;
        //[controllers release];
    }
    
    self.title = @"Help";
    
    self.scrollView.pagingEnabled = YES;
    self.scrollView.showsVerticalScrollIndicator = NO;
    
    self.scrollView.showsHorizontalScrollIndicator = NO;
    self.scrollView.showsVerticalScrollIndicator = NO;
    self.scrollView.scrollsToTop = NO;
    self.scrollView.directionalLockEnabled=YES;
    self.scrollView.delegate = self;
    
    self.pageControl.numberOfPages = NUMBER_PAGES;
    self.pageControl.currentPage = 0;
    
    self.scrollView.contentSize = CGSizeMake(self.scrollView.frame.size.width * NUMBER_PAGES, self.scrollView.frame.size.height);
    
    int startPage = 0;
    if ([self.delegate isMemberOfClass:[VariablesTableViewController class]]) {
        startPage=3;
    } else if ([self.delegate isMemberOfClass:[ProgramViewController class]]) {
        startPage=2;
    }
    [self loadScrollViewWithPage:startPage-1];
    [self loadScrollViewWithPage:startPage];
    [self loadScrollViewWithPage:startPage+1];
    [self loadScrollViewWithPage:startPage+2];
    
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
}

@synthesize viewControllers;
@synthesize pageControl;
@synthesize scrollView;

- (UIWebView *)webViewForPage:(int)page
{
    UIWebView *webView = [[UIWebView alloc] initWithFrame:self.scrollView.bounds];
    webView.backgroundColor=[UIColor blueColor];
    NSString *fileName = nil;
    switch (page) {
        case 0:
            fileName=@"Help1.html";
            break;
            
        case 1:
            fileName=@"Help2.html";
            break;
            
        case 2:
            fileName=@"Help3.html";
            break;
            
        case 3:
            fileName=@"Help4.html";
            break;
            
        case 4:
            fileName=@"Help5.html";
            break;
            
        case 5:
            fileName=@"Help6.html";
            break;
            
        case 6:
            fileName=@"Help7.html";
            break;
            
        case 7:
            fileName=@"Help8.html";
            break;
            
        default:
            fileName=@"Help1.html";
            break;
    }
    return [self loadDocument:fileName inWebView:webView];
}



- (void)loadScrollViewWithPage:(int)page
{
    if (page < 0)
        return;
    if (page >= NUMBER_PAGES)
        return;
    
    // replace the placeholder if necessary
    UIWebView *controller = [viewControllers objectAtIndex:page];
    //controller.view.backgroundColor=[UIColor blueColor];
    if ((NSNull *)controller == [NSNull null])
    {
        controller = [self webViewForPage:page];
        [viewControllers replaceObjectAtIndex:page withObject:controller];
        //[controller release];//what?
    }
    
    // add the controller's view to the scroll view
    if (controller.superview == nil)
    {
        CGRect frame = scrollView.frame;
        frame.origin.x = frame.size.width * page;
        frame.origin.y = 0;
        controller.frame = frame;
        [scrollView addSubview:controller];
        
        
    }
}

- (void)scrollViewDidScroll:(UIScrollView *)sender
{
    // We don't want a "feedback loop" between the UIPageControl and the scroll delegate in
    // which a scroll event generated from the user hitting the page control triggers updates from
    // the delegate method. We use a boolean to disable the delegate logic when the page control is used.
    if (self.pageControlUsed)
    {
        // do nothing - the scroll was initiated from the page control, not the user dragging
        return;
    }
	
    // Switch the indicator when more than 50% of the previous/next page is visible
    CGFloat pageWidth = scrollView.frame.size.width;
    int page = floor((scrollView.contentOffset.x - pageWidth / 2) / pageWidth) + 1;
    pageControl.currentPage = page;
    
    // load the visible page and the page on either side of it (to avoid flashes when the user starts scrolling)
    [self loadScrollViewWithPage:page - 1];
    [self loadScrollViewWithPage:page];
    [self loadScrollViewWithPage:page + 1];
    [self loadScrollViewWithPage:page + 2];
    
    // A possible optimization would be to unload the views+controllers which are no longer visible
}

@synthesize pageControlUsed;

- (void)scrollViewWillBeginDragging:(UIScrollView *)scrollView
{
    pageControlUsed = NO;
}

// At the end of scroll animation, reset the boolean used when scrolls originate from the UIPageControl
- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView
{
    pageControlUsed = NO;
}

- (IBAction)changePage:(id)sender
{
    int page = pageControl.currentPage;
	
    // load the visible page and the page on either side of it (to avoid flashes when the user starts scrolling)
    [self loadScrollViewWithPage:page - 1];
    [self loadScrollViewWithPage:page];
    [self loadScrollViewWithPage:page + 1];
    [self loadScrollViewWithPage:page + 2];
    
	// update the scroll view to the appropriate page
    CGRect frame = scrollView.frame;
    frame.origin.x = frame.size.width * page;
    frame.origin.y = 0;
    [scrollView scrollRectToVisible:frame animated:YES];
    
	// Set the boolean used when scrolls originate from the UIPageControl. See scrollViewDidScroll: above.
    pageControlUsed = YES;
}


- (void)viewDidUnload
{
    [super viewDidUnload];
    // Release any retained subviews of the main view.
    // e.g. self.myOutlet = nil;
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    // Return YES for supported orientations
    return (interfaceOrientation == UIInterfaceOrientationPortrait)||(interfaceOrientation == UIInterfaceOrientationPortraitUpsideDown);
}

@end

