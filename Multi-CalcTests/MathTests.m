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
#import "DecimalNumber.h"
#import "DecimalNumber.h"   

@implementation MathTests

- (void)test2x2Matrix {
    NumberMatrix *matrix = [[NumberMatrix alloc] initWithColumns:2 rows:2];
    matrix.topLeft=[NumberValue value:1];
    matrix.topRight=[NumberValue value:2];
    matrix.bottomLeft=[NumberValue value:3];
    matrix.bottomRight=[NumberValue value:4];
    
    NumberMatrix *inverse = [matrix inverse];
    XCTAssertTrue([inverse.topLeft isEqualToNumber:[NumberValue value:-2]], @"top left");
    XCTAssertTrue([inverse.topRight isEqualToNumber:[NumberValue value:1]], @"top right");
    XCTAssertTrue([inverse.bottomLeft isEqualToNumber:[NumberValue value:3.0/2]], @"bottom left");
    XCTAssertTrue([inverse.bottomRight isEqualToNumber:[NumberValue value:-1/2.0]], @"bottom right");
}

- (void)test3x3Matrix {
    NumberMatrix *matrix = [[NumberMatrix alloc] initWithColumns:3 rows:3];
    [matrix setValues:[@[[NumberValue value:1], [NumberValue value:2], [NumberValue value:3], [NumberValue value:0], [NumberValue value:4], [NumberValue value:5], [NumberValue value:1], [NumberValue value:0], [NumberValue value:6]] mutableCopy]];
    
    //test cofactor matrix
    NumberMatrix *cofactorMatrix = [matrix cofactorMatrix];
    XCTAssertTrue([[cofactorMatrix valueAtColumn:1 row:2] isEqualToNumber:[NumberValue value:-12]], @"Cofactor matrices");
    XCTAssertTrue([[cofactorMatrix valueAtColumn:3 row:3] isEqualToNumber:[NumberValue value:4]], @"Cofactor");
    
    //test determinant
    NumberValue *determinant = [matrix determinant];
    XCTAssertTrue([determinant isEqualToNumber:[NumberValue value:22]], @"Determinant of 3x3");
    NumberValue *cofactorDeterminant = [cofactorMatrix determinant];
    XCTAssertTrue([cofactorDeterminant isEqualToNumber:[NumberValue value:484]], @"Determinant of bigger 3x3");
    
    //test transpose
    NumberMatrix *transpose = [matrix transpose];
    XCTAssertTrue([[transpose valueAtColumn:1 row:2] isEqualToNumber:[NumberValue value:2]], @"Transposed");
    XCTAssertTrue([[transpose valueAtColumn:3 row:1] isEqualToNumber:[NumberValue value:1]], @"Transposed");
    
    //test adjoint
    NumberMatrix *adjoint = [matrix adjoint];
    XCTAssertTrue([[adjoint valueAtColumn:1 row:1] isEqualToNumber:[NumberValue value:24]], @"Adjointed");
    XCTAssertTrue([[adjoint valueAtColumn:3 row:2] isEqualToNumber:[NumberValue value:-5]], @"Adjoint");
    
    //test inverse
    NumberMatrix  *inverse = [matrix inverse];
    DecimalNumber *threeOver22 = [[DecimalNumber number:3] decimalNumberByDividingBy:[DecimalNumber number:22]];
    XCTAssertTrue([[inverse valueAtColumn:2 row:2] looksLikeNumber:[NumberValue number:threeOver22]], @"Inverse");
    XCTAssertTrue([[inverse valueAtColumn:2 row:3] looksLikeNumber:[NumberValue value:1.0/11]], @"Inverse");
    XCTAssertTrue([[inverse valueAtColumn:3 row:1] looksLikeNumber:[NumberValue value:-1.0/11]], @"Inverse");
}

- (void)testAugmentedMatrix {
    NumberMatrix *matrix = [[NumberMatrix alloc] initWithColumns:4 rows:3];
    [matrix setValues:[@[[NumberValue value:1], [NumberValue value:1], [NumberValue value:1], [NumberValue value:3], [NumberValue value:2], [NumberValue value:3], [NumberValue value:7], [NumberValue value:0], [NumberValue value:1], [NumberValue value:3], [NumberValue value:-2], [NumberValue value:17]] mutableCopy]];
    
    NumberMatrix *solved = [matrix solvedAugmentedMatrix];
    
    XCTAssertTrue([[solved valueAtColumn:4 row:1] looksLikeNumber:[NumberValue value:1]], @"Solved for x");
    XCTAssertTrue([[solved valueAtColumn:4 row:2] looksLikeNumber:[NumberValue value:4]], @"solved for y");
    XCTAssertTrue([[solved valueAtColumn:4 row:3] looksLikeNumber:[NumberValue value:-2]], @"solved for z");
    
    matrix = [[NumberMatrix alloc] initWithColumns:3 rows:2];
    [matrix setValues:[@[[NumberValue value:0], [NumberValue value:7], [NumberValue value:-14], [NumberValue value:3], [NumberValue value:8], [NumberValue value:-4]] mutableCopy]];
    
    solved = [matrix solvedAugmentedMatrix];
    NSLog(@"Solved:%@",solved);
}

- (void)testSigFigs {
    
    Setting *previous = [self setSetting:SIG_FIGS_SETTING toValue:YES];
    
    void(^testSigFigCount)(NSString *, int) = ^(NSString *number, int sigFigTest) {
        DecimalNumber *decimalnumber = [DecimalNumber decimalNumberWithString:number];
        NSInteger sigFigsInNumber = decimalnumber.significantFigures;
        NSString *error = [NSString stringWithFormat:@"Number:%@ should have %d sig figs", number, sigFigTest];
        XCTAssertEqual((NSInteger)sigFigTest, sigFigsInNumber,@"%@",error);
    };
    testSigFigCount(@"50.3", 3);
    testSigFigCount(@"-34990i", 4);
    
    XCTAssertEqualObjects([[@"50*2.34" analyzeExpression] display], @"100", @"Sig Figs");
    
    XCTAssertEqual([DecimalNumber decimalNumberWithString:@"1234.4321"].significantDecimalPlaces, (NSInteger)4, @"Significant decimal places");
    XCTAssertEqualObjects([[@"1234.4321+234.43" analyzeExpression] display], @"1468.86", @"Decimal places");
    
    [self setSettingBack:previous];
}

- (void)testPartialDerivatives {
    ExpressionType expression = [Expression expressionForString:@"x^3+y^3-9xy"];
    ExpressionType partial = [expression partialDerivativeWithRespectTo:@"y"];
    ExpressionType shouldBe = [Expression expressionForString:@"3y^2-9x"];
    XCTAssertTrue([partial isEqualTo:shouldBe], @"Partial derivatives");
}

- (void)testSimplifying {
    XCTAssertEqualObjects([[Expression expressionForString:@"3/6"] simplified].display, @"1/2", @"Cancel");
    
    Expression *secantSquared = [Expression expressionForString:@"sec(x)^2"];
    Expression *simplifiedSecantSquared = [secantSquared simplified];
    XCTAssertTrue([secantSquared isEqualTo:simplifiedSecantSquared], @"No Simplification Necessary");
    Expression *oneTimesSecantSquared = [Expression expressionForString:@"1*sec(x)^2"];
    Expression *simplifiedOneOut = [oneTimesSecantSquared simplified];
    XCTAssertTrue([simplifiedOneOut isEqualTo:secantSquared], @"Unnecessary One");
    Expression *threeXCubedOver3 = [Expression expressionForString:@"3*x³/3"];
    Expression *simplified = [threeXCubedOver3 simplified];
    XCTAssertTrue([simplified isEqualTo:[Expression expressionForString:@"x^3"]], @"Cancel 3");
    
    Expression *xOverX = [Expression expressionForString:@"x/x"];
    XCTAssertEqualObjects([xOverX simplified].display, @"1", @"cancel x");
}

- (void)testPower {
    DecimalNumber * e = [DecimalNumber e];
    DecimalNumber *eToNegative47 = [e toPower:[[DecimalNumber alloc] initWithInt:-47]];
    XCTAssertFalse([eToNegative47 isEqualTo:[DecimalNumber zero]], @"Not zero");
}

- (void)testMakingExpression {
    Expression *arcCosecant = [Expression expressionForString:@"acsc(x)"];
    Expression *x = [[Expression alloc] init];
    x.operation=OperationVariable;
    x.variable=@"x";
    Expression *shouldBe = [Expression expressionType:OperationArcCosecant operand:x additionalOperands:nil];
    XCTAssertTrue([arcCosecant isEqualTo:shouldBe], @"analze arccsc");
    Expression *stan = [Expression expressionForString:@"stan"];
    XCTAssertTrue(stan.operation==OperationVariable, @"Random Variable");
    
    Expression *ax = [Expression expressionForString:@"ax"];
    XCTAssertEqual(ax.operation, OperationMultiply, @"Interpret");
}

- (void)testPhantomMultiplyGlitch {
    NSString *stan = [@"stan" phantomMultiplication];
    XCTAssertEqualObjects(stan, @"stan", @"Tan");
    NSString *ax = [@"a(x)" phantomMultiplication];
    XCTAssertEqualObjects(ax, @"a*(x)", @"Test phantom multiply");
}

- (void)testDerivative {
    Expression *fivexx = [Expression expressionForString:@"5*x*x"];
    NSString *variable = [fivexx independentVariable];
    XCTAssertEqualObjects(variable, @"x", @"search for variable");
    Expression *derivative = [fivexx derivativeWithRespectTo:variable];
    Expression *shouldBe = [Expression expressionForString:@"10x"];
    XCTAssertTrue([derivative isEqualTo:shouldBe], @"Correct derivative");
    
    Expression *divideByConstant = [Expression expressionForString:@"x/2"];
    derivative = [divideByConstant derivativeWithRespectTo:@"x"];
    shouldBe = [Expression expressionForString:@"1/2"];
    XCTAssertTrue([derivative isEqualTo:shouldBe], @"divide");
    
    Expression *lotsOfMultiply = [Expression expressionForString:@"2*x*x*x*x"];
    derivative=[lotsOfMultiply derivativeWithRespectTo:@"x"];
    shouldBe=[Expression expressionForString:@"8x^3"];
    XCTAssertTrue([derivative isEqualTo:shouldBe], @"Multiply and simplify");
    
    Expression *xToTheX = [Expression expressionForString:@"x^x"];
    derivative = [xToTheX derivativeWithRespectTo:@"x"];
    XCTAssertEqualObjects(derivative.display, @"x^x(ln(x)+1)", @"x^x deriv");
}

- (void)testImplicitDerivative {
    Expression *naturalLogY = [Expression expressionForString:@"ln(y)"];
    XCTAssertNoThrow([naturalLogY derivativeWithRespectTo:@"x"], @"should not crash");
    
    Expression *derivativeY = [[Expression alloc] init];
    derivativeY.operation=OperationDerivative;
    derivativeY.operand=[Expression variable:@"y"];
    derivativeY.variable=@"x";
    Expression *simplified = [derivativeY simplified];
    XCTAssertNotNil(simplified.operand, @"Can't be nil");
    
    Expression *dividedByY =[Expression expressionType:OperationMultiply operand:derivativeY additionalOperands:@[[[Expression variable:@"y"] reciprocal]]];
    simplified=[dividedByY simplified];
    XCTAssertNotNil([(Expression *)simplified.operand operand], @"Not nil");
}

- (void)testCalculate
{
    NumberValue *oneThird = [[NumberValue integer:1] divideBy:[NumberValue integer:3]];
    NumberValue *eight = [NumberValue value:8];
    XCTAssertNoThrow([eight toPower:oneThird], @"Good Exponent");
}

- (void)testExpressionWithVariable {
    Expression *distribution = [Expression expressionForString:@"5(x+3)"];
    double evaluateAt7 = [distribution functionWithVariable:@"x"](7);//should be 50
    XCTAssertEqual(50.0, evaluateAt7,@"Evaluate");
    Expression *derivative = [distribution derivativeWithRespectTo:@"x"];
    double derivativeAt7 = [derivative functionWithVariable:@"x"](7);//should be 5
    XCTAssertEqual(5.0, derivativeAt7,@"Derivative");
    Expression *simplified = distribution.simplified;
    NSLog(@"%@ simplified is %@", distribution, simplified);
    sleep(3);
}

- (void)testAngles {
    NumberAngle *angle = [NumberAngle value:(M_PI/3)*14];//14pi/3 = 12pi/3 + 2pi/3 = 2*(2pi) + 2pi/3
    NumberAngle *simplified = [angle simplified];
    XCTAssertEqualWithAccuracy(simplified.value, 2*M_PI/3, .0001, @"Simplify angle");
    NumberValue *sine = [angle sine];
    XCTAssertEqualWithAccuracy(sine.value, sqrt(3)/2, .0001, @"Sine of angle");
    NumberValue *cosine = [angle cosine];
    XCTAssertEqualWithAccuracy(cosine.value, -.5, .0001, @"Cosine of angle");
    NumberValue *tangent = [angle tangent];
    XCTAssertEqualWithAccuracy(tangent.value, -sqrt(3), .0001, @"Tangent of angle");
}

- (void)testSquareRoots {
    NumberValue *abi = [[NumberValue value:5] add:[[NumberValue i] multiplyBy:[NumberValue value:3]]];
    NumberValue *sqrt = [abi squareRoot];
    NumberValue *sqrtSquared = [sqrt square];
    XCTAssertTrue([sqrtSquared looksLikeNumber:abi], @"Sqrt of complex");
    
    abi = [[NumberValue i] multiplyBy:[NumberValue value:7]];
    sqrt = [abi squareRoot];
    sqrtSquared = [sqrt square];
    XCTAssertTrue([sqrtSquared looksLikeNumber:abi], @"Sqrt if i");
    XCTAssertEqualWithAccuracy(sqrt.value, 1.8708, .001, @"Sqrt of i");
    XCTAssertEqualWithAccuracy(sqrt.imaginaryPart, 1.8708, .001, @"Sqrt of i");
}

- (void)testSingleVariableRoots {
    Expression *cubic = [Expression expressionForString:@"x^3+2x+5)"];
    double root = [cubic rootWithVariable:@"x"](-3, 20);
    XCTAssertEqualWithAccuracy(root, -1.33, .01,@"Single variable roots");
    
    Expression *log = [Expression expressionForString:@"log(x+4)"];
    root = [log rootWithVariable:@"x"](-3.5, 20);
    XCTAssertEqualWithAccuracy(root, -3.0, .000001,@"Check log");
    
    Expression *squareRoot = [Expression expressionForString:@"x+sqrt(x+4)"];
    root = [squareRoot rootWithVariable:@"x"](-1.9, 20);
    XCTAssertEqualWithAccuracy(root, -1.56155, .0001,@"Square root and complicated roots");
    
    Expression *squareRootDoubled = [Expression expressionForString:@"x+2sqrt(x+4)"];
    root = [squareRootDoubled rootWithVariable:@"x"](-3, 20);
    XCTAssertEqualWithAccuracy(root, -2.472135, .0001,@"Square root and complicated roots");
    
    Expression *squareRootInsideOnly = [Expression expressionForString:@"sqrt(2x)-1"];
    root = [squareRootInsideOnly rootWithVariable:@"x"](.1, 20);
    XCTAssertEqualWithAccuracy(root, .5, .001,@"Square root and complicated roots");
    
    Expression *squareRootDoubledInside = [Expression expressionForString:@"x+2sqrt(2x+4)"];
    root = [squareRootDoubledInside rootWithVariable:@"x"](-1.888, 20);
    XCTAssertEqualWithAccuracy(root, -1.6568, .0001,@"Square root and complicated roots");
}

- (void)testNumberWrappers {
    NumberValue *meanOfNumbers = [NumberValue arithmeticMeanOfNumbers:[NumberValue value:1], [NumberValue value:2], [NumberValue value:3], [NumberValue value:4], nil];
    XCTAssertEqualWithAccuracy(meanOfNumbers.value, 2.5, .0001, @"Check mean and nil-terminated");
    
    NumberValue *fiverad2Cis135 = [NumberValue number:[DecimalNumber decimalNumberWithString:@"-5"]];
    DecimalNumber *imaginary = [DecimalNumber decimalNumberWithString:@"5i"];
    fiverad2Cis135.imaginary = imaginary;
    XCTAssertEqualWithAccuracy([fiverad2Cis135.radius doubleValue], 5*sqrt(2), .001,@"Check r");
    XCTAssertEqualWithAccuracy([fiverad2Cis135.theta doubleValue], 3*M_PI/4, .001,@"Check theta");
    NumberValue *negative5Rad2 = [fiverad2Cis135 numberByRotatingAngle:[[DecimalNumber pi] decimalNumberByDividingBy:[DecimalNumber number:4]]];//rotate 45˚
    XCTAssertEqualWithAccuracy([negative5Rad2.real doubleValue], -5.0*sqrt(2.0), .001,@"Check rotate");
    XCTAssertEqualWithAccuracy([negative5Rad2.imaginary doubleValue], 0.0, .001,@"Check rotate");
    NumberValue *addAngle = [@"3*20°" analyzeExpression];
    //XCTAssertEquals([[addAngle real] intValue], (long long)60, @"Add angle should use default");
}

- (void)testRoots {
    DecimalNumber *negativeCubeRootOf27 = [[[DecimalNumber alloc] initWithInt:27] integerRoot:[[DecimalNumber alloc] initWithInt:-3]];
    XCTAssertEqualWithAccuracy([negativeCubeRootOf27 doubleValue], .333333333, .001, @"Test negative roots");
    DecimalNumber *seventhRootOf800 = [[DecimalNumber number:800] integerRoot:[DecimalNumber number:7]];
    XCTAssertEqualWithAccuracy([seventhRootOf800 doubleValue], 2.5985, .01, @"seventh root of 800");
}

- (void)testExplicitSequencesFunctions {
    Expression *arithmetic = [Expression expressionForString:@"4+2(n-1)"];//4,6,8,10,12,14
    int fifthTerm = [arithmetic functionWithVariable:@"n"](5);
    XCTAssertEqual(fifthTerm, 12, @"Test arithmetic sequence");
    Expression *geometric = [Expression expressionForString:@"3*2^(r-1)"];//3, 6, 12, 24, 48, 96
    int fourthTerm = [geometric functionWithVariable:@"r"](4);
    XCTAssertEqual(fourthTerm, 24, @"Test geometric sequence");
}

- (void)testFunctions {
    Expression *parabola = [Expression expressionForString:@"y-x^2+4"];//y=x^2-4
    Function2Inputs parabolaFunction = [parabola functionWithVariables:@"x" :@"y"];
    Function parabolaSlope = [parabola slopeWithRespectTo:@"x"];
    double functionx1y2 = parabolaFunction(1,2);
    double slopex1 = parabolaSlope(1);
    XCTAssertEqual(functionx1y2, 5.0,@"Function of Expression");
    XCTAssertEqual(slopex1, -2.0, @"Slope of expression");
    ImplicitValue parabolaRoot = [parabola implicitValueWithInput:@"x" andGuess:@"y"];
    double rootx1yclose2 = parabolaRoot(1,2,10);
    XCTAssertEqual(rootx1yclose2, -3.0,@"Root of expression");
    Expression *sidewaysParabola = [Expression expressionForString:@"3x+2-y^2"];
    double yAtPoint462 = [sidewaysParabola implicitValueWithInput:@"x" andGuess:@"y"](.462,2,10);
    XCTAssertEqualWithAccuracy(yAtPoint462, 1.8401, .00001,@"Test root of expression");
    double negativeYAtPoint462 = [sidewaysParabola implicitValueWithInput:@"x" andGuess:@"y"](.462,-2,10);
    XCTAssertEqualWithAccuracy(negativeYAtPoint462, -1.8401, .0001,@"Test multiple roots");
    
    Expression *ellipse = [Expression expressionForString:@"(3x^2-2xy+5y^2-3x+10y)-(-4)"];//imitating how implicit grapher will work
    double point6329 = [ellipse implicitValueWithInput:@"x" andGuess:@"y"](.6329,1,15);
    XCTAssertEqualWithAccuracy(point6329, -.5536, .0001, @"complicated expression roots");
    
    Expression *parabolaShifted = [Expression expressionForString:@"(x)-((y-1)^2)"];
    double point6743 = [parabolaShifted implicitValueWithInput:@"x" andGuess:@"y"](.6743, 5, 15);
    XCTAssertEqualWithAccuracy(point6743, 1.8212, .001,@"Simplified glitch");
    double lowerPoint6743=[parabolaShifted implicitValueWithInput:@"x" andGuess:@"y"](.6743,0,15);
    XCTAssertEqualWithAccuracy(.18, lowerPoint6743, .01,@"Lower");
    
    Expression *unitEllipseSimple = [Expression expressionForString:@"((x-1)^2+(y-1)^2)-(1)"];
    double unitEllipseSimpleLower = [unitEllipseSimple implicitValueWithInput:@"x" andGuess:@"y"](1.8621, 0, 15);
    XCTAssertEqualWithAccuracy(unitEllipseSimpleLower, .4933, .001,@"Unit Ellipse");
    double unitEllipseSimpleUpper = [unitEllipseSimple implicitValueWithInput:@"x" andGuess:@"y"](1.8413, 10, 15);
    XCTAssertEqualWithAccuracy(unitEllipseSimpleUpper, 1.5405, .001,@"Unit ellipse");
    
    Expression *lineDivision = [Expression expressionForString:@"x-(y/1)"];
    double linePoint = [lineDivision implicitValueWithInput:@"x" andGuess:@"y"](1.343, 4, 15);
    XCTAssertEqualWithAccuracy(linePoint, 1.343, .01,@"Check very simple division");
    
    Expression *parabolaShiftedComplex = [Expression expressionForString:@"(x)-((y-1)^2/1)"];
    double parabolaComplexHigh = [parabolaShiftedComplex implicitValueWithInput:@"x" andGuess:@"y"](.6743, 5, 15);
    XCTAssertEqualWithAccuracy(parabolaComplexHigh, 1.8212, .001,@"Simplified glitch");
    double parabolaComplexLow=[parabolaShiftedComplex implicitValueWithInput:@"x" andGuess:@"y"](.6743,0,15);
    XCTAssertEqualWithAccuracy(.18, parabolaComplexLow, .01,@"Lower");
    
    Expression *unitEllipse = [Expression expressionForString:@"((x-1)^2/1+(y-1)^2/1)-(1)"];
    double unitEllipseLower = [unitEllipse implicitValueWithInput:@"x" andGuess:@"y"](1.8621, 0, 15);
    XCTAssertEqualWithAccuracy(unitEllipseLower, .4933, .001,@"Unit Ellipse");
    double unitEllipseUpper = [unitEllipse implicitValueWithInput:@"x" andGuess:@"y"](1.8413, 10, 15);
    XCTAssertEqualWithAccuracy(unitEllipseUpper, 1.5405, .001,@"Unit ellipse");
    
    Expression *ellipseGlitch = [Expression expressionForString:@"((x-5)^2/4+(y-4)^2/9)-(1)"];
    double x3point5112 = [ellipseGlitch implicitValueWithInput:@"x" andGuess:@"y"](3.5112, 1, 15);
    XCTAssertEqualWithAccuracy(x3point5112, 1.9968, .0001,@"Check glitch control");
    double highPointEllipse = [ellipseGlitch implicitValueWithInput:@"x" andGuess:@"y"](4.103, 10, 15);
    XCTAssertEqualWithAccuracy(6.6814, highPointEllipse, .01,@"Glitch");
    
    Expression *yEqualsLogX = [Expression expressionForString:@"(y)-(log(x))"];
    double point2 = [yEqualsLogX implicitValueWithInput:@"x" andGuess:@"y"](.2,1,15);
    XCTAssertEqualWithAccuracy(point2, -.6989, .01, @"Log precision");
}

- (void)testRootAndPowerFunctions {
    DecimalNumber *twoToFifthPower = [[DecimalNumber number:2] toIntegerPower:5];
    XCTAssertEqualObjects(@"32", [twoToFifthPower display],@"Check power");
    DecimalNumber *cubeRootOf27 = [[DecimalNumber number:27] integerRoot:[DecimalNumber number:3]];
    XCTAssertTrue([[cubeRootOf27 display] equals:@"3"],@"Test cube root");
    DecimalNumber *cubeRootOf2 = [[DecimalNumber number:2] integerRoot:[DecimalNumber number:3]];
    XCTAssertEqualObjects([[cubeRootOf2 display] substringToIndex:5], @"1.259",@"Cube root of 2");
    DecimalNumber *twoToFiveThirds = [[DecimalNumber number:2] toPower:[[DecimalNumber number:5] decimalNumberByDividingBy:[DecimalNumber number:3]]];
    XCTAssertEqualObjects(@"3.17480", [[twoToFiveThirds display] substringToIndex:7],@"test arbitrary power");
    DecimalNumber *ln2 = [[DecimalNumber number:2] naturalLog];
    XCTAssertEqualObjects([[ln2 display] substringToIndex:8], @"0.693147",@"natural log");
}

- (void)testSimplifyingStuff {
    Expression *sqrt50Over5 = [Expression expressionForString:@"sqrt(50)/5"];
    Expression *simplified = [sqrt50Over5 simplified];
    Expression *actualSimplified = [Expression expressionForString:@"sqrt(2)"];
    XCTAssertTrue([simplified isEqualTo:actualSimplified], @"Commutative?");
    
    Expression *sqrt2Times5Over5 = [Expression expressionForString:@"(sqrt(2)*5)/5"];
    simplified = [sqrt2Times5Over5 simplified];
    XCTAssertTrue([simplified isEqualTo:actualSimplified], @"What?");
    
    Expression *twoSqrt2Over2 = [Expression expressionForString:@"2sqrt(2)/2"];
    simplified = [twoSqrt2Over2 simplified];
    XCTAssertTrue([actualSimplified isEqualTo:simplified], @"Commutative?");
    
    Expression *threePoint5Times5Over5 = [Expression expressionForString:@"(3.5*5)/5"];
    simplified = [threePoint5Times5Over5 simplified];
    DecimalNumber *shouldBe = [DecimalNumber decimalNumberWithString:@"3.5"];
    XCTAssertTrue([shouldBe isEqualTo:(DecimalNumber *)simplified], @"What");
    
    Expression *threeSqrt3Over3 = [Expression expressionForString:@"3sqrt(3)/3"];
    simplified = [threeSqrt3Over3 simplified];
    actualSimplified=[Expression expressionForString:@"sqrt(3)"];
    XCTAssertTrue([actualSimplified isEqualTo:simplified], @"Canceling");
    
    
    Expression *Threepoint5Over2 = [Expression expressionForString:@"3.5/2"];
    DecimalNumber *factor = [DecimalNumber oneHalf];
    Expression *factorOut = [Threepoint5Over2 factorOut:factor];
    shouldBe = [DecimalNumber decimalNumberWithString:@"3.5"];
    XCTAssertTrue([factorOut isEqualTo:shouldBe], @"Factor out .5");
}

- (void)testExpressionFactors {
    Expression *testAdditionExpression = [[Expression alloc] init];
    testAdditionExpression.operation=OperationAdd;
    testAdditionExpression.operand=[DecimalNumber number:15];
    testAdditionExpression.additionalOperands=@[[[DecimalNumber alloc] initWithDouble:25]];
    DecimalNumber *factor = [DecimalNumber number:5];
    Expression *factorFromAddition = [testAdditionExpression factorOut:factor];
    
    Expression *whatFactoredShouldBe=[Expression expressionType:OperationAdd operand:[DecimalNumber number:3] additionalOperands:@[[DecimalNumber number:5]]];
    
    XCTAssertTrue([whatFactoredShouldBe isEqualTo:factorFromAddition],@"Factor out of addition");
    XCTAssertTrue([testAdditionExpression.factors containsExpression:factor], @"Test Addition factoring");
    testAdditionExpression.operation=OperationMultiply;
    XCTAssertTrue([testAdditionExpression.factors containsExpression:[DecimalNumber number:25]],@"Test Multiplication factoring");
    Expression *factoredOut5 = [testAdditionExpression factorOut:[DecimalNumber number:5]];
    NSLog(@"Factored a five to get %@", factoredOut5.display);
    whatFactoredShouldBe=[Expression expressionType:OperationMultiply operand:[DecimalNumber number:3] additionalOperands:@[[DecimalNumber number:25]]];
    XCTAssertTrue([whatFactoredShouldBe isEqualTo:factoredOut5],@"Test factoring");
    Expression *divisionCancel = [[Expression expressionForString:@"2*(3.4/6)"] simplified];
    NSLog(@"2*(3.4/2)=%@", divisionCancel);
    XCTAssertEqualWithAccuracy([divisionCancel numberValue].value, 3.4/3, .0001,@"Division cancels");
    divisionCancel=[[Expression expressionForString:@"(-36)/(-8)"] simplified];
    NSLog(@"(-36)/(-8)=%@", divisionCancel);
}

- (void)testExpressionAnalyzeFromString {
    Expression *additionExpression = [Expression expressionForString:@"5+3+2"];
    NSArray *additionSet = @[[DecimalNumber number:3], [DecimalNumber number:2]];
    XCTAssertEqualObjects([additionExpression.additionalOperands description], [additionSet description], @"check operands");
    Expression *subtractExpression = [Expression expressionForString:@"5-3-2"];
    //STAssertEqualObjects(subtractExpression.additionalOperands, additionSet, @"check subtract operands");
    Expression *parenthesisExpression = [Expression expressionForString:@"4+2+(5-3-2)+4"];
    NSLog(@"Expression:%@", parenthesisExpression);
    NSArray *additionWithPlus = [NSArray arrayWithObjects:[NSNumber numberWithDouble:4], [NSNumber numberWithDouble:2], subtractExpression, [NSNumber numberWithDouble:4], nil];
    Expression *additionWithPlusExpession=[[Expression alloc] init];
    additionWithPlusExpession.additionalOperands=additionWithPlus;
    additionWithPlusExpession.operation=OperationAdd;
    //STAssertTrue([additionWithPlusExpession isEqualTo:parenthesisExpression],@"Parenthesis, nested expressions");
}

- (void)setSettingBack:(Setting *)original {
    [Setting setSetting:original];
}

//make sure to reverse when done
//return value is setting to reverse
- (Setting *)setSetting:(NSString *)setting toValue:(double)value {
    Setting *original = [Setting settingForTitle:setting];
    Setting *changing = [Setting settingForTitle:setting];
    changing.value=value;
    [Setting setSetting:changing];
    return original;
}

- (void)testMonomialRoots {
    MonomialRootsBrain *rootsBrain = [[MonomialRootsBrain alloc] init];
    rootsBrain.inputs=[NSArray arrayWithObjects:@"-1", @"5", nil];
    [rootsBrain compute];
    
}

- (void)testPhantomMultiplication {
    NSString *noPhantom = @"4+log((2-3)*2)/5";
    NSString *testPhantom = [noPhantom phantomMultiplication];//nothing should happen
    XCTAssertEqualObjects(noPhantom, testPhantom,@"Control Phantom Test");
    
    NSString *parenthesisPhantom = @"4(x)";
    testPhantom=[parenthesisPhantom phantomMultiplication];
    XCTAssertEqualObjects(testPhantom, @"4*(x)",@"Simple phantom");
    
    NSString *backwardsParenthesisPhantom=@"(x)4";
    testPhantom=[backwardsParenthesisPhantom phantomMultiplication];
    XCTAssertEqualObjects(testPhantom, @"(x)*4",@"Phantom Backwards");
    
    NSString *complexPhantom = @"3((2+(5)x)pi)-3";
    testPhantom=[complexPhantom phantomMultiplication];
    XCTAssertEqualObjects(testPhantom, @"3*((2+(5)*x)*pi)-3", @"complicated phantom");
    
    NSString *simplePrefixPhantom = @"5log(10)";
    testPhantom=[simplePrefixPhantom phantomMultiplication];
    XCTAssertEqualObjects(testPhantom, @"5*log(10)",@"Phantom Multiplication with parenthesis prefix");
    
    NSString *control = @"(4&10%5)/((x))";
    testPhantom=[control phantomMultiplication];
    XCTAssertEqualObjects(testPhantom, @"(4&10%5)/((x))",@"Another phantom control");
    
    NSString *lotsOfPhantom = @"log(x)x^2-5/4cos(x)x";
    testPhantom=[lotsOfPhantom phantomMultiplication];
    XCTAssertEqualObjects(testPhantom, @"log(x)*x^2-5/4*cos(x)*x",@"many phantom things");
    
    NSString *complicated = @"3asin(.5)";
    testPhantom=[complicated phantomMultiplication];
    XCTAssertEqualObjects(testPhantom, @"3*asin(.5)", @"Difference between sin and asin");
}

- (void)testFunctionParenthesis {
    Function functionBasicParenthesis = [@"5+2*(3+2*4)" analyzeFunctionForVariable:@"x"];
    double test3 = functionBasicParenthesis(3);
    double testNegative2 = functionBasicParenthesis(-2);
    XCTAssertEqual(test3, 27.0, @"Test parenthesis pemdas");
    XCTAssertEqual(testNegative2, 27.0,@"Test parenthesis");
    
    Function functionParnethesisWithX = [@"(4+10/5)/x+x" analyzeFunctionForVariable:@"x"];
    test3 = functionParnethesisWithX(3);
    testNegative2 = functionParnethesisWithX(-2);
    XCTAssertEqual(5.0, test3,@"test multiple xs with parenthesis");
    XCTAssertEqual(-5.0, testNegative2,@"test negateive xs with parenthesis");
    
    Function functionMultipleParenthesis = [@"(x+2)/(2*x-4)" analyzeFunctionForVariable:@"x"];
    test3 = functionMultipleParenthesis(3);
    testNegative2 = functionMultipleParenthesis(-2);
    XCTAssertEqual(test3, 5.0/2.0,@"multiple parenthesis");
    XCTAssertEqual(testNegative2, -0.0,@"multiple parenthesis");
    
    Function functionNestedParenthesis = [@"2+(x-(3-x))*3" analyzeFunctionForVariable:@"x"];
    test3 = functionNestedParenthesis(3);
    testNegative2 = functionNestedParenthesis(-2);
    XCTAssertEqual(test3, 11.0,@"nested parenthesis");
    XCTAssertEqual(testNegative2, -19.0, @"nested negative");
    
    Function functionSquareRoot = [@"sqrt(x)" analyzeFunctionForVariable:@"x"];
    test3=functionSquareRoot(3);
    testNegative2=functionSquareRoot(-2);
    XCTAssertEqual(test3, sqrt(3), @"Parenthesis Prefix");
    XCTAssertTrue(isnan(testNegative2), @"Negative Square Root undefined");
    
    Function functionSin = [@"sin(x)" analyzeFunctionForVariable:@"x"];
    test3=functionSin(3);
    testNegative2=functionSin(-2);
    XCTAssertEqualWithAccuracy(test3, 0.1411200806, .0001,@"test sin");
    XCTAssertEqualWithAccuracy(testNegative2, -0.909297426826, .0001, @"test negative sin");
    
    Function functionLog = [@"log(x)" analyzeFunctionForVariable:@"x"];
    test3=functionLog(3);
    testNegative2=functionLog(-2);
    XCTAssertEqualWithAccuracy(test3, .477121254, .0001,@"test log");
    XCTAssertTrue(isnan(testNegative2), @"test negative log");
    
    Function convolutedFunction = [@"log(x)x^2-5/4cos(x)x" analyzeFunctionForVariable:@"x"];
    test3=convolutedFunction(3);
    testNegative2=convolutedFunction(-2);
    double x=3;
    XCTAssertEqual(test3, log10(x)*9.0-15.0/4.0*cos(x), @"Test convoluted");
    XCTAssertTrue(isnan(testNegative2), @"Test negative convoluted");
}

- (void)testIntRoots {
    DecimalNumber *root = [[DecimalNumber number:2160] integerRoot:[DecimalNumber number:4]];
    XCTAssertEqualWithAccuracy([root doubleValue], 6.8173, .001, @"Integer Root");
}

- (void)testEuler {//e
    Expression *eToTheX = [Expression expressionForString:@"e^x" withVariables:@[@"x"]];
    Expression *derivativeEToTheX = [eToTheX derivativeWithRespectTo:@"x"];
    XCTAssertTrue([eToTheX isEqualTo:derivativeEToTheX], @"Same thing!");
    DecimalNumber *e = (DecimalNumber *)[eToTheX operand];
    XCTAssertTrue([e isEqualTo:[DecimalNumber e]], @"Analyze e");
    XCTAssertEqualObjects(@"e^x", [eToTheX display], @"Display as e");
}

- (void)testInflectionRoots {
    Expression *first = [Expression expressionForString:@"(x-3)^2"];
    double root = [first rootWithVariable:@"x"](0, 100);
    XCTAssertEqualWithAccuracy(root, 3.0, .0001, @"Root at inflection");
}

- (void)testPowers {
    Expression *tenToX = [Expression expressionForString:@"10^x" withVariables:@[@"x"]];
    Function tenToXFunction = [tenToX functionWithVariable:@"x"];
    double atZero = tenToXFunction(0);
    XCTAssertEqual(1.0, atZero, @"Zero Exponent");
}
/*
- (NSUInteger)lengthInDigits {
    return 0;
}

- (unsigned char)simpleDivide:(id)object {
    return 0;
}
*/
- (void)testBasicFunctionAnalyzer {
    Setting *previous = [self setSetting:SIG_FIGS_SETTING toValue:NO];
    
    XCTAssertEqual([[[DecimalNumber decimalNumberWithString:@"72"] decimalNumberByAdding:[DecimalNumber decimalNumberWithString:@"36"]] intValue], (long long)108, @"Add");
    //STAssertEquals([(id)[DecimalNumber decimalNumberWithString:@"240"] simpleDivide:[DecimalNumber decimalNumberWithString:@"36"]], (unsigned char)6, @"Simple Divide");
    XCTAssertEqualObjects([[[[DecimalNumber decimalNumberWithString:@"6"] decimalNumberByDividingBy:[DecimalNumber decimalNumberWithString:@"36"]] stringValue] roundDecimalPlaces:23], @"0.16666666666666666666667", @"Divide");
    XCTAssertEqualWithAccuracy([@"1/6" analyzeExpression].value, .1666666, .001, @"Divide");
    
    XCTAssertEqualObjects([[[[DecimalNumber decimalNumberWithString:@"74"] decimalNumberByDividingBy:[DecimalNumber decimalNumberWithString:@"11.368333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333325"]] stringValue] roundDecimalPlaces:5], @"6.50931", @"Divide");
    
    XCTAssertEqualObjects([[[[DecimalNumber decimalNumberWithString:@"74"] squareRoot] display] roundDecimalPlaces:3], @"8.602", @"Square root");
    
    ExpressionType simplified =  [[Expression expressionForString:@"3²"] simplified];
    XCTAssertEqualObjects([simplified description], @"9", @"nine");
    
    XCTAssertEqualObjects([[[Expression expressionForString:@"3²-4*1*-39"] simplified] description], @"165", @"Simplify");
    
    Function function9 = [@"9" analyzeFunctionForVariable:@"x"];
    double test3 = function9(3);
    double testNegative2 = function9(-2);
    XCTAssertEqual(test3, 9.0, @"function analyzing constants");
    XCTAssertEqual(testNegative2, 9.0, @"function analyze negative constant");
    
    Function functionX = [@"x" analyzeFunctionForVariable:@"x"];
    test3 = functionX(3);
    testNegative2 = functionX(-2);
    XCTAssertEqual(test3, 3.0, @"analyze function x");
    XCTAssertEqual(testNegative2, -2.0, @"analyze function x negative");
    
    Function functionAddition = [@"4+3+2+1" analyzeFunctionForVariable:@"x"];
    test3 = functionAddition(3);
    testNegative2 = functionAddition(-2);
    XCTAssertEqual(test3, 10.0,@"addition");
    XCTAssertEqual(testNegative2, 10.0,@"add");
    
    Function functionSubtraction = [@"10-9-8-7" analyzeFunctionForVariable:@"x"];
    test3 = functionSubtraction(3);
    testNegative2 = functionSubtraction(-2);
    XCTAssertEqual(test3, -14.0,@"subtraction");
    XCTAssertEqual(testNegative2, -14.0,@"subtract");
    
    Function functionMultiply = [@"2*3*4" analyzeFunctionForVariable:@"x"];
    test3 = functionMultiply(3);
    testNegative2 = functionMultiply(-2);
    XCTAssertEqual(test3, 24.0,@"multiply");
    XCTAssertEqual(testNegative2, 24.0,@"multiply");
    
    Function functionDivide = [@"100/4/5/1" analyzeFunctionForVariable:@"x"];
    test3 = functionDivide(3);
    testNegative2 = functionDivide(-2);
    XCTAssertEqual(test3, 5.0,@"divide");
    XCTAssertEqual(testNegative2, 5.0,@"divide");
    
    Function functionExponent = [@"2^3^2" analyzeFunctionForVariable:@"x"];
    test3=functionExponent(3);
    testNegative2=functionExponent(-2);
    XCTAssertEqual(test3, 64.0,@"Constants power");
    XCTAssertEqual(testNegative2, 64.0, @"Constants power");
    
    Function functionOperations = [@"3+2*4-24/6" analyzeFunctionForVariable:@"x"];
    test3 = functionOperations(3);
    testNegative2 = functionOperations(-2);
    XCTAssertEqual(test3, 7.0, @"analyze function with constant arithmetic");
    XCTAssertEqual(testNegative2, 7.0, @"analyze function with constant arithmetic negative");
    
    functionOperations = [@"3+8-4" analyzeFunctionForVariable:@"x"];
    test3 = functionOperations(3);
    testNegative2 = functionOperations(-2);
    XCTAssertEqual(test3, 7.0, @"analyze function with constant arithmetic");
    XCTAssertEqual(testNegative2, 7.0, @"analyze function with constant arithmetic negative");
    
    Function functionXWithMultiply = [@"2*3*1*x" analyzeFunctionForVariable:@"x"];
    test3 = functionXWithMultiply(3);
    testNegative2 = functionXWithMultiply(-2);
    XCTAssertEqual(test3, 18.0, @"multiplying x");
    XCTAssertEqual(testNegative2, -12.0,@"multiplying negative x");
    
    Function functionXWithDivide = [@"60/x" analyzeFunctionForVariable:@"x"];
    test3 = functionXWithDivide(3);
    testNegative2 = functionXWithDivide(-2);
    XCTAssertEqual(test3, 20.0,@"dividing x");
    XCTAssertEqual(testNegative2, -30.0, @"dividing negative x");
    
    Function functionXWithAddition = [@"4+3+x+2" analyzeFunctionForVariable:@"x"];
    test3 = functionXWithAddition(3);
    testNegative2 = functionXWithAddition(-2);
    XCTAssertEqual(test3, 12.0,@"X addition");
    XCTAssertEqual(testNegative2, 7.0, @"negative x addition");
    
    Function functionXWithSubtraction = [@"10-x-2" analyzeFunctionForVariable:@"x"];
    test3 = functionXWithSubtraction(3);
    testNegative2 = functionXWithSubtraction(-2);
    XCTAssertEqual(test3, 5.0, @"X subtraction");
    XCTAssertEqual(testNegative2, 10.0,@"negative x subtraction");
    
    Function functionXWithMixedArithmetic = [@"x*2-18/x+3*x" analyzeFunctionForVariable:@"x"];
    test3 = functionXWithMixedArithmetic(3);
    testNegative2 = functionXWithMixedArithmetic(-2);
    XCTAssertEqual(9.0, test3,@"mixed arithmetic with x");
    XCTAssertEqual(-1.0, testNegative2,@"mixed arithmetic with negative x");
    
    functionXWithMixedArithmetic = [@"12/t+7-2*t" analyzeFunctionForVariable:@"t"];
    test3 = functionXWithMixedArithmetic(3);
    testNegative2 = functionXWithMixedArithmetic(-2);
    XCTAssertEqual(test3, 5.0, @"test mixed arithmetic with t");
    XCTAssertEqual(testNegative2, 5.0,@"test mixed arithmetic with negative t");
    
    Function functionNegativeMixed = [@"7+-6*-2/-4" analyzeFunctionForVariable:@"x"];
    test3=functionNegativeMixed(3);
    testNegative2=functionNegativeMixed(-2);
    XCTAssertEqual(test3, 4.0,@"Negative constants");
    XCTAssertEqual(testNegative2, 4.0,@"Negative contants");
    
    Function functionNegativeX = [@"60/-(x+3)" analyzeFunctionForVariable:@"x"];
    test3=functionNegativeX(3);
    testNegative2=functionNegativeX(-2);
    XCTAssertEqual(test3, -10.0,@"Negative parenthesis");
    XCTAssertEqual(testNegative2, -60.0,@"Negative parenthesis");
    
    [self setSettingBack:previous];
}

- (void)testExpressionAnalyzer {
    
    Expression *twentyFourOverSix = [Expression expressionForString:@"24/6"];
    XCTAssertEqual(twentyFourOverSix.numberValue.value, 4.0, @"Divide");
    
    NumberValue *answer=[@"5log(100)^sqrt(5^2-4^2)" analyzeExpression];
    NSString *stringForAnswer=[answer display];
    XCTAssertEqualObjects(stringForAnswer, @"40", @"Expression should be displayed correctly");
}

- (void)testExpressionDisplay {
    Expression *six = [Expression expressionForString:@"5-(9-8)"];
    XCTAssertEqualObjects([six display], @"5-(9-8)", @"Subtraction not commutative");
    
    Expression *secondDeriv = [[Expression expressionForString:@"(x-3)^3"] secondDerivativeWithRespectTo:@"x"];
    XCTAssertEqualObjects([secondDeriv display], @"6(x-3)", @"Second deriv display");
}

- (void)testTriangleSolver {
    
    Setting *previous = [self setSetting:@"Radians" toValue:0];
    
    CosinesBrain *cosineBrain=[[CosinesBrain alloc] init];
    cosineBrain.inputs = [[NSMutableArray alloc] initWithObjects:@"7", @"9", @"8", @"", @"", @"", nil];
    
    [cosineBrain compute];
    //NSArray *sss = [NSArray arrayWithObjects:@"7", @"9", @"8", @"48.1897°", @"73.3985°", @"58.4119°", @"26.8328157299", nil];
    //STAssertEqualObjects(sss, cosineBrain.outputs,@"SSS");
    cosineBrain.inputs = [[NSMutableArray alloc] initWithObjects:@"5", @"6", @"", @"", @"", @"25.4", nil];
    [cosineBrain compute];
    //NSArray *sas = [NSArray arrayWithObjects:@"5", @"6", @"2.6076584186", @"55.3311°", @"99.2689°", @"25.4°", @"6.434027001", nil];
    //STAssertEqualObjects(sas, cosineBrain.outputs,@"ASA");
    
    [self setSettingBack:previous];
}

- (void)testPolynomialSimplifying {
    Expression *twoXSquared = [Expression expressionForString:@"2x^2"];
    XCTAssertTrue([twoXSquared isMonomial], @"Polynomial right");
    Expression *exponential = [Expression expressionForString:@"e^x"];
    XCTAssertFalse([exponential isMonomial], @"Polynomial");
    
    Expression *simplifyMonomial = [[Expression expressionForString:@"2(x*x)^2"] simplified];
    XCTAssertTrue([simplifyMonomial isEqualTo:[Expression expressionForString:@"2x^4"]], @"Simplify monomial");
    
    Expression *likeTerms = [Expression expressionForString:@"2(y-1)"];
    XCTAssertFalse([likeTerms isLikeTermsWith:[DecimalNumber zero]], @"Like terms");
    
    Expression *degree = [Expression expressionForString:@"2(x*2x*x)^2^4"];
    XCTAssertEqual([[degree monomialDegreeOfVariable:@"x"] intValue], (long long)24, @"Degree");
    XCTAssertEqual([[degree monomialCoefficient] numberValue].value, 512.0, @"Coefficient");
    
    simplifyMonomial = [[Expression expressionForString:@"x^3/3"] simplified];
    XCTAssertTrue([simplifyMonomial isEqualTo:[Expression expressionForString:@"1/3x^3"]], @"simplify");
    
    Expression *combineLikeTerms = [[Expression expressionForString:@"x+x"] simplified];
    XCTAssertTrue([combineLikeTerms isEqualTo:[Expression expressionForString:@"2x"]], @"combine");
    combineLikeTerms=[[Expression expressionForString:@"2x+x"] simplified];
    XCTAssertTrue([combineLikeTerms isEqualTo:[Expression expressionForString:@"3x"]], @"Combine");
    
    combineLikeTerms = [[Expression expressionForString:@"(x+x)*x+x*x"] simplified];
    XCTAssertTrue([combineLikeTerms isEqualTo:[Expression expressionForString:@"3x^2"]], @"Combine a lot");
    
    Expression *threeXCubedOverThree = [Expression expressionForString:@"3*x^3/3"];
    XCTAssertTrue([[threeXCubedOverThree simplified] isEqualTo:[Expression expressionForString:@"x^3"]], @"Cancel");
}

- (void)testImplicitFunction {
    ImplicitFunction circle = [@"x^2+y^2=36" analyzeImplicitFunctionForVariable:@"x" andVariable:@"y"];
    NumberRelationship onCircle = circle(6,0,.0001);
    XCTAssertEqual(onCircle, equalTo,@"Test implicit function");
    NumberRelationship origin = circle(0,0,.00001);
    XCTAssertEqual(origin, lessThan,@"Test origin");
    NumberRelationship wayOut = circle(100,100,.0001);
    XCTAssertEqual(wayOut, greaterThan,@"Test far off point");
    NumberRelationship intermediate = circle(-6/sqrt(2),6/sqrt(2),.0001);
    XCTAssertEqual(intermediate, equalTo,@"Test point on circle");
}

- (void)testRounding {
    XCTAssertEqualObjects([@"39" roundDecimalPlaces:0], @"39", @"Don't round");
    XCTAssertEqualObjects([@"39" roundDecimalPlaces:-1], @"40", @"Round up");
    XCTAssertEqualObjects([@"196" roundDecimalPlaces:-1], @"200", @"Round up twice");
    XCTAssertEqualObjects([@"950" roundDecimalPlaces:-2], @"1000", @"Round up far");
    XCTAssertEqualObjects([@"348.97" roundDecimalPlaces:1], @"349", @"Round up decimals");
    XCTAssertEqualObjects([@"343.53" roundDecimalPlaces:1], @"343.5", @"Round simple decimal");
    XCTAssertEqualObjects([@"19.5839952" roundDecimalPlaces:5], @"19.584", @"Round imprecise");
    XCTAssertEqualObjects([@"19.5839952" roundDecimalPlaces:5 precise:YES], @"19.58400", @"Round precise");
    XCTAssertEqualObjects([@"987654321" roundDecimalPlaces:-3 precise:YES], @"987654000", @"Negative decimal places precise");
    XCTAssertEqualObjects([@"4321.0" roundDecimalPlaces:4 precise:YES], @"4321.0000", @"Increase precision");
    XCTAssertEqualObjects([@"-32.84" roundDecimalPlaces:3 precise:YES], @"-32.840", @"Transfer negative");
    XCTAssertEqualObjects([@"300" roundDecimalPlaces:-1 precise:YES], @"3.0×10^2", @"Round sig figs uses scientific notation");
    XCTAssertEqualObjects([@"300" roundDecimalPlaces:0 precise:YES], @"300.", @"Round to 0");
    XCTAssertEqualObjects([@"4500000000000000000000" roundDecimalPlaces:0], @"4.5×10^21", @"Scientific notation");
    XCTAssertEqualObjects([@"0.000000000000000000045" roundDecimalPlaces:30], @"4.5×10^-20", @"Negative Scientific notation");
    XCTAssertEqualObjects([@"0.000000000000000000045" roundDecimalPlaces:30 precise:YES], @"4.5000000000×10^-20", @"Precise negative Scientific notation");
    
    NSLog(@"End rounding");
}

- (void)testRoundSigFigs {
    Setting *previous = [self setSetting:SIG_FIGS_SETTING toValue:1];
    
    DecimalNumber *number = [DecimalNumber decimalNumberWithString:@"370"];
    number.significantFigures=1;
    XCTAssertEqualObjects([number display], @"400", @"Sig figs round away");
    NSString *tenToThe24TimesTenToTheNegative13 = [[@"10^24*10^-13" analyzeExpression] display];
    XCTAssertEqualObjects(tenToThe24TimesTenToTheNegative13, @"1×10^11", @"Multiply with sig figs");
    
    [self setSettingBack:previous];
}

- (void)antiderivOf:(NSString *)expression is:(NSString *)other withVariable:(NSString *)variable comment:(NSString *)comment {
    Expression *derivative = [Expression expressionForString:expression];
    Expression *anti = [derivative antiderivativeWithRespectTo:variable];
    Expression *shouldBe = [Expression expressionForString:other];
    NSString *error = [comment stringByAppendingFormat:@" %@ ≠ %@", anti.display, shouldBe.display];
    XCTAssertEqualObjects(anti.display, shouldBe.display, @"%@", error);
}

- (void)testAntiderivative {
    
    [self antiderivOf:@"3x^2" is:@"x^3" withVariable:@"x" comment:@"power rule and cancelling"];
    
    [self antiderivOf:@"4x^2+3x+1" is:@"4/3x^3+3/2*x^2+x" withVariable:@"x" comment:@"Addition"];
    
    [self antiderivOf:@"3 x" is:@"3/2*x^2" withVariable:@"x" comment:@"Glitch"];
    
    [self antiderivOf:@"x/2" is:@"1/2/2*x^2" withVariable:@"x" comment:@"Division by constant"];
    
    [self antiderivOf:@"1/(x+1)" is:@"ln(abs(x+1))" withVariable:@"x" comment:@"Substitution"];
    
    [self antiderivOf:@"3sqrt(x)" is:@"2x^1.5" withVariable:@"x" comment:@"Square root"];
}

- (void)testBaseConversion {
    NSString *converted = [@"F80B" convertBase:16 toBase:2];
    XCTAssertEqualObjects(converted, @"1111100000001011", @"convert base");
    converted = [@"680B" convertBase:16 toBase:2];
    XCTAssertEqualObjects(converted, @"110100000001011", @"convert");
    
    //reverse
    converted = [@"110100000001011" convertBase:2 toBase:16];
    XCTAssertEqualObjects(converted, @"680B", @"convert");
}

- (void)testSimplifyMore {
    Expression *fiveSqrt50 = [[Expression expressionForString:@"5sqrt(50)"] simplified];
    XCTAssertTrue([fiveSqrt50 isEqualTo:[Expression expressionForString:@"25sqrt(2)"]], @"Simplify");
    Expression *division = [[Expression expressionForString:@"(2+4-8x)/2"] simplified];
    XCTAssertTrue([division isEqualTo:[Expression expressionForString:@"3-4x"]], @"Division");
    NSSet *factors = [[Expression expressionForString:@"2+4-8x"] factors];
    XCTAssertTrue([factors containsExpression:[DecimalNumber number:2]], @"Have factors");
    factors = [[Expression expressionForString:@"-8x"] factors];
    XCTAssertTrue([factors containsExpression:[DecimalNumber number:2]], @"Negative factors");
    factors = [[Expression expressionForString:@"-8"] factors];
    XCTAssertTrue([factors containsExpression:[DecimalNumber number:2]], @"Negative factors");
    //Expression *negativeXPlus3 = [[Expression expressionForString:@"((-1)*(x))+3"] simplified];
    //STAssertTrue([negativeXPlus3 isEqualTo:[Expression expressionForString:@"-x+3"]], @"distribute negative");
}

- (void)testConstant {
    Expression *constantWithRespectToX = [Expression expressionForString:@"4*x+6x"];
    BOOL notConstant = [constantWithRespectToX isConstantWithRespectTo:@[@"x"]];
    XCTAssertFalse(notConstant, @"Good");
    BOOL constant = [constantWithRespectToX isConstantWithRespectTo:@[@"y", @"z"]];
    XCTAssertTrue(constant, @"Good");
}

- (void)testImplicitStuff {
    Expression *cubic = [Expression expressionForString:@"x^3+y^3-9xy"];
    ImplicitValue function = [cubic implicitValueWithInput:@"x" andGuess:@"y"];
    double value = function(1.7390, .3, 40);
    XCTAssertEqualWithAccuracy(.3385, value, .001, @"Cubic");
}

- (void)testFunction2Inputs {
    ExpressionType xyz = [Expression expressionForString:@"1/2*8+x+y+z" withVariables:@[@"x", @"y", @"z"]];
    Function2Inputs function = [xyz functionWithVariables:@"x" :@"y"];
    XCTAssertEqual(function(2, 3), 9.0, @"An unbound variable contributes zero");
    xyz = [Expression expressionForString:@"(z+2)+6" withVariables:@[@"z"]];
    function = [xyz functionWithVariables:@"x" :@"y"];
    XCTAssertEqual(function(2, 3), 8.0, @"An unbound variable does not zero the surrounding expression");
    Function3Inputs functionWithZ = [xyz functionWithVariables:@"x" :@"y" :@"z"];
    XCTAssertEqual(functionWithZ(2, 3, 4), 12.0, @"The supplied third input contributes its actual value");
}

- (void)testExpressionMake {
    Expression *tanT = [Expression expressionForString:@"tan(t)" withVariables:@[@"t"]];
    XCTAssertTrue([tanT functionWithVariable:@"t"](1), @"interpret tangent different from t");
}

- (void)testDecimalNumberStorageAndDisplay {
    DecimalNumber *fourteen = [[DecimalNumber alloc] initWithInt:14];
    XCTAssertEqual((long long)14, [fourteen intValue], @"storing and retrieving ints");
    
    long long bigNumberLong = (LONG_LONG_MAX-10)/10000000000;
    DecimalNumber *bigNumber = [[DecimalNumber alloc] initWithInt:bigNumberLong];
    XCTAssertEqual(bigNumberLong, [bigNumber intValue], @"storing and retrieving big numbers");
    
    DecimalNumber *fiveForty = [[DecimalNumber alloc] initWithInt:540];
    XCTAssertEqual((long long)540, [fiveForty intValue], @"storing number ending in zeros");
    XCTAssertEqualObjects([fiveForty stringValue], @"540", @"display int");
    
    DecimalNumber *fraction = [[DecimalNumber alloc] initWithDouble:4.32];
    double doubleValue = [fraction doubleValue];
    XCTAssertEqualWithAccuracy((double)4.32, (double)doubleValue, .0001, @"storing and retrieving doubles");
    XCTAssertEqualObjects([[fraction stringValue] roundDecimalPlaces:7], @"4.32", @"display double");
    
    void(^testStorageAndRetrievalOfDouble)(double) = ^(double value) {
        DecimalNumber *doubleNumber = [[DecimalNumber alloc] initWithDouble:value];
        NSString *errorMessage = [NSString stringWithFormat:@"store and retrieve %g", value];
        XCTAssertEqualWithAccuracy([doubleNumber doubleValue], value, .0000000001, @"error %@", errorMessage);
    };
    
    testStorageAndRetrievalOfDouble(.000004);
    testStorageAndRetrievalOfDouble(146);
    testStorageAndRetrievalOfDouble(1000.001);
    testStorageAndRetrievalOfDouble(390000);
    testStorageAndRetrievalOfDouble(-4500);
    testStorageAndRetrievalOfDouble(-17.42642);
    
    void(^testStorageAndRetrievalOfString)(NSString *) = ^(NSString *number) {
        DecimalNumber *stringNumber = [[DecimalNumber alloc] initWithString:number];
        NSString *errorMessage = [@"store and retrieve " stringByAppendingString:number];
        XCTAssertEqualObjects([stringNumber stringValue], number, @"%@", errorMessage);
    };
    
    testStorageAndRetrievalOfString(@"53");
    testStorageAndRetrievalOfString(@"46.532");
    testStorageAndRetrievalOfString(@"0.435");
    testStorageAndRetrievalOfString(@"0.3535");
}

- (void)testNumberComparisons {
    XCTAssertTrue([[DecimalNumber decimalNumberWithString:@"8.2345"] isGreaterThan:[DecimalNumber decimalNumberWithString:@"8.234"]], @"Greater than");
    
    XCTAssertTrue([[DecimalNumber two] isLessThan:[DecimalNumber e]], @"Simple comparison");
}

- (void)testDecimalNumberSimpleOperations {
    [self testNumberComparisons];
    //STAssertTrue([(id)[[DecimalNumber imaginaryZero] decimalNumberByAdding:[DecimalNumber imaginaryZero]] lengthInDigits], @"Add Imaginary Zeros");
    
    //STAssertTrue([(id)[[DecimalNumber imaginaryZero] decimalNumberByMultiplyingBy:[DecimalNumber imaginaryZero]] lengthInDigits], @"Multiply Imaginary Zeros");
    
    //STAssertEquals([(id)[DecimalNumber decimalNumberWithString:@"10"] simpleDivide:[DecimalNumber decimalNumberWithString:@"2"]], (unsigned char)5, @"Simple Divide");
    
    void(^test)(NSString *, NSString *, NSString *, NSString *, SEL) = ^(NSString *first, NSString *second, NSString *answer, NSString *operation, SEL selector) {
        DecimalNumber *number = [[DecimalNumber alloc] initWithString:first];
        DecimalNumber *other = [[DecimalNumber alloc] initWithString:second];
        
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Warc-performSelector-leaks"
        DecimalNumber *final = [number performSelector:selector withObject:other];
#pragma clang diagnostic pop
        
        NSString *error = [NSString stringWithFormat:@"%@%@%@=%@", first, operation, second, final];
        
        XCTAssertEqualObjects(answer, [[final stringValue] roundDecimalPlaces:30],@"%@", error);
    };
    void(^testAdd)(NSString *, NSString *, NSString *) = ^(NSString *first, NSString *second, NSString *sum) {
        test(first, second, sum, @"+", @selector(decimalNumberByAddingDecimalNumber:));
    };
    void(^testSubtract)(NSString *, NSString *, NSString *) = ^(NSString *first, NSString *second, NSString *difference) {
        test(first, second, difference, @"-", @selector(decimalNumberBySubtractingDecimalNumber:));
    };
    void(^testMultiply)(NSString *, NSString *, NSString *) = ^(NSString *first, NSString *second, NSString *product) {
        test(first, second, product, @"*", @selector(decimalNumberByMultiplyingByDecimalNumber:));
    };
    void(^testDivide)(NSString *, NSString *, NSString *) = ^(NSString *first, NSString *second, NSString *quotient) {
        test(first, second, quotient, @"/", @selector(decimalNumberByDividingByDecimalNumber:));
    };
    testAdd(@"12345", @"98765", @"111110");
    testAdd(@"3.24", @"0.045", @"3.285");
    testAdd(@"3.24i", @"-0.045i", @"3.195i");
    testAdd(@"-3.24", @"0.045", @"-3.195");
    
    testSubtract(@"88888", @"6253", @"82635");
    testSubtract(@"88888i", @"99999i", @"-11111i");
    testSubtract(@"10000", @"9999", @"1");
    testSubtract(@"9999", @"10000", @"-1");
    
    testMultiply(@"5", @"6", @"30");
    testMultiply(@"15", @"17", @"255");
    testMultiply(@"23.52i", @"-35.112", @"-825.83424i");
    testMultiply(@"-0.0004", @".0345", @"-0.0000138");
    
    testDivide(@"50", @"5", @"10");
    testDivide(@"1.45", @"5", @"0.29");
    testDivide(@"-825.83424i", @"-35.112", @"23.52i");
    testDivide(@"-.0000138", @".0345", @"-0.0004");
    testDivide(@"1", @"3", @"0.333333333333333333333333333333");
    testDivide(@"1", @"0", @"∞");
    
    XCTAssertEqualObjects([[[[DecimalNumber alloc] initWithInt:5] factorial] stringValue], @"120", @"test factorial");
    
    //DecimalNumber *threeHundredFactorial = [[[DecimalNumber alloc] initWithInt:300] factorial];
    //DecimalNumber *twoNinetyNineFactorial = [[[DecimalNumber alloc] initWithInt:299] factorial];
    //DecimalNumber *realThreeHundred = [[DecimalNumber alloc] initWithInt:300];
    //DecimalNumber *calculatedThreeHundredFactorial = [twoNinetyNineFactorial decimalNumberByMultiplyingBy:realThreeHundred];
    //STAssertEqualObjects([calculatedThreeHundredFactorial stringValue], [threeHundredFactorial stringValue], @"Multiply big numbers");
    //DecimalNumber *threeHundred = [threeHundredFactorial decimalNumberByDividingByDecimalNumber:twoNinetyNineFactorial];
    //STAssertEquals((long long)300, [threeHundred intValue], @"Divide Factorial");
}

- (void)testEquationSlopes {
    PolarEquation *polar = [[PolarEquation alloc] initWithFunction:THETA];
    ParametricEquation *parametric = [polar parametricEquationRepresentation];
    NSLog(@"Parametric:%@", parametric);
    Function slope = [polar slopes];
    NSLog(@"Slope at 2:%g", slope(2));
    NSLog(@"Slope at π:%g", slope(M_PI));
    NSLog(@"Sope at 8:%g", slope(8));
}

- (void)testFunction3Inputs {
    ExpressionType expression = [Expression expressionForString:@"x+y+z"];
    Function3Inputs function = [expression functionWithVariables:@"x" :@"y" :@"z"];
    double value = function(3, 4, 5);
    XCTAssertEqualWithAccuracy(value, 12.0, .00001);
    XCTAssertFalse(isnan(value));
}

- (void)testImplicitSlope {
    ExpressionType expression = [Expression expressionForString:@"x^2+y^2-25"];
    ImplicitValue2 slope = [expression implicitSlopeWithGuesses:@"x" :@"y"];
    double aslope =slope(5/sqrt(2),5/sqrt(2),0,100);
    XCTAssertFalse(isnan(aslope), @"nan");
    XCTAssertEqualWithAccuracy(aslope, -1.0, .0001, @"Slope of implicit");
    aslope = slope(5/sqrt(2),-5/sqrt(2),0, 100);
    XCTAssertFalse(isnan(aslope), @"nan");
    XCTAssertEqualWithAccuracy(aslope, 1.0, .0001, @"Slope");
}

- (void)testImplicitRoots {
    Root rootFinder = [[Expression expressionForString:@"x+y-5"] implicitRootWithGuess:@"x" toBeZero:@"y"];
    double root = rootFinder(8, 100);
    XCTAssertFalse(isnan(root), @"nan");
    XCTAssertEqualWithAccuracy(root, 5.0, .0001, @"root of implicit");
    rootFinder = [[Expression expressionForString:@"y-x^2+4"] implicitRootWithGuess:@"x" toBeZero:@"y"];
    root = rootFinder(4, 100);
    XCTAssertFalse(isnan(root), @"nan");
    XCTAssertEqualWithAccuracy(root, 2., 0.00001);
}

- (void)testImplicitExtrema {
    ImplicitValue extrema = [[Expression expressionForString:@"y-x^2+4"] implicitExtremaWithGuesses:@"x" :@"y"];
    double extreme = extrema(4, 4, 100);
    XCTAssertFalse(isnan(extreme), @"nan");
    XCTAssertEqualWithAccuracy(extreme, 0.0, .00001, @"Extreme of parabola");
    
    extrema = [[Expression expressionForString:@"(x-9)^2/4+(y-9)^2/9-1"] implicitExtremaWithGuesses:@"x" :@"y"];
    extreme = extrema(8, 11.5, 100);
    XCTAssertFalse(isnan(extreme), @"Shouldn't be nan");
    XCTAssertEqualWithAccuracy(extreme, 9.0, .0001, @"Extreme finding");
    
    extrema = [[Expression expressionForString:@"x^3+y^3-9xy"] implicitExtremaWithGuesses:@"x" :@"y"];
    extreme = extrema(4, 5, 100);
    XCTAssertFalse(isnan(extreme));
    XCTAssertEqualWithAccuracy(3.78, extreme, .01, @"Extreme of implicit");
}

- (void)testGoodnessOfFit {
    NumberDoubleList *doubleList = [[NumberDoubleList alloc] initWithLength:4];
    //example from http://www.stat.yale.edu/Courses/1997-98/101/chigf.htm
    //there is a problem with this example. The 100 rolls actually count 101
    [doubleList setValues:[NumberValue value:.58] :[NumberValue value:48] atIndex:0];
    [doubleList setValues:[NumberValue value:.345] :[NumberValue value:35] atIndex:1];
    [doubleList setValues:[NumberValue value:.07] :[NumberValue value:15] atIndex:2];
    [doubleList setValues:[NumberValue value:.005] :[NumberValue value:3] atIndex:3];
    NumberValue *chiSquared = [doubleList goodnessOfFit];
    //actual value calculated with http://graphpad.com/quickcalcs/chisquared2/
    XCTAssertEqualWithAccuracy([chiSquared value], 23.133, .001, @"Chi Squared value for goodness of fit");
    XCTAssertTrue([doubleList probAssumingNullHypothesisGOF]<.0001, @"Chi squared probability");
    
    doubleList = [[NumberDoubleList alloc] initWithLength:5];
    [doubleList setValues:[NumberValue value:.2] :[NumberValue value:8] atIndex:0];
    [doubleList setValues:[NumberValue value:.2] :[NumberValue value:9] atIndex:1];
    [doubleList setValues:[NumberValue value:.1] :[NumberValue value:1] atIndex:2];
    [doubleList setValues:[NumberValue value:.2] :[NumberValue value:9] atIndex:3];
    [doubleList setValues:[NumberValue value:.3] :[NumberValue value:4] atIndex:4];
    XCTAssertEqualWithAccuracy([doubleList probAssumingNullHypothesisGOF], .1119466, .001, @"Probability value for GOF test");
}

@end
