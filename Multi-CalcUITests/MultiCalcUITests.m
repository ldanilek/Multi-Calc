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

- (void)testBasicCalculatorProcessesKeysInOrder {
    XCUIApplication *app = [self launchCalculator];
    XCUIElement *calculator = app.buttons[@"4-Function Calculator"];
    XCTAssertTrue([calculator waitForExistenceWithTimeout:5]);
    [calculator tap];
    XCUIElement *display = app.staticTexts[@"basic-calculator-display"];
    XCTAssertTrue([display waitForExistenceWithTimeout:5]);

    [app.buttons[@"2"] tap];
    [app.buttons[@"+"] tap];
    [app.buttons[@"3"] tap];
    [app.buttons[@"×"] tap];
    [app.buttons[@"4"] tap];
    [app.buttons[@"="] tap];
    XCTAssertEqualObjects(display.label, @"20");
}

- (void)testBasicCalculatorAcceptsLeadingDecimal {
    XCUIApplication *app = [self launchCalculator];
    [app.buttons[@"4-Function Calculator"] tap];
    XCUIElement *display = app.staticTexts[@"basic-calculator-display"];
    XCTAssertTrue([display waitForExistenceWithTimeout:5]);

    [app.buttons[@"."] tap];
    XCTAssertEqualObjects(display.label, @"0.");
    [app.buttons[@"5"] tap];
    [app.buttons[@"."] tap];
    XCTAssertEqualObjects(display.label, @"0.5");
    [app.buttons[@"+"] tap];
    [app.buttons[@"1"] tap];
    [app.buttons[@"="] tap];
    XCTAssertEqualObjects(display.label, @"1.5");
}

- (void)testHelpLoadsBundledContent {
    XCUIApplication *app = [self launchCalculator];
    XCUIElement *settings = app.buttons[@"Settings/Help"];
    XCTAssertTrue([settings waitForExistenceWithTimeout:5]);
    [settings tap];
    [app.buttons[@"Multi-Calc Help"] tap];

    XCTAssertTrue([app.navigationBars[@"App Help"] waitForExistenceWithTimeout:5]);
    XCUIElement *welcome = [app.webViews.staticTexts matchingIdentifier:@"The Essential Multi-Purpose Calculator"].firstMatch;
    XCTAssertTrue([welcome waitForExistenceWithTimeout:10]);
}

- (void)testProgramInfoDisplaysFormula {
    XCUIApplication *app = [self launchCalculator];
    XCUIElement *programs = app.buttons[@"Theoretical Programs"];
    XCTAssertTrue([programs waitForExistenceWithTimeout:5]);
    [programs tap];
    XCUIElement *quadratic = [app.cells containingType:XCUIElementTypeStaticText identifier:@"Quadratic Formula"].firstMatch;
    XCTAssertTrue([quadratic waitForExistenceWithTimeout:5]);
    [quadratic tap];
    XCUIElement *info = app.buttons[@"Info"];
    XCTAssertTrue([info waitForExistenceWithTimeout:5]);
    [info tap];
    XCUIElement *formula = [app.webViews.staticTexts matchingPredicate:[NSPredicate predicateWithFormat:@"label CONTAINS %@", @"Generic equation"]].firstMatch;
    XCTAssertTrue([formula waitForExistenceWithTimeout:10]);
}

- (void)testMathReferencePreservesSymbols {
    XCUIApplication *app = [self launchCalculator];
    [app.buttons[@"Settings/Help"] tap];
    XCUIElement *reference = [app.buttons matchingPredicate:[NSPredicate predicateWithFormat:@"label IN %@", @[@"Reference", @"Math Reference"]]].firstMatch;
    [reference tap];
    XCTAssertTrue([app.navigationBars[@"Math Reference"] waitForExistenceWithTimeout:5]);
    XCUIElement *formulas = [app.cells containingType:XCUIElementTypeStaticText identifier:@"Formulas"].firstMatch;
    for (NSUInteger attempt = 0; attempt < 3 && !formulas.isHittable; attempt++) {
        [app.tables.firstMatch swipeUp];
    }
    XCTAssertTrue(formulas.isHittable);
    [formulas tap];

    XCUIElement *formula = [app.webViews.staticTexts matchingIdentifier:@"sin(A±B)=sin(A)cos(B)±cos(A)sin(B)"].firstMatch;
    XCTAssertTrue([formula waitForExistenceWithTimeout:10]);
    XCUIElement *tangent = [app.webViews.staticTexts matchingIdentifier:@"tan(A±B)=(tan(A)±tan(B))/(1∓tan(A)tan(B))"].firstMatch;
    XCTAssertTrue([tangent waitForExistenceWithTimeout:5]);
}

@end
