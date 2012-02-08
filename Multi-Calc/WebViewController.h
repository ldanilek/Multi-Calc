//
//  WebViewController.h
//  Multi-Calc
//
//  Created by Lee Danilek on 2/7/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface WebViewController : UIViewController
@property (weak, nonatomic) IBOutlet UIWebView *webView;
@property (strong) NSString *fileName;
@property BOOL html;

@end
