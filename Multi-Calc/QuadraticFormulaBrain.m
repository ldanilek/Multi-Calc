//
//  QuadraticFormulaBrain.m
//  Programs
//
//  Created by Lee Danilek on 8/2/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "QuadraticFormulaBrain.h"
#import "Expression.h"
#import "MathExpressionProtocol.h"
#import "Equation.h"

@implementation QuadraticFormulaBrain

@synthesize formula, name;

@synthesize expressionX1=_expressionX1, expressionX2=_expressionX2;

- (NSString *)name
{
    if (!name){
        name= @"Quadratic";
    }
    return name;
}

- (NSString *)formula
{
    return [NSString stringWithFormat:@"<p>Generic equation:ax²+bx+c=0</p><p> Y=ax²+bx+c passes through the points: (x,0), Vertex, (x,0)</p><p>x=%@</p><p>x=%@</p><p>D=b²-4ac</p><p>x=(-b±√D)/(2a)</p>", self.expressionX1, self.expressionX2];
}

- (BOOL)graph {
    return YES;
}

- (NSArray *)equationsForGraphing {
    Equation *parabola = [[FunctionEquation alloc] initWithFunction:[NSString stringWithFormat:@"%gx^2+%gx+%g", self.a.value, self.b.value, self.c.value]];
    parabola.color=[UIColor colorWithRed:0 green:0 blue:.2 alpha:1];
    return @[parabola];
}

- (id)expressionX1 {
    if (!_expressionX1) {
        _expressionX1=@"0 (enter values)";
        
    }
    return _expressionX1;
}

- (id)expressionX2 {
    if (!_expressionX2) {
        _expressionX2=@"0 (enter values)";
    }
    return _expressionX2;
}

@synthesize a, b, c, x1, x2, h, k;

- (void)compute
{
    self.a = [[self.inputs objectAtIndex:0] analyzeExpression];
    self.b = [[self.inputs objectAtIndex:1] analyzeExpression];
    self.c = [[self.inputs objectAtIndex:2] analyzeExpression];
    if ((![a goodNumber])||(![b goodNumber])||(![c goodNumber])) {
        self.outputs=[NSArray arrayWithObjects:@"Invalid", @"Inputs", @"Check", @"Again", @"Retry", nil];
        return;
    }
    if (self.a.error) {
        self.a=[NumberValue value:0];
    }
    if (self.b.error) {
        self.b=[NumberValue value:0];
    }
    if (self.c.error) {
        self.c=[NumberValue value:0];
    }
    NumberValue *(^square)(NumberValue *) = ^(NumberValue *toSquare) {
        return [toSquare multiplyBy:toSquare];
    };
    NumberValue *underSQRT = [NumberValue zero];
    if (a.value) {
        underSQRT = [square(b) subtract:[[[NumberValue value:4] multiplyBy:a] multiplyBy:c]];
        NumberValue *discriminant = [underSQRT squareRoot];
        NumberValue *negativeB = [[NumberValue value:-1] multiplyBy:b];
        NumberValue *twoA = [[NumberValue value:2] multiplyBy:a];
        self.x1 = [[negativeB add:discriminant] divideBy:twoA];
        self.x2 = [[negativeB subtract:discriminant] divideBy:twoA];
        self.h = [negativeB divideBy:twoA];
        self.k = [[[a multiplyBy:square(h)] add:[b multiplyBy:h]] add:c];
    } else {
        //bx+c=0
        self.x1 = [[NumberValue value:-1] multiplyBy:[c divideBy:b]];
        self.x2 = [[NumberValue value:-1] multiplyBy:[c divideBy:b]];
        self.k=c;
        self.h=[NumberValue value:0];
    }
    id x1Expression = [Expression expressionForString:[NSString stringWithFormat:@"(%g+sqrt(%@^2-4*%@*%@))/(2*%@)", -1*self.b.value, self.b, self.a, self.c, self.a]];
    id x2Expression = [Expression expressionForString:[NSString stringWithFormat:@"(%g-sqrt(%@^2-4*%@*%@))/(2*%@)", -1*self.b.value, self.b, self.a, self.c, self.a]];
    NSLog(@"X1 is %@", x1Expression);
    NSLog(@"X2 is %@", x2Expression);
    self.expressionX1=x1Expression;
    self.expressionX2=x2Expression;
    
    self.outputs=[NSArray arrayWithObjects:[self.x1 display], [self.x2 display], [NSString stringWithFormat:@"(%@, %@)", [self.h display], [self.k display]], [underSQRT display], nil];
}

- (void)slowCompute:(MCCancel *)cancel {
    self.expressionX1 = [self.expressionX1 simplified:cancel];
    self.expressionX2 = [self.expressionX2 simplified:cancel];
}

@synthesize inputTitles=_inputTitles, outputTitles=_outputTitles;

- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [NSArray arrayWithObjects:@"a", @"b", @"c", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = [NSArray arrayWithObjects:@"x", @"x", @"Vertex", @"Determinant", nil];
    }
    return _outputTitles;
}

@end
