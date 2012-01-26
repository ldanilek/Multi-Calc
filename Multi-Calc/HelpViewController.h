//
//  HelpViewController.h
//  Calculator
//
//  Created by Lee Danilek on 9/19/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <UIKit/UIKit.h>
#define NUMBER_PAGES 8
#import "MultiCalcProtocol.h"

@interface HelpViewController : UIViewController <UIScrollViewDelegate>

@property (retain, nonatomic) NSMutableArray *viewControllers;

@property (retain) IBOutlet UIActivityIndicatorView *spinner;

@property (nonatomic, retain) IBOutlet UIScrollView *scrollView;
@property (nonatomic, retain) IBOutlet UIPageControl *pageControl;

-(UIWebView *)loadDocument:(NSString*)documentName inWebView:(UIWebView *)webView;

@property BOOL pageControlUsed;

- (IBAction)changePage:(id)sender;

- (void)loadScrollViewWithPage:(int)page;
- (void)scrollViewDidScroll:(UIScrollView *)sender;

@property (weak) UIViewController <HelpDelegateProtocol>* delegate;
//@property (weak) id  helpDelegate;


@end
