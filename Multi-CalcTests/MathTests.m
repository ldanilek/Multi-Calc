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
#import "MonomialRootsBrain.h"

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

- (void)testMonomialRoots {
    MonomialRootsBrain *rootsBrain = [[MonomialRootsBrain alloc] init];
    rootsBrain.delegate=[self mockDelegate];
    rootsBrain.inputs=[NSArray arrayWithObjects:@"-1", @"5", nil];
    [rootsBrain compute];
    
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
    NSMutableArray *sss = [[NSMutableArray alloc] initWithObjects:@"7", @"9", @"8", @"48.1897°", @"73.3985°", @"58.4119°", @"26.8328", nil];
    STAssertEqualObjects(sss, cosineBrain.outputs,@"SSS");
    cosineBrain.inputs = [[NSMutableArray alloc] initWithObjects:@"5", @"6", @"", @"", @"", @"25.4", nil];
    [cosineBrain compute];
    NSMutableArray *sas = [[NSMutableArray alloc] initWithObjects:@"5", @"6", @"2.60766", @"55.3311°", @"99.2689°", @"25.4°", @"6.43403", nil];
    STAssertEqualObjects(sas, cosineBrain.outputs,@"ASA");
}



@end
