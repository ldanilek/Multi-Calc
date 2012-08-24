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
#import "PermutComboBrain.h"
#import "NumberValue.h"

@interface CalculatorBrain ()
@property (strong, nonatomic) NSMutableArray * expressions;//nsdictionaries of info
@property (strong, nonatomic) NSMutableArray *operandStack;//rpn only
@property (strong, nonatomic) NSMutableArray *enteredOperandsAndOperations;
@property (strong, nonatomic) NSArray *onScreenExpression;
@property (nonatomic)int cursorIndexInArrayOfExpression;
@property (nonatomic, readonly)int indexInOnScreenExpression;

@property (strong, nonatomic) NSMutableArray *previousOperandsAndOperations;

@property (strong, nonatomic) NSArray *matrices;

@end

@implementation CalculatorBrain

- (NumberValue *)lastOperand {
    return [self.operandStack lastObject];
}

- (void)moveCursorLeft {
    self.cursorIndexInArrayOfExpression--;
}

- (void)moveCursorRight {
    self.cursorIndexInArrayOfExpression++;
}

- (NSMutableArray *)enteredOperandsAndOperations {
    if (!_enteredOperandsAndOperations) {
        _enteredOperandsAndOperations=[NSMutableArray array];
    }
    return _enteredOperandsAndOperations;
}

- (void)restorePreviousExpression {
    self.enteredOperandsAndOperations=self.previousOperandsAndOperations;
    self.onScreenExpression=nil;
    if (!self.previousOperandsAndOperations) {
        self.enteredOperandsAndOperations=[NSMutableArray arrayWithObject:@"Ans"];
        self.onScreenExpression=nil;
    }
}

@synthesize cursorIndexInArrayOfExpression=_cursorIndexInArrayOfExpression;
@synthesize enteredOperandsAndOperations=_enteredOperandsAndOperations;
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

- (void)setEnteredOperandsAndOperations:(NSMutableArray *)enteredOperandsAndOperations {
    _enteredOperandsAndOperations=enteredOperandsAndOperations;
    self.onScreenExpression=nil;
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
    self.enteredOperandsAndOperations=nil;
    self.onScreenExpression=nil;
    self.cursorIndexInArrayOfExpression=0;
}

@synthesize onScreenExpression=_onScreenExpression;

- (NSArray *)onScreenExpression {
    if ([self canUseAttributedStrings]) {
        if (!_onScreenExpression) {
            
            NSMutableArray *expressionString = [NSMutableArray array];
            BOOL inExponent = NO;
            int nestedParenthesis=0;
            int startOfExponentIndex = 0;
            for (int index=0;index<self.enteredOperandsAndOperations.count;index++) {
                NSString *operandOrOperation = [self.enteredOperandsAndOperations objectAtIndex:index];
                if ([operandOrOperation equals:@"^"]) {
                    if (inExponent) {
                        [expressionString addObject:operandOrOperation];
                    } else {
                        startOfExponentIndex=(int)expressionString.count;
                    }
                    inExponent=YES;
                    
                } else if (inExponent) {
                    if ([operandOrOperation equals:@"("]) {
                        nestedParenthesis++;
                        if (startOfExponentIndex!=expressionString.count) {//not first parenthesis
                            [expressionString addObject:operandOrOperation];
                        }
                    } else if ([operandOrOperation equals:@")"]) {
                        nestedParenthesis--;
                        if (nestedParenthesis>0) {
                            [expressionString addObject:operandOrOperation];
                        } else {//out of exponent
                            if (nestedParenthesis) {
                                nestedParenthesis=0;
                                [expressionString addObject:operandOrOperation];
                            }
                            inExponent=NO;
                        }
                    } else {
                        if (!nestedParenthesis) {
                            BOOL stillNumber = [operandOrOperation intValue]||[operandOrOperation equals:@"0"]||[operandOrOperation equals:@"."];
                            BOOL negative = [operandOrOperation equals:@"-"]&&(startOfExponentIndex==expressionString.count);
                            if (!stillNumber&&!negative) {
                                inExponent=NO;
                            }
                        }
                        [expressionString addObject:operandOrOperation];
                    }
                } else {
                    [expressionString addObject:operandOrOperation];
                }
            }
            
            _onScreenExpression=[expressionString copy];
        }
        
        return _onScreenExpression;
    }
    return self.enteredOperandsAndOperations;
}

#ifdef MULTICALC_MAC
#define UIFont NSFont
#define italicSystemFontOfSize boldSystemFontOfSize
static BOOL iPad(void) {
    return NO;
}
#else 
static BOOL iPad(void) {
    return UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM();
}
#endif

- (int)fontSize {
    if (iPad()) {
        return 50;
    } else {
        return 20;
    }
}

- (int)superscript {
    if (iPad()) {
        return 20;
    } else {
        return 10;
    }
}

#ifdef __IPHONE_6_0
- (NSDictionary *)exponentAttributes {
    return [NSDictionary dictionaryWithObjectsAndKeys:[UIFont systemFontOfSize:[self fontSize]/2], NSFontAttributeName, [NSNumber numberWithFloat:[self superscript]], NSBaselineOffsetAttributeName, nil];
}

- (NSDictionary *)digitAttributes {
    return [NSDictionary dictionaryWithObjectsAndKeys:[UIFont boldSystemFontOfSize:[self fontSize]], NSFontAttributeName, [UIColor redColor], NSForegroundColorAttributeName, nil];
}

- (NSDictionary *)functionAttributes {
    return [NSDictionary dictionaryWithObjectsAndKeys:[UIFont italicSystemFontOfSize:[self fontSize]], NSFontAttributeName, [UIColor blueColor], NSForegroundColorAttributeName, nil];
}

- (NSDictionary *)defaultAttributes {
    return [NSDictionary dictionaryWithObjectsAndKeys:[UIFont systemFontOfSize:[self fontSize]], NSFontAttributeName, [UIColor blackColor], NSForegroundColorAttributeName, nil];
}

- (NSAttributedString *)attributedExpression {
    NSDictionary *defaultAttributes = [self defaultAttributes];
    NSMutableAttributedString *attributedExpression = [[NSMutableAttributedString alloc] initWithString:@"" attributes:defaultAttributes];
    BOOL inExponent = NO;
    int nestedParenthesis=0;
    int startOfExponentIndex = 0;
    NSMutableArray *exponentRanges = [NSMutableArray array];
    for (NSString *operandOrOperation in self.enteredOperandsAndOperations) {
        NSAttributedString *operandOrOperationAttributed = [[NSAttributedString alloc] initWithString:operandOrOperation attributes:defaultAttributes];
        if ([operandOrOperation equals:@"^"]&&!inExponent) {
            inExponent=YES;
            startOfExponentIndex=(int)attributedExpression.length;
        } else if (inExponent) {
            if ([operandOrOperation equals:@"("]) {
                nestedParenthesis++;
                if (startOfExponentIndex!=attributedExpression.length) {//not first parenthesis
                    [attributedExpression appendAttributedString:operandOrOperationAttributed];
                }
            } else if ([operandOrOperation equals:@")"]) {
                nestedParenthesis--;
                if (nestedParenthesis>0) {
                    [attributedExpression appendAttributedString:operandOrOperationAttributed];
                } else {//out of exponent
                    inExponent=NO;
                    int lengthOfRange =(int) attributedExpression.length-startOfExponentIndex;
                    [exponentRanges addObject:[NSArray arrayWithObjects:[NSNumber numberWithInt:startOfExponentIndex], [NSNumber numberWithInt:lengthOfRange], nil]];
                    if (nestedParenthesis) {//negative, like (6^3)
                        nestedParenthesis=0;
                        [attributedExpression appendAttributedString:operandOrOperationAttributed];
                    }
                }
            } else {
                if (!nestedParenthesis) {
                    BOOL stillNumber = [operandOrOperation intValue]||[operandOrOperation equals:@"0"]||[operandOrOperation equals:@"."]||[operandOrOperation equals:@"^"];
                    BOOL negative = [operandOrOperation equals:@"-"]&&(startOfExponentIndex==attributedExpression.length);
                    if (!stillNumber&&!negative) {
                        inExponent=NO;
                        int lengthOfRange = (int)attributedExpression.length-startOfExponentIndex;
                        [exponentRanges addObject:[NSArray arrayWithObjects:[NSNumber numberWithInt:startOfExponentIndex], [NSNumber numberWithInt:lengthOfRange], nil]];
                    }
                }
                [attributedExpression appendAttributedString:operandOrOperationAttributed];
            }
        } else {
            BOOL operand = [operandOrOperation intValue]||[operandOrOperation equals:@"0"]||[operandOrOperation equals:@"."];
            BOOL function = ([operandOrOperation length]>1)&&([operandOrOperation hasSuffix:@"("]);
            NSDictionary *attributes=defaultAttributes;
            if (operand) {
                attributes=[self digitAttributes];
            } else if (function) {
                attributes=[self functionAttributes];
            }
            operandOrOperationAttributed = [[NSMutableAttributedString alloc] initWithString:operandOrOperation attributes:attributes];
            if (function) {
                [(NSMutableAttributedString *)operandOrOperationAttributed addAttributes:defaultAttributes range:NSMakeRange(operandOrOperation.length-1, 1)];
            }
            [attributedExpression appendAttributedString:operandOrOperationAttributed];
        }
    }
    if (inExponent) {
        int length = (int)attributedExpression.length-startOfExponentIndex;
        [exponentRanges addObject:[NSArray arrayWithObjects:[NSNumber numberWithInt:startOfExponentIndex], [NSNumber numberWithInt:length], nil]];
    }
    NSDictionary *attributes = [self exponentAttributes];
    for (NSArray *rangeArray in exponentRanges) {
        NSRange range = NSMakeRange([[rangeArray objectAtIndex:0] intValue], [[rangeArray objectAtIndex:1] intValue]);
        [attributedExpression setAttributes:attributes range:range];
    }
    return attributedExpression;
}
#endif

#ifndef MULTICALC_MAC
- (BOOL)canUseAttributedStrings {
    return [[[UILabel alloc] init] respondsToSelector:@selector(setAttributedText:)];
}
#else
- (BOOL)canUseAttributedStrings {
    return YES;
}
#endif

- (NSString *)expressionToDisplay {
    if ([self canUseAttributedStrings]) {
#ifdef __IPHONE_6_0
        return (NSString *)[self attributedExpression];
#endif
    }
    return [[self fullUnattributedExpression] copy];
}

- (void)digitPressed:(NSString *)digit {
    [self.enteredOperandsAndOperations insertObject:digit atIndex:self.cursorIndexInArrayOfExpression];
    self.onScreenExpression=nil;
    self.cursorIndexInArrayOfExpression++;
}

- (void)stringEntered:(NSString *)string {
    for (int index=0; index<string.length; index++) {
        NSString *character = [string substringWithRange:NSMakeRange(index, 1)];
        [self digitPressed:character];
    }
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
    } else if ([operation equals:@"P"]) {
        NumberValue *r = [self popOperandOffStack];
        return [[self popOperandOffStack] permutation:r];
    } else if ([operation equals:@"C"]) {
        NumberValue *r = [self popOperandOffStack];
        return [[self popOperandOffStack] combination:r];
    } else if ([operation equals:@"sin"]) {
        return (NumberValue *)[(id)[self popOperandOffStack] sine];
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
    } else if ([operation equals:@"²"]) {//squared
        return [[self popOperandOffStack] square];
    } else if ([operation equals:@"±"]) {
        return [[self popOperandOffStack] multiplyBy:[NumberValue value:-1]];
    }
    NSLog(@"RPN unrecognized operation:%@", operation);
    abort();
}

- (int)expressionCursorIndex {
    int inStringIndex=0;
    for (int index=0; index<self.indexInOnScreenExpression; index++) {
        id operandOrOperation = [[self onScreenExpression] objectAtIndex:index];
        inStringIndex+=[operandOrOperation length];
    }
    return inStringIndex;
}

- (void)setCursorIndexInArrayOfExpression:(int)cursorIndexInArrayOfExpression {
    if (cursorIndexInArrayOfExpression<=self.enteredOperandsAndOperations.count) {
        _cursorIndexInArrayOfExpression=cursorIndexInArrayOfExpression;
    }
}

- (int)indexInOnScreenExpression {
    int leftOutObjects = 0;
    int indexToLookForOperandOnScreen = 0;
    for (int index=0; index<self.cursorIndexInArrayOfExpression; index++) {
        NSString *operand = [self.enteredOperandsAndOperations objectAtIndex:index];
        BOOL isShownOnScreen = [self onScreenExpression].count>indexToLookForOperandOnScreen;
        if (isShownOnScreen) isShownOnScreen = [[[self onScreenExpression] objectAtIndex:indexToLookForOperandOnScreen] isEqualToString:operand];
        if (!isShownOnScreen) {
            leftOutObjects++;
        } else {
            indexToLookForOperandOnScreen++;
        }
    }
    return self.cursorIndexInArrayOfExpression-leftOutObjects;
}

- (void)operationPressed:(NSString *)operation {
    if (self.rpn) {
        if (self.enteredOperandsAndOperations.count) {
            [self equalsPressed];
        }
        [self pushOperand:[self performOperation:operation]];
    } else {
        [self.enteredOperandsAndOperations insertObject:operation atIndex:self.cursorIndexInArrayOfExpression];
        self.onScreenExpression=nil;
        self.cursorIndexInArrayOfExpression++;
    }
}

- (void)equalsPressed {
    if (self.rpn) {
        NumberValue *inDisplay = [[self fullUnattributedExpression] analyzeExpression];
        [self pushOperand:inDisplay];
    } else {
        [self computeExpression:[self fullUnattributedExpression]];
    }
    self.previousOperandsAndOperations=self.enteredOperandsAndOperations;
    self.enteredOperandsAndOperations=nil;
    self.onScreenExpression=nil;
    self.cursorIndexInArrayOfExpression=0;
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

- (void)storeAnswerInX:(int)index {
    if (!self.rpn) {
        [Variables setVariable:@"X" toValue:[[self.expressions objectAtIndex:index] objectForKey:ANALYZEANSWER]];
    } else {
        [Variables setVariable:@"X" toValue:[[self.operandStack objectAtIndex:index] numberValue]];
    }
}

- (NSString *)simplifiedAtIndex:(int)index {
    return [(id <MathExpressionProtocol>)[[self.expressions objectAtIndex:index] objectForKey:ANALYZESIMPLIFIED] display];
}

- (NSString *)derivativeAtIndex:(int)index {
    return [(id <MathExpressionProtocol>)[[self.expressions objectAtIndex:index] objectForKey:ANALYZEDERIVATIVE] display];
}

- (void)unSimplifyAtIndex:(NSNumber *)indexNumber {
    int index = [indexNumber intValue];
    id <MathExpressionProtocol> simplified = [[self.expressions objectAtIndex:index] objectForKey:ANALYZESIMPLIFIED];
    NSMutableDictionary *mutableExpression = [[NSMutableDictionary alloc] initWithDictionary:[self.expressions objectAtIndex:index]];
    [mutableExpression setObject:[[self.expressions objectAtIndex:index] objectForKey:ANALYZEEXPRESSION] forKey:ANALYZESIMPLIFIED];
    [mutableExpression setObject:simplified forKey:ANALYZEEXPRESSION];
    [self.expressions replaceObjectAtIndex:index withObject:[mutableExpression copy]];
}

- (void)simplifyExpressionAtIndex:(int)index {
    if (BETA_TESTING) {
        [TestFlight passCheckpoint:@"Simplified Expression"];
    }
    id <MathExpressionProtocol> simplified = [[self.expressions objectAtIndex:index] objectForKey:ANALYZESIMPLIFIED];
    NSMutableDictionary *mutableExpression = [[NSMutableDictionary alloc] initWithDictionary:[self.expressions objectAtIndex:index]];
    [mutableExpression setObject:[[self.expressions objectAtIndex:index] objectForKey:ANALYZEEXPRESSION] forKey:ANALYZESIMPLIFIED];
    [mutableExpression setObject:simplified forKey:ANALYZEEXPRESSION];
    [self.expressions replaceObjectAtIndex:index withObject:[mutableExpression copy]];
    if ([[self answerAtIndex:index] equals:[simplified display]]) {//go back
        [self performSelector:@selector(unSimplifyAtIndex:) withObject:[NSNumber numberWithInt:index] afterDelay:1];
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
        return (int)self.operandStack.count;
    } else {
        return (int)[self.expressions count];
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
    Equation *ellipse = [[Equation alloc] initWithFunction:@"(x-5)^2/4+(y-4)^2/9=1" variable:@"y"];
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
    if (oldEquation.functionString.length||oldEquation.type!=EquationTypeFunction) {//not new equation
        NSMutableArray *currentEquations = [NSMutableArray arrayWithArray:[self allEquations]];
        NSDictionary *hashableOldEquation = [oldEquation archiveCopy];
        NSDictionary *hashableNewEquation = [newEquation archiveCopy];
        int indexOfOld = (int)[currentEquations indexOfObject:hashableOldEquation];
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
        return @[[self functionForEquation:equation]];
    }
}

- (NSArray *)tableEquations {
    return [[self.equations filter:^BOOL(Equation *equation) {
        return equation.table;
    }] reverseArray];
}

#define PROCESS_SPEED 15

- (void)deleteCharacter
{
    if (self.cursorIndexInArrayOfExpression) {
        [self.enteredOperandsAndOperations removeObjectAtIndex:self.cursorIndexInArrayOfExpression-1];
        self.onScreenExpression=nil;
        self.cursorIndexInArrayOfExpression--;
    }
}

- (NSString *)fullUnattributedExpression {
    NSMutableString *expression = [NSMutableString string];
    for (NSString *operandOrOperation in self.enteredOperandsAndOperations) {
        [expression appendString:operandOrOperation];
    }
    return [expression copy];
}

- (void)computeExpression:(NSString *)expression
{
    NSDictionary *expressionInfo = [expression analyze];
    NumberValue *value = [expressionInfo objectForKey:ANALYZEANSWER];
    [Variables setVariable:@"Ans" toValue:value];
    [self.expressions addObject:expressionInfo];
}
#define SHOULD_NOT_CHANGE_EQUATION_DICTIONARY @"Shouldn't change equations"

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

#pragma mark - Matrices

#define MATRICES_KEY @"Matrices!"

- (NSArray *)matrices {
    if (!_matrices) {
        //NSString *path = [[NSBundle mainBundle] pathForResource:@"Matrices" ofType:@"plist"];
        NSArray *matrices;
        //matrices = [NSKeyedUnarchiver unarchiveObjectWithFile:path];
        NSData *data = [[NSUserDefaults standardUserDefaults] dataForKey:MATRICES_KEY];
        if (data) {
            matrices = [NSKeyedUnarchiver unarchiveObjectWithData:data];
            if (!matrices) {
                matrices = [NSArray array];
            }
        } else {
            matrices = [NSArray array];
        }
        
        _matrices=matrices;
    }
    
    return _matrices;
}

- (void)removeMatrixAtIndex:(unsigned int)matrixIndex {
    NSMutableArray *mutableMatrices = [self.matrices mutableCopy];
    [mutableMatrices removeObjectAtIndex:matrixIndex];
    self.matrices=[mutableMatrices copy];
}

- (void)moveMatrixAtIndex:(unsigned int)fromIndex toIndex:(unsigned int)toIndex {
    NSMutableArray *mutableMatrices = [self.matrices mutableCopy];
    id matrix = [mutableMatrices objectAtIndex:fromIndex];
    [mutableMatrices removeObjectAtIndex:fromIndex];
    [mutableMatrices insertObject:matrix atIndex:toIndex];
    self.matrices=[mutableMatrices copy];
}

@synthesize matrices=_matrices;

- (void)setMatrices:(NSArray *)matrices {
    _matrices=matrices;
    //NSString *path = [[NSBundle mainBundle] pathForResource:@"Matrices" ofType:@"plist"];
    //BOOL worked = [NSKeyedArchiver archiveRootObject:matrices toFile:path];
    NSData *data = [NSKeyedArchiver archivedDataWithRootObject:matrices];
    [[NSUserDefaults standardUserDefaults] setObject:data forKey:MATRICES_KEY];
    BOOL worked = [[NSUserDefaults standardUserDefaults] synchronize];
    assert(worked);
}

- (unsigned int)matrixCount {
    return [self.matrices count];
}

#define DEFAULT_COLUMN_COUNT 1
#define DEFAULT_ROW_COUNT 1

- (void)newMatrix {
    NumberMatrix *matrix = [[NumberMatrix alloc] initWithColumns:DEFAULT_COLUMN_COUNT rows:DEFAULT_ROW_COUNT];
    self.matrices=[self.matrices arrayByAddingObject:matrix];
}

- (NSString *)matrixDimensionDisplayAtIndex:(unsigned int)matrixIndex {
    NumberMatrix *matrix = [self.matrices objectAtIndex:matrixIndex];
    NSString *display = [NSString stringWithFormat:@"%d x %d", matrix.rows, matrix.columns];
    return display;
}

- (unsigned int)rowCountForMatrix:(unsigned int)matrixIndex {
    NumberMatrix *matrix = [self.matrices objectAtIndex:matrixIndex];
    return matrix.rows;
}

- (unsigned int)columnCountForMatrix:(unsigned int)matrixIndex {
    NumberMatrix *matrix = [self.matrices objectAtIndex:matrixIndex];
    return matrix.columns;
}

- (void)setInput:(NSString *)input forRow:(unsigned int)row column:(unsigned int)column inMatrix:(unsigned int)matrixIndex {
    NumberMatrix *matrix = [self.matrices objectAtIndex:matrixIndex];
    if (row>[self rowCountForMatrix:matrixIndex]) {
        [matrix appendRow];
    }
    if (column>[self columnCountForMatrix:matrixIndex]) {
        [matrix appendColumn];
    }
    NumberValue *newValue = [input analyzeExpression];
    [matrix setValue:newValue atColumn:column row:row];
    self.matrices=self.matrices;
}

- (NSString *)outputForRow:(unsigned int)row column:(unsigned int)column inMatrix:(unsigned int)matrixIndex {
    NumberMatrix *matrix = [self.matrices objectAtIndex:matrixIndex];
    if (row>[self rowCountForMatrix:matrixIndex]) {
        return nil;
    }
    if (column>[self columnCountForMatrix:matrixIndex]) {
        return nil;
    }
    NumberValue *value = [matrix valueAtColumn:column row:row];
    NSString *display = [value display];
    return display;
}

- (NSString *)determinantForMatrix:(unsigned int)matrixIndex {
    NumberValue *determinant = [[self.matrices objectAtIndex:matrixIndex] determinant];
    return [determinant display];
}

@end
