#import "MultiCalcAppDelegate.h"
#import "Setting.h"

@interface MultiCalcSceneDelegate : UIResponder <UIWindowSceneDelegate>
@property (strong, nonatomic) UIWindow *window;
@end

@implementation MultiCalcAppDelegate

#if DEBUG
- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    if ([NSProcessInfo.processInfo.arguments containsObject:@"--ui-testing"]) {
        NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
        NSMutableDictionary *arguments = [[defaults volatileDomainForName:NSArgumentDomain] mutableCopy] ?: [NSMutableDictionary dictionary];
        for (NSString *name in @[GO_TO_POPULAR_OPTION, LIFEBACKGROUNDACTIVATED, @"Reverse Polish Notation"]) {
            arguments[name] = @[name, @0, @0];
        }
        [defaults removeVolatileDomainForName:NSArgumentDomain];
        [defaults setVolatileDomain:arguments forName:NSArgumentDomain];
    }
    return YES;
}
#endif

@end

@implementation MultiCalcSceneDelegate

- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session options:(UISceneConnectionOptions *)connectionOptions {
    if (![scene isKindOfClass:[UIWindowScene class]]) {
        return;
    }
    UIWindowScene *windowScene = (UIWindowScene *)scene;
    NSString *name = windowScene.traitCollection.userInterfaceIdiom == UIUserInterfaceIdiomPad
        ? @"MainStoryboard_iPadCalc" : @"MainStoryboard_iPhone";
    UIStoryboard *storyboard = [UIStoryboard storyboardWithName:name bundle:nil];
    self.window = [[UIWindow alloc] initWithWindowScene:windowScene];
    self.window.backgroundColor = UIColor.blackColor;
    self.window.rootViewController = storyboard.instantiateInitialViewController;
    [self.window makeKeyAndVisible];
}

- (void)sceneWillResignActive:(UIScene *)scene {
    [[NSNotificationCenter defaultCenter] postNotificationName:@"Pause" object:self.window];
}

- (void)sceneDidBecomeActive:(UIScene *)scene {
    [[NSNotificationCenter defaultCenter] postNotificationName:@"Resume" object:self.window];
}

@end
