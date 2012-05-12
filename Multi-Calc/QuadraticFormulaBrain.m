//
//  QuadraticFormulaBrain.m
//  Programs
//
//  Created by Lee Danilek on 8/2/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "QuadraticFormulaBrain.h"
#import "Equation.h"
#import "Expression.h"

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
    formula= [NSString stringWithFormat:@"<p>Generic equation:ax²+bx+c=y</p><p>Points passed through:(x,0), Vertex, (x,0)<br />x=%@<br />x=%@</p><p>D=b²-4ac</p><p>x=(-b±√(D))/(2a)</p>", self.expressionX1, self.expressionX2];
    return formula;
}

- (NSArray *)equationsForGraphing {
    Equation *parabola = [[Equation alloc] initWithFunction:[NSString stringWithFormat:@"%gx^2+%gx+%g", self.a.value, self.b.value, self.c.value] variable:@"x"];
    parabola.color=[UIColor colorWithRed:0 green:0 blue:.2 alpha:1];
    return [NSArray arrayWithObject:parabola];
}

- (Expression *)expressionX1 {
    if (!_expressionX1) {
        _expressionX1=(Expression *)@"0 (enter values)";
        _expressionX2=(Expression *)@"0 (enter values)";
    }
    return _expressionX1;
}

@synthesize a, b, c, x1, x2, h, k;

- (void)compute
{
    self.a = [[self.inputs objectAtIndex:0] analyzeExpression];
    self.b = [[self.inputs objectAtIndex:1] analyzeExpression];
    self.c = [[self.inputs objectAtIndex:2] analyzeExpression];
    if ((!GoodValue(a))||(!GoodValue(b))||(!GoodValue(c))) {
        self.outputs=[NSArray arrayWithObjects:@"Invalid", @"Inputs", @"Check", @"Again", @"Retry", nil];
        return;
    }
    NumberValue(^square)(NumberValue) = ^(NumberValue toSquare) {
        return Multiply(toSquare, toSquare);
    };
    NumberValue underSQRT = value(0);
    if (a.value) {
        underSQRT = Subtract(square(b),Multiply(Multiply(value(4),a),c));
        NumberValue discriminant = SquareRoot(underSQRT);
        NumberValue negativeB = Multiply(value(-1),b);
        NumberValue twoA = Multiply(value(2),a);
        self.x1 = Divide(Add(negativeB,discriminant),twoA);
        self.x2 = Divide(Subtract(negativeB,discriminant),twoA);
        self.h = Divide(negativeB,twoA);
        self.k = Add(Add(Multiply(a,square(h)),Multiply(b,h)),c);
    } else {
        //bx+c=0
        self.x1 = Multiply(value(-1),Divide(c,b));
        self.x1 = Multiply(value(-1),Divide(c,b));
        self.k=c;
        self.h=value(0);
    }
    Expression *x1Expression = [[Expression expressionForString:[NSString stringWithFormat:@"(%g+sqrt(%g^2-4*%g*%g))/(2*%g)", -1*self.b.value, self.b.value, self.a.value, self.c.value, self.a.value]] simplified];
    Expression *x2Expression = [[Expression expressionForString:[NSString stringWithFormat:@"(%g-sqrt(%g^2-4*%g*%g))/(2*%g)", -1*self.b.value, self.b.value, self.a.value, self.c.value, self.a.value]] simplified];
    NSLog(@"X1 is %@", x1Expression);
    NSLog(@"X2 is %@", x2Expression);
    self.expressionX1=x1Expression;
    self.expressionX2=x2Expression;
    
    self.outputs=[NSArray arrayWithObjects:[NSString displayOfValue:self.x1], [NSString displayOfValue:self.x2], [NSString stringWithFormat:@"(%@, %@)", [NSString displayOfValue:self.h], [NSString displayOfValue:self.k]], [NSString displayOfValue:underSQRT], nil];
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
        _outputTitles = [NSArray arrayWithObjects:@"x", @"x", @"V", @"D", nil];
    }
    return _outputTitles;
}

@end
