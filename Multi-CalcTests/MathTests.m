//
//  MathTests.m
//  Multi-Calc
//
//  Created by Lee Danilek on 2/28/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "MathTests.h"
#import "Equation.h"
#import "Setting.h"
#import "NSString+MathematicAnalyzation.h"
#import "MonomialRootsBrain.h"
#import "NSString+FuntionAnalyzation.h"
#import "Expression.h"
#import "CosinesBrain.h"
#import "NSSet+Expression.h"
#import "NSDecimalNumber+AdvancedMath.h"

@implementation MathTests
#warning SOME aren't precise
- (void)testRootAndPowerFunctions {
    NSDecimalNumber *twoToFifthPower = [[NSDecimalNumber number:2] toIntegerPower:5];
    STAssertEqualObjects(@"32", [twoToFifthPower display],@"Check power");
    NSDecimalNumber *cubeRootOf27 = [[NSDecimalNumber number:27] integerRoot:[NSDecimalNumber number:3]];
    STAssertTrue([[cubeRootOf27 display] equals:@"3"],@"Test cube root");
    NSDecimalNumber *cubeRootOf2 = [[NSDecimalNumber number:2] integerRoot:[NSDecimalNumber number:3]];
    STAssertEqualObjects([[cubeRootOf2 display] substringToIndex:10], @"1.25992104",@"Cube root of 2");
    NSDecimalNumber *twoToFiveThirds = [[NSDecimalNumber number:2] toPower:[[NSDecimalNumber number:5] decimalNumberByDividingBy:[NSDecimalNumber number:3]]];
    STAssertEqualObjects(@"3.17478", [[twoToFiveThirds display] substringToIndex:7],@"test arbitrary power");
    NSDecimalNumber *ln2 = [[NSDecimalNumber number:2] naturalLog];
    STAssertEqualObjects([[ln2 display] substringToIndex:8], @"0.693146",@"natural log");
}

- (void)testExpressionFactors {
    Expression *testAdditionExpression = [[Expression alloc] init];
    testAdditionExpression.operation=OperationAdd;
    testAdditionExpression.operands=[NSArray arrayWithObjects:[NSNumber numberWithDouble:15], [NSNumber numberWithDouble:25], nil];
    NSNumber *factor = [NSNumber numberWithDouble:5];
    Expression *factorFromAddition = [testAdditionExpression factorOut:factor];
    Expression *whatFactoredShouldBe=[[Expression alloc] init];
    whatFactoredShouldBe.operation=OperationAdd;
    whatFactoredShouldBe.operands=[NSArray arrayWithObjects:[NSNumber numberWithDouble:3], [NSNumber numberWithDouble:5], nil];
    STAssertTrue([whatFactoredShouldBe isEqualTo:factorFromAddition],@"Factor out of addition");
    STAssertTrue([testAdditionExpression.factors containsExpression:factor], @"Test Addition factoring");
    testAdditionExpression.operation=OperationMultiply;
    STAssertTrue([testAdditionExpression.factors containsExpression:[NSNumber numberWithDouble:25]],@"Test Multiplication factoring");
    Expression *factoredOut5 = [testAdditionExpression factorOut:[NSNumber numberWithDouble:5]];
    NSLog(@"Factored a five to get %@", factoredOut5.display);
    whatFactoredShouldBe=[[Expression alloc] init];
    whatFactoredShouldBe.operands=[NSArray arrayWithObjects:[NSNumber numberWithDouble:3], [NSNumber numberWithDouble:25], nil];
    whatFactoredShouldBe.operation=OperationMultiply;
    STAssertTrue([whatFactoredShouldBe isEqualTo:factoredOut5],@"Test factoring");
    Expression *divisionCancel = [[Expression expressionForString:@"2*(3.4/6)"] simplified];
    NSLog(@"2*(3.4/2)=%@", divisionCancel);
    STAssertEqualsWithAccuracy([divisionCancel numberValue].value, 3.4/3, .0001,@"Division cancels");
    divisionCancel=[[Expression expressionForString:@"(-36)/(-8)"] simplified];
    NSLog(@"(-36)/(-8)=%@", divisionCancel);
    Expression *testDivisionCancel = [Expression expressionType:OperationDivide operands:[NSArray arrayWithObjects:[NSNumber numberWithDouble:9], [NSNumber numberWithDouble:2], nil]];
    //STAssertTrue([testDivisionCancel isEqualTo:divisionCancel],@"Multiple factors division cancel");
}

- (void)testExpressionAnalyzeFromString {
    Expression *additionExpression = [Expression expressionForString:@"5+3+2"];
    NSArray *additionSet = [NSArray arrayWithObjects:[NSNumber numberWithDouble:5], [NSNumber numberWithDouble:3], [NSNumber numberWithDouble:2], nil];
    STAssertEqualObjects(additionExpression.operands, additionSet, @"check operands");
    Expression *subtractExpression = [Expression expressionForString:@"5-3-2"];
    STAssertEqualObjects(subtractExpression.operands, additionSet, @"check subtract operands");
    Expression *parenthesisExpression = [Expression expressionForString:@"4+2+(5-3-2)+4"];
    NSLog(@"Expression:%@", parenthesisExpression);
    NSArray *additionWithPlus = [NSArray arrayWithObjects:[NSNumber numberWithDouble:4], [NSNumber numberWithDouble:2], subtractExpression, [NSNumber numberWithDouble:4], nil];
    Expression *additionWithPlusExpession=[[Expression alloc] init];
    additionWithPlusExpession.operands=additionWithPlus;
    additionWithPlusExpession.operation=OperationAdd;
    //STAssertTrue([additionWithPlusExpession isEqualTo:parenthesisExpression],@"Parenthesis, nested expressions");
}

- (void)setSettingBack:(Setting *)setting {
    [Setting setSetting:setting];
}

- (void)temporarilySetSetting:(NSString *)setting toValue:(double)value {
    Setting *original = [Setting settingForTitle:setting];
    Setting *changing = [Setting settingForTitle:setting];
    changing.value=value;
    [Setting setSetting:changing];
    [self performSelector:@selector(setSettingBack:) withObject:original afterDelay:.2];
}

- (void)testMonomialRoots {
    MonomialRootsBrain *rootsBrain = [[MonomialRootsBrain alloc] init];
    rootsBrain.inputs=[NSArray arrayWithObjects:@"-1", @"5", nil];
    [rootsBrain compute];
    
}

- (void)testPhantomMultiplication {
    NSString *noPhantom = @"4+log((2-3)*2)/5";
    NSString *testPhantom = [noPhantom phantomMultiplication];//nothing should happen
    STAssertEqualObjects(noPhantom, testPhantom,@"Control Phantom Test");
    
    NSString *parenthesisPhantom = @"4(x)";
    testPhantom=[parenthesisPhantom phantomMultiplication];
    STAssertEqualObjects(testPhantom, @"4*(x)",@"Simple phantom");
    
    NSString *backwardsParenthesisPhantom=@"(x)4";
    testPhantom=[backwardsParenthesisPhantom phantomMultiplication];
    STAssertEqualObjects(testPhantom, @"(x)*4",@"Phantom Backwards");
    
    NSString *complexPhantom = @"3((2+(5)x)pi)-3";
    testPhantom=[complexPhantom phantomMultiplication];
    STAssertEqualObjects(testPhantom, @"3*((2+(5)*x)*pi)-3", @"complicated phantom");
    
    NSString *simplePrefixPhantom = @"5log(10)";
    testPhantom=[simplePrefixPhantom phantomMultiplication];
    STAssertEqualObjects(testPhantom, @"5*log(10)",@"Phantom Multiplication with parenthesis prefix");
    
    NSString *control = @"(4&10%5)/((x))";
    testPhantom=[control phantomMultiplication];
    STAssertEqualObjects(testPhantom, @"(4&10%5)/((x))",@"Another phantom control");
    
    NSString *lotsOfPhantom = @"log(x)x^2-5/4cos(x)x";
    testPhantom=[lotsOfPhantom phantomMultiplication];
    STAssertEqualObjects(testPhantom, @"log(x)*x^2-5/4*cos(x)*x",@"many phantom things");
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
    
    Function functionSquareRoot = [@"sqrt(x)" analyzeFunctionForVariable:@"x"];
    test3=functionSquareRoot(3);
    testNegative2=functionSquareRoot(-2);
    STAssertEquals(test3, sqrt(3), @"Parenthesis Prefix");
    STAssertEquals(testNegative2, NIL_VALUE, @"Negative Square Root undefined");
    
    Function functionSin = [@"sin(x)" analyzeFunctionForVariable:@"x"];
    test3=functionSin(3);
    testNegative2=functionSin(-2);
    STAssertEqualsWithAccuracy(test3, 0.1411200806, .0001,@"test sin");
    STAssertEqualsWithAccuracy(testNegative2, -0.909297426826, .0001, @"test negative sin");
    
    Function functionLog = [@"log(x)" analyzeFunctionForVariable:@"x"];
    test3=functionLog(3);
    testNegative2=functionLog(-2);
    STAssertEqualsWithAccuracy(test3, .477121254, .0001,@"test log");
    STAssertEquals(testNegative2, NIL_VALUE, @"test negative log");
    
    Function convolutedFunction = [@"log(x)x^2-5/4cos(x)x" analyzeFunctionForVariable:@"x"];
    test3=convolutedFunction(3);
    testNegative2=convolutedFunction(-2);
    double x=3;
    STAssertEquals(test3, log10(x)*9.0-15.0/4.0*cos(x), @"Test convoluted");
    STAssertEquals(testNegative2, NIL_VALUE, @"Test negative convoluted");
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
    
    Function functionNegativeMixed = [@"7+-6*-2/-4" analyzeFunctionForVariable:@"x"];
    test3=functionNegativeMixed(3);
    testNegative2=functionNegativeMixed(-2);
    STAssertEquals(test3, 4.0,@"Negative constants");
    STAssertEquals(testNegative2, 4.0,@"Negative contants");
    
    Function functionNegativeX = [@"60/-(x+3)" analyzeFunctionForVariable:@"x"];
    test3=functionNegativeX(3);
    testNegative2=functionNegativeX(-2);
    STAssertEquals(test3, -10.0,@"Negative parenthesis");
    STAssertEquals(testNegative2, -60.0,@"Negative parenthesis");
}

- (void)testExpressionAnalyzer {
    NumberValue *answer=[@"5log(100)^sqrt(5^2-4^2)" analyzeExpression];
    NSString *stringForAnswer=[answer display];
    STAssertEqualObjects(stringForAnswer, @"40", @"Expression should be displayed correctly");
}

- (void)testTriangleSolver {
    CosinesBrain *cosineBrain=[[CosinesBrain alloc] init];
    cosineBrain.inputs = [[NSMutableArray alloc] initWithObjects:@"7", @"9", @"8", @"", @"", @"", nil];
    [self temporarilySetSetting:@"Radians" toValue:0];
    [cosineBrain compute];
    NSArray *sss = [NSArray arrayWithObjects:@"7", @"9", @"8", @"48.1897°", @"73.3985°", @"58.4119°", @"26.8328157299", nil];
    STAssertEqualObjects(sss, cosineBrain.outputs,@"SSS");
    cosineBrain.inputs = [[NSMutableArray alloc] initWithObjects:@"5", @"6", @"", @"", @"", @"25.4", nil];
    [self temporarilySetSetting:@"Radians" toValue:0];
    [cosineBrain compute];
    NSArray *sas = [NSArray arrayWithObjects:@"5", @"6", @"2.6076584186", @"55.3311°", @"99.2689°", @"25.4°", @"6.434027001", nil];
    STAssertEqualObjects(sas, cosineBrain.outputs,@"ASA");
}

- (void)testImplicitFunction {
    ImplicitFunction circle = [@"x^2+y^2=36" analyzeImplicitFunctionForVariable:@"x" andVariable:@"y"];
    NumberRelationship onCircle = circle(6,0,.0001);
    STAssertEquals(onCircle, equalTo,@"Test implicit function");
    NumberRelationship origin = circle(0,0,.00001);
    STAssertEquals(origin, lessThan,@"Test origin");
    NumberRelationship wayOut = circle(100,100,.0001);
    STAssertEquals(wayOut, greaterThan,@"Test far off point");
    NumberRelationship intermediate = circle(-6/sqrt(2),6/sqrt(2),.0001);
    STAssertEquals(intermediate, equalTo,@"Test point on circle");
}



@end
