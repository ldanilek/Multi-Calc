//
//  HelpViewController.h
//  Multi-Calc
//
//  Created by Lee Danilek on 4/10/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface HelpViewController : UIViewController

@property (nonatomic, weak) IBOutlet UIWebView *helpView;

@property (nonatomic) unsigned int helpPage;

@end
