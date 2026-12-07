#import <XCTest/XCTest.h>

@interface MultiCalcUITests : XCTestCase
@end

@implementation MultiCalcUITests

- (XCUIApplication *)launchCalculator {
    self.continueAfterFailure = NO;
    XCUIApplication *app = [[XCUIApplication alloc] init];
    app.launchArguments = @[@"--ui-testing"];
    [app launch];
    return app;
}

- (void)testSceneShowsCalculatorMenu {
    XCUIApplication *app = [self launchCalculator];
    XCTAssertTrue([app.buttons.firstMatch waitForExistenceWithTimeout:5]);
}

@end
