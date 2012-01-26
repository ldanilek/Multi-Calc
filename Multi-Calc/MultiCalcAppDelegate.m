//
//  MultiCalcAppDelegate.m
//  Multi-Calc
//
//  Created by Lee Danilek on 1/25/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import "MultiCalcAppDelegate.h"
#import "HelpViewController.h"
#import "SettingsTableViewController.h"

@implementation MultiCalcAppDelegate

@synthesize currentViewController;
//@synthesize mainMenu;
//@synthesize deviceSupportsBlocks;




@synthesize window = _window;

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions
{
    // Override point for customization after application launch.
    application.statusBarStyle=UIStatusBarStyleBlackOpaque;
    self.window.backgroundColor=[UIColor blackColor];
    return YES;
}
							
- (void)applicationWillResignActive:(UIApplication *)application
{
    /*
     Sent when the application is about to move from active to inactive state. This can occur for certain types of temporary interruptions (such as an incoming phone call or SMS message) or when the user quits the application and it begins the transition to the background state.
     Use this method to pause ongoing tasks, disable timers, and throttle down OpenGL ES frame rates. Games should use this method to pause the game.
     */
}

- (void)applicationDidEnterBackground:(UIApplication *)application
{
    /*
     Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later. 
     If your application supports background execution, this method is called instead of applicationWillTerminate: when the user quits.
     */
}

- (void)applicationWillEnterForeground:(UIApplication *)application
{
    /*
     Called as part of the transition from the background to the inactive state; here you can undo many of the changes made on entering the background.
     */
}

- (void)helpViewController:(UIViewController *)controller//:(UISwipeGestureRecognizer *)swipe
{
    HelpViewController *helpViewController = [[HelpViewController alloc] init];
    //helpViewController.modalTransitionStyle = UIModalTransitionStyleFlipHorizontal;
    helpViewController.delegate=(UIViewController <HelpDelegateProtocol> *)controller;
    UINavigationController *navcon = [[UINavigationController alloc] initWithRootViewController:helpViewController];
    navcon.navigationBar.barStyle=UIBarStyleBlack;
    [controller presentModalViewController:navcon animated:YES];
    //[navcon autorelease];
}

- (void)applicationDidBecomeActive:(UIApplication *)application
{
    /*
     Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
     */
}



- (void)applicationWillTerminate:(UIApplication *)application
{
    /*
     Called when the application is about to terminate.
     Save data if appropriate.
     See also applicationDidEnterBackground:.
     */
}

//!Message: Sender(origin) Process ValueIdentifier Value
- (void)sendMessage:(NSString *)message {
    if ([self.currentViewController respondsToSelector:@selector(sendMessage:)]) {
        NSLog(@"Send Message: %@", message);
        [self.currentViewController sendMessage:[message componentsSeparatedByString:@" "]];
    }
}

@end
