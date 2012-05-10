//
//  AppHelpViewController.h
//  Multi-Calc
//
//  Created by Lee Danilek on 5/9/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface AppHelpViewController : UIViewController

@property (nonatomic, weak) IBOutlet UIWebView *helpView;
@property (nonatomic) unsigned int helpPage;

@end
