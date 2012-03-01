//
//  MathTests.m
//  Multi-Calc
//
//  Created by Lee Danilek on 2/28/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "MathTests.h"
#import "CalculatorMenu.h"
#import "NSString+MathematicAnalyzation.h"

#import "CosinesBrain.h"

@interface CalculatorMockMenu : CalculatorMenu
@end
@implementation CalculatorMockMenu

- (double)valueForSettingTitle:(NSString *)title {
    if ([title equals:@"Radians"]) {
        return 0;
    }
    return 0;
}

@end

@implementation MathTests

- (id <MathematicAnalyzationDelegate>)mockDelegate {
    return [[CalculatorMenu alloc] init];
}

- (void)testExpressionAnalyzer {
    NumberValue answer=[@"5log(100)^sqrt(5^2-4^2)" analyzeExpressionDelegate:[self mockDelegate]];
    NSString *stringForAnswer=[NSString displayOfValue:answer delegate:nil];
    STAssertEquals(answer, value(40),@"Expression should evluate correctly");
    STAssertEqualObjects(stringForAnswer, @"40", @"Expression should be displayed correctly");
}

- (void)testTriangleSolver {
    CosinesBrain *cosineBrain=[[CosinesBrain alloc] init];
    cosineBrain.delegate=[self mockDelegate];
    cosineBrain.inputs = [[NSMutableArray alloc] initWithObjects:@"7", @"9", @"8", @"", @"", @"", nil];
    [cosineBrain compute];
    NSMutableArray *shouldBeOutput = [[NSMutableArray alloc] initWithObjects:@"7", @"9", @"8", @"48.1897°", @"75.3985°", @"58.4119°", @"26.8328", nil];
    BOOL equal = [cosineBrain.outputs isEqualToArray:shouldBeOutput];
    STAssertEqualObjects(cosineBrain.outputs, shouldBeOutput,@"SSS");
}

@end
