//
//  CalculatorBrain.m
//  Calculator
//
//  Created by Lee Danilek on 6/23/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "CalculatorBrain.h"
#import "Equation.h"
#import "NSArray+Convenience.h"
#import "Setting.h"
#import "UIColor+Convenience.h"
#import "NSDecimalNumber+AdvancedMath.h"
#import "Variables.h"
#import "Expression.h"

@interface CalculatorBrain ()
@property (strong, nonatomic) NSMutableArray * expressions;//nsdictionaries of info
@property (strong, nonatomic) NSMutableString *expression;
@property (strong, nonatomic) NSMutableArray *operandStack;
@end

@implementation CalculatorBrain

@synthesize equations=_equations;

- (BOOL)inconsistentExpressionAtIndex:(int)index {
    return ![[[self.expressions objectAtIndex:index] objectForKey:ANALYZEEXPRESSION] isConstant];
}

- (void)moveOperandUp:(int)index {
    if (index>0) {
        id operandToMove = [self.operandStack objectAtIndex:index];
        id operandAbove = [self.operandStack objectAtIndex:index-1];
        [self.operandStack replaceObjectAtIndex:index-1 withObject:operandToMove];
        [self.operandStack replaceObjectAtIndex:index withObject:operandAbove];
    }
}

- (void)moveOperandDown:(int)index {
    if (index+1<self.operandStack.count) {
        id operandToMove = [self.operandStack objectAtIndex:index];
        id operandBelow = [self.operandStack objectAtIndex:index+1];
        [self.operandStack replaceObjectAtIndex:index+1 withObject:operandToMove];
        [self.operandStack replaceObjectAtIndex:index withObject:operandBelow];
    }
}

@synthesize operandStack=_operandStack;

- (NSMutableArray *)operandStack {
    if (!_operandStack) {
        _operandStack=[NSMutableArray array];
    }
    return _operandStack;
}

- (void)pushOperand:(NumberValue *)operand {
    NSLog(@"Push Operand:%@", operand);
    [self.operandStack addObject:operand];
}

- (NumberValue *)popOperandOffStack {
    NumberValue *operand = [self.operandStack lastObject];
    if (operand) {
        [self.operandStack removeLastObject];
    } else {
        operand=[NumberValue value:0];
    }
    return operand;
}

- (BOOL)rpn {
    return [Setting valueForSettingTitle:@"Reverse Polish Notation"];
}

- (void)clearPressed {
    self.operandStack=nil;
    self.expression=nil;
}

@synthesize expression=_expression;

- (NSString *)expressionToDisplay {
    return [self.expression copy];
}

- (void)digitPressed:(NSString *)digit atIndex:(int)index {
    [self.expression insertString:digit atIndex:index];
}

- (NumberValue *)performOperation:(NSString *)operation {
    NSLog(@"Operation:%@", operation);
    if ([operation isEqualToString:@"+"]) {
        return [[self popOperandOffStack] add:[self popOperandOffStack]];
    } else if ([operation isEqualToString:@"-"]) {
        NumberValue *difference = [self popOperandOffStack];
        NumberValue *bigNumber = [self popOperandOffStack];
        NumberValue *subtracted = [bigNumber subtract:difference];
        return subtracted;
    } else if ([operation equals:@"*"]) {
        return [[self popOperandOffStack] multiplyBy:[self popOperandOffStack]];
    } else if ([operation equals:@"/"]) {
        NumberValue *divisor = [self popOperandOffStack];
        return [[self popOperandOffStack] divideBy:divisor];
    } else if ([operation equals:@"sqrt"]) {
        return [[self popOperandOffStack] squareRoot];
    } else if ([operation equals:@"!"]) {
        return [[self popOperandOffStack] factorial];
    } else if ([operation equals:@"sin"]) {
        return [(id)[self popOperandOffStack] sine];
    } else if ([operation equals:@"^"]) {
        NumberValue *exponent = [self popOperandOffStack];
        return [[self popOperandOffStack] toPower:exponent];
    } else if ([operation equals:@"log"]) {
        return [[self popOperandOffStack] logBase10];
    } else if ([operation equals:@"ln"]) {
        return [[self popOperandOffStack] logNatural];
    } else if ([operation equals:@"abs"]) {
        return [[self popOperandOffStack] absoluteValue];
    } else if ([operation equals:@"int"]) {
        return [[self popOperandOffStack] integer];
    } else if ([operation equals:@"%"]) {
        return [[self popOperandOffStack]divideBy:[NumberValue value:100]];
    } else if ([operation equals:@"cos"]) {
        return [(id)[self popOperandOffStack] cosine];
    } else if ([operation equals:@"tan"]) {
        return [(id)[self popOperandOffStack] tangent];
    } else if ([operation equals:@"asin"]) {
        return [[self popOperandOffStack] arcsine].numberValue;
    } else if ([operation equals:@"acos"]) {
        return [[self popOperandOffStack] arccosine].numberValue;
    } else if ([operation equals:@"atan"]) {
        return [[[self popOperandOffStack] arctangent] numberValue];
    } else if ([operation equals:@"csc"]) {
        return [(id)[self popOperandOffStack] cosecant];
    } else if ([operation equals:@"sec"]) {
        return [(id)[self popOperandOffStack] secant];
    } else if ([operation equals:@"cot"]) {
        return [(id)[self popOperandOffStack] cotangent];
    } else if ([operation equals:@"acsc"]) {
        return [[self popOperandOffStack] arccosecant].numberValue;
    } else if ([operation equals:@"asec"]) {
        return [[self popOperandOffStack] arcsecant].numberValue;
    } else if ([operation equals:@"acot"]) {
        return [[self popOperandOffStack] arccotangent].numberValue;
    }
    NSLog(@"RPN unrecognized operation:%@", operation);
    abort();
}

- (void)operationPressed:(NSString *)operation atIndex:(int)index {
    if (self.rpn) {
        if (self.expression.length) {
            [self equalsPressed];
        }
        [self pushOperand:[self performOperation:operation]];
    } else {
        [self.expression insertString:operation atIndex:index];
    }
}

- (void)equalsPressed {
    if (self.rpn) {
        NumberValue *inDisplay = [[self.expression copy] analyzeExpression];
        [self pushOperand:inDisplay];
    } else {
    [self computeExpression:[self.expression copy]];
    }
    self.expression=nil;
}

- (NSString *)expressionAtIndex:(int)index {
    if (!self.rpn) {
        return [(id <MathExpressionProtocol>)[[self.expressions objectAtIndex:index] objectForKey:ANALYZEEXPRESSION] display];
    } else {
        return nil;
    }
}

- (NSString *)answerAtIndex:(int)index {
    if (!self.rpn) {
        return [(id <MathExpressionProtocol>)[[self.expressions objectAtIndex:index] objectForKey:ANALYZEANSWER] display];
    } else {
        return [(id <MathExpressionProtocol>)[self.operandStack objectAtIndex:index] display];
    }
}

- (NSString *)simplifiedAtIndex:(int)index {
    return [(id <MathExpressionProtocol>)[[self.expressions objectAtIndex:index] objectForKey:ANALYZESIMPLIFIED] display];
}

- (NSString *)derivativeAtIndex:(int)index {
    return [(id <MathExpressionProtocol>)[[self.expressions objectAtIndex:index] objectForKey:ANALYZEDERIVATIVE] display];
}

- (void)simplifyExpressionAtIndex:(int)index {
    if (BETA_TESTING) {
        [TestFlight passCheckpoint:@"Simplified Expression"];
    }
    id <MathExpressionProtocol> simplified = [[self.expressions objectAtIndex:index] objectForKey:ANALYZESIMPLIFIED];
    if (![[self answerAtIndex:index] equals:[simplified display]]) {
        NSMutableDictionary *mutableExpression = [[NSMutableDictionary alloc] initWithDictionary:[self.expressions objectAtIndex:index]];
        [mutableExpression setObject:[[self.expressions objectAtIndex:index] objectForKey:ANALYZEEXPRESSION] forKey:ANALYZESIMPLIFIED];
        [mutableExpression setObject:simplified forKey:ANALYZEEXPRESSION];
        [self.expressions replaceObjectAtIndex:index withObject:[mutableExpression copy]];
    }
}

- (void)differentiateExpressionAtIndex:(int)index {
    if (BETA_TESTING) {
        [TestFlight passCheckpoint:@"Differentiated Expression"];
    }
    id differentiated = [[self.expressions objectAtIndex:index] objectForKey:ANALYZEDERIVATIVE];
    NSMutableDictionary *mutableExpression = [[NSMutableDictionary alloc] initWithDictionary:[self.expressions objectAtIndex:index]];
    [mutableExpression setObject:differentiated forKey:ANALYZEANSWER];
    [self.expressions replaceObjectAtIndex:index withObject:[mutableExpression copy]];
}

@synthesize expressions=_expressions;

- (NSMutableArray *)expressions {
    if (!_expressions) {
        _expressions=[NSMutableArray array];
    }
    return _expressions;
}

- (void)setExpressions:(NSMutableArray *)expressions {
    _expressions=expressions;
}

- (void)deleteExpressionIndex:(int)index {
    if (self.rpn) {
        [self.operandStack removeObjectAtIndex:index];
    } else {
    [self.expressions removeObjectAtIndex:index];
    }
}

- (int)expressionCount {
    if (self.rpn) {
        return self.operandStack.count;
    } else {
    return [self.expressions count];
    }
}

- (Cartesian)cartesianCoordinateFromPolarCoordinate:(Polar)polarCoordinate {
    Cartesian cartesian;
    cartesian.x=cos(polarCoordinate.theta)*polarCoordinate.r;
    cartesian.y=sin(polarCoordinate.theta)*polarCoordinate.r;
    return cartesian;
}

- (Function)functionForEquation:(NSString *)equation variable:(NSString *)variable {
    Function function = [equation analyzeFunctionForVariable:variable];
    return function;
}

- (Function)functionForEquation:(Equation *)equation {
    return [self functionForEquation:equation.functionString variable:equation.variable];
}

#define EQUATIONS_ARRAY_KEY @"Array of All Equations"

- (NSArray *)equations {
    if (!_equations) {
        _equations = [[self allEquations] convertToEquations];
    }
    return _equations;
}

- (NSArray *)equationsForType:(EquationType)equationType {
    return [self.equations filter:^BOOL(Equation *equation) {
        return equation.type==equationType;
    }];
}

+ (NSArray *)defaultEquations {
    Equation *x = [[Equation alloc] initWithFunction:@"x" variable:@"x"];
    Equation *xcubed = [[Equation alloc] initWithFunction:@"x^3" variable:@"x"];
    xcubed.color=[UIColor blueColor];
    Equation *tangent = [[Equation alloc] initWithFunction:@"tan(x)" variable:@"x"];
    tangent.color=[UIColor yellowColor];
    Equation *sidewaysParabola = [[Equation alloc] initWithFunction:@"t²" variable:@"t"];
    sidewaysParabola.functionYString=@"t/3";
    sidewaysParabola.color=[UIColor redColor];
    Equation *circle = [[Equation alloc] initWithFunction:@"sin(t)" variable:@"t"];
    circle.functionYString=@"cos(t)";
    circle.color=[UIColor orangeColor];
    Equation *spiral = [[Equation alloc] initWithFunction:THETA variable:THETA];
    spiral.color=[UIColor greenColor];
    Equation *ellipse = [[Equation alloc] initWithFunction:@"(x-5)^2/4+(y-4)^2/9≤1" variable:@"y"];
    ellipse.color=[UIColor blackColor];
    
    return [NSArray arrayWithObjects:[x archiveCopy], [xcubed archiveCopy], [tangent archiveCopy], [sidewaysParabola archiveCopy], [circle archiveCopy], [spiral archiveCopy], [ellipse archiveCopy], nil];
}

- (NSArray *)allEquations {
    if (![[NSUserDefaults standardUserDefaults] arrayForKey:EQUATIONS_ARRAY_KEY]) {
        [[NSUserDefaults standardUserDefaults] setObject:[self.class defaultEquations] forKey:EQUATIONS_ARRAY_KEY];
        [[NSUserDefaults standardUserDefaults] synchronize];
    }
    return [[NSUserDefaults standardUserDefaults] arrayForKey:EQUATIONS_ARRAY_KEY];
}

- (void)replaceEquation:(Equation *)oldEquation withEquation:(Equation *)newEquation {
    if (oldEquation.functionString.length||![[oldEquation.color name] equals:@"Black"]||oldEquation.type!=EquationTypeFunction) {//not new equation
        NSMutableArray *currentEquations = [NSMutableArray arrayWithArray:[self allEquations]];
        NSDictionary *hashableOldEquation = [oldEquation archiveCopy];
        NSDictionary *hashableNewEquation = [newEquation archiveCopy];
        int indexOfOld = [currentEquations indexOfObject:hashableOldEquation];
        [currentEquations replaceObjectAtIndex:indexOfOld withObject:hashableNewEquation];
        [[NSUserDefaults standardUserDefaults] setObject:[currentEquations copy] forKey:EQUATIONS_ARRAY_KEY];
        [[NSUserDefaults standardUserDefaults] synchronize];
        
        Equation *equationStored = [[self.equations filter:^BOOL(Equation *equationInMyEquations) {
            return [equationInMyEquations isEqualToEquation:oldEquation];
        }] lastObject];
        NSMutableArray *mutableEquations = [self.equations mutableCopy];
        [mutableEquations replaceObjectAtIndex:[mutableEquations indexOfObject:equationStored] withObject:newEquation];
        self.equations=[mutableEquations copy];
    } else {
        [self storeEquation:newEquation];
    }
}

- (void)storeEquation:(Equation *)equation {
    NSMutableArray *currentEquations = [NSMutableArray arrayWithArray:[self allEquations]];
    [currentEquations addObject:[equation archiveCopy]];
    [[NSUserDefaults standardUserDefaults] setObject:[currentEquations copy] forKey:EQUATIONS_ARRAY_KEY];
    [[NSUserDefaults standardUserDefaults] synchronize];
    self.equations = [self.equations arrayByAddingObject:equation];
}

- (void)removeEquationDictionary:(NSDictionary *)equationDictionary {
    NSMutableArray *currentEquations = [NSMutableArray arrayWithArray:[self allEquations]];
    NSDictionary *archive = equationDictionary;//new version
    
    [currentEquations removeObject:archive];
    
    [[NSUserDefaults standardUserDefaults] setObject:[currentEquations copy] forKey:EQUATIONS_ARRAY_KEY];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (void)removeEquation:(Equation *)equation {
    [self removeEquationDictionary:[equation archiveCopy]];
    NSArray *allButEquation = [self.equations filter:^BOOL(Equation *equationInMyEquations) {
        BOOL equal = [equationInMyEquations isEqualToEquation:equation];
        return (BOOL)!equal;
    }];
    self.equations=allButEquation;
}

- (NSArray *)graphEquations {
    return [self.equations filter:^BOOL(Equation *equation) {
        return equation.graph;
    }];
}

- (NSArray *)functionsForParametric:(Equation *)equation {
    if (equation.type==EquationTypeParametric) {
        Function first = [self functionForEquation:equation.functionString variable:equation.variable];
        Function second = [self functionForEquation:equation.functionYString variable:equation.variable];
        return [NSArray arrayWithObjects:first, second, nil];
    } else {
        return [NSArray arrayWithObject:[self functionForEquation:equation]];
    }
}

- (NSArray *)tableEquations {
    return [[self.equations filter:^BOOL(Equation *equation) {
        return equation.table;
    }] reverseArray];
}

#define PROCESS_SPEED 15

- (void)deleteCharacterAtIndex:(int)index
{
    if (self.expression.length) {
        [self.expression replaceCharactersInRange:NSMakeRange(index, 1) withString:@""];
    }
}

- (void)computeExpression:(NSString *)expression
{
    NSDictionary *expressionInfo = [expression analyze];
    NumberValue *value = [expressionInfo objectForKey:ANALYZEANSWER];
    [Variables setVariable:@"Ans" toValue:value];
    [self.expressions addObject:expressionInfo];
}
#define SHOULD_NOT_CHANGE_EQUATION_DICTIONARY @"Shouldn't change equations"

- (NSMutableString *)expression {
    if (!_expression) {
        _expression=[NSMutableString string];
    }
    return _expression;
}

- (id)init
{
    if (self=[super init]) {
        BOOL shouldChangeEquations = [[NSUserDefaults standardUserDefaults] boolForKey:SHOULD_NOT_CHANGE_EQUATION_DICTIONARY];
        if (!shouldChangeEquations) {
            [[NSUserDefaults standardUserDefaults] setBool:YES forKey:SHOULD_NOT_CHANGE_EQUATION_DICTIONARY];
            NSMutableArray *equationsToAdd=[NSMutableArray array];
            for (NSDictionary *equationDictionary in [self allEquations]) {
                [self removeEquationDictionary:equationDictionary];
                Equation *updatedEquation = [Equation equationForDictionary:equationDictionary];
                [equationsToAdd addObject:updatedEquation];
            }
            for (Equation *equation in equationsToAdd) {
                [self storeEquation:equation];
            }
        }
    }
    return self;
}

@end
