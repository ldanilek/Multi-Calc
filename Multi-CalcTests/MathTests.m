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
#import "NSString+FuntionAnalyzation.h"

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
    return [[CalculatorMockMenu alloc] init];
}

- (void)testMonomialRoots {
    MonomialRootsBrain *rootsBrain = [[MonomialRootsBrain alloc] init];
    rootsBrain.delegate=[self mockDelegate];
    rootsBrain.inputs=[NSArray arrayWithObjects:@"-1", @"5", nil];
    [rootsBrain compute];
    
}

- (void)testFunctionParenthesis {
    Function functionBasicParenthesis = [@"5+2*(3+2*4)" analyzeFunctionForVariable:@"x"];
    double test3 = functionBasicParenthesis(3);
    double testNegative2 = functionBasicParenthesis(-2);
    STAssertEquals(test3, 27.0, @"Test parenthesis pemdas");
    STAssertEquals(testNegative2, 27.0,@"Test parenthesis");
    
    Function functionParnethesisWithX = [@"(4+10/5)/x+x" analyzeFunctionForVariable:@"x"];
    test3 = functionParnethesisWithX(3);
    testNegative2 = functionParnethesisWithX(-2);
    STAssertEquals(5.0, test3,@"test multiple xs with parenthesis");
    STAssertEquals(-5.0, testNegative2,@"test negateive xs with parenthesis");
    
    Function functionMultipleParenthesis = [@"(x+2)/(2*x-4)" analyzeFunctionForVariable:@"x"];
    test3 = functionMultipleParenthesis(3);
    testNegative2 = functionMultipleParenthesis(-2);
    STAssertEquals(test3, 5.0/2.0,@"multiple parenthesis");
    STAssertEquals(testNegative2, -0.0,@"multiple parenthesis");
    
    Function functionNestedParenthesis = [@"2+(x-(3-x))*3" analyzeFunctionForVariable:@"x"];
    test3 = functionNestedParenthesis(3);
    testNegative2 = functionNestedParenthesis(-2);
    STAssertEquals(test3, 11.0,@"nested parenthesis");
    STAssertEquals(testNegative2, -19.0, @"nested negative");
}

- (void)testBasicFunctionAnalyzer {
    Function function9 = [@"9" analyzeFunctionForVariable:@"x"];
    double test3 = function9(3);
    double testNegative2 = function9(-2);
    STAssertEquals(test3, 9.0, @"function analyzing constants");
    STAssertEquals(testNegative2, 9.0, @"function analyze negative constant");
    
    Function functionX = [@"x" analyzeFunctionForVariable:@"x"];
    test3 = functionX(3);
    testNegative2 = functionX(-2);
    STAssertEquals(test3, 3.0, @"analyze function x");
    STAssertEquals(testNegative2, -2.0, @"analyze function x negative");
    
    Function functionAddition = [@"4+3+2+1" analyzeFunctionForVariable:@"x"];
    test3 = functionAddition(3);
    testNegative2 = functionAddition(-2);
    STAssertEquals(test3, 10.0,@"addition");
    STAssertEquals(testNegative2, 10.0,@"add");
    
    Function functionSubtraction = [@"10-9-8-7" analyzeFunctionForVariable:@"x"];
    test3 = functionSubtraction(3);
    testNegative2 = functionSubtraction(-2);
    STAssertEquals(test3, -14.0,@"subtraction");
    STAssertEquals(testNegative2, -14.0,@"subtract");
    
    Function functionMultiply = [@"2*3*4" analyzeFunctionForVariable:@"x"];
    test3 = functionMultiply(3);
    testNegative2 = functionMultiply(-2);
    STAssertEquals(test3, 24.0,@"multiply");
    STAssertEquals(testNegative2, 24.0,@"multiply");
    
    Function functionDivide = [@"100/4/5/1" analyzeFunctionForVariable:@"x"];
    test3 = functionDivide(3);
    testNegative2 = functionDivide(-2);
    STAssertEquals(test3, 5.0,@"divide");
    STAssertEquals(testNegative2, 5.0,@"divide");
    
    Function functionExponent = [@"2^3^2" analyzeFunctionForVariable:@"x"];
    test3=functionExponent(3);
    testNegative2=functionExponent(-2);
    STAssertEquals(test3, 64.0,@"Constants power");
    STAssertEquals(testNegative2, 64.0, @"Constants power");
    
    Function functionOperations = [@"3+2*4-24/6" analyzeFunctionForVariable:@"x"];
    test3 = functionOperations(3);
    testNegative2 = functionOperations(-2);
    STAssertEquals(test3, 7.0, @"analyze function with constant arithmetic");
    STAssertEquals(testNegative2, 7.0, @"analyze function with constant arithmetic negative");
    
    Function functionXWithMultiply = [@"2*3*1*x" analyzeFunctionForVariable:@"x"];
    test3 = functionXWithMultiply(3);
    testNegative2 = functionXWithMultiply(-2);
    STAssertEquals(test3, 18.0, @"multiplying x");
    STAssertEquals(testNegative2, -12.0,@"multiplying negative x");
    
    Function functionXWithDivide = [@"60/x" analyzeFunctionForVariable:@"x"];
    test3 = functionXWithDivide(3);
    testNegative2 = functionXWithDivide(-2);
    STAssertEquals(test3, 20.0,@"dividing x");
    STAssertEquals(testNegative2, -30.0, @"dividing negative x");
    
    Function functionXWithAddition = [@"4+3+x+2" analyzeFunctionForVariable:@"x"];
    test3 = functionXWithAddition(3);
    testNegative2 = functionXWithAddition(-2);
    STAssertEquals(test3, 12.0,@"X addition");
    STAssertEquals(testNegative2, 7.0, @"negative x addition");
    
    Function functionXWithSubtraction = [@"10-x-2" analyzeFunctionForVariable:@"x"];
    test3 = functionXWithSubtraction(3);
    testNegative2 = functionXWithSubtraction(-2);
    STAssertEquals(test3, 5.0, @"X subtraction");
    STAssertEquals(testNegative2, 10.0,@"negative x subtraction");
    
    Function functionXWithMixedArithmetic = [@"x*2-18/x+3*x" analyzeFunctionForVariable:@"x"];
    test3 = functionXWithMixedArithmetic(3);
    testNegative2 = functionXWithMixedArithmetic(-2);
    STAssertEquals(9.0, test3,@"mixed arithmetic with x");
    STAssertEquals(-1.0, testNegative2,@"mixed arithmetic with negative x");
    
    functionXWithMixedArithmetic = [@"12/t+7-2*t" analyzeFunctionForVariable:@"t"];
    test3 = functionXWithMixedArithmetic(3);
    testNegative2 = functionXWithMixedArithmetic(-2);
    STAssertEquals(test3, 5.0, @"test mixed arithmetic with t");
    STAssertEquals(testNegative2, 5.0,@"test mixed arithmetic with negative t");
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
    NSArray *sss = [NSArray arrayWithObjects:@"7", @"9", @"8", @"48.1897°", @"73.3985°", @"58.4119°", @"26.8328", nil];
    STAssertEqualObjects(sss, cosineBrain.outputs,@"SSS");
    cosineBrain.inputs = [[NSMutableArray alloc] initWithObjects:@"5", @"6", @"", @"", @"", @"25.4", nil];
    [cosineBrain compute];
    NSArray *sas = [NSArray arrayWithObjects:@"5", @"6", @"2.60766", @"55.3311°", @"99.2689°", @"25.4°", @"6.43403", nil];
    STAssertEqualObjects(sas, cosineBrain.outputs,@"ASA");
}



@end
