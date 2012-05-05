//
//  QuadraticFormulaBrain.m
//  Programs
//
//  Created by Lee Danilek on 8/2/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "QuadraticFormulaBrain.h"
#import "Equation.h"

@implementation QuadraticFormulaBrain

@synthesize formula, name;


- (NSString *)name
{
    if (!name){
        name= @"Quadratic";
    }
    return name;
}

- (NSString *)formula
{
    if (!formula){
        formula= @"<p>ax²+bx+c=y (x,0), Vertex, (x,0)</p><p>D=b²-4ac</p><p>x=(-b±√(D))/(2a)</p>";
    }
    return formula;
}

- (NSArray *)equationsForGraphing {
    Equation *parabola = [[Equation alloc] initWithFunction:[NSString stringWithFormat:@"%gx^2+%gx+%g", self.a.value, self.b.value, self.c.value] variable:@"x"];
    parabola.color=[UIColor colorWithRed:0 green:0 blue:.2 alpha:1];
    return [NSArray arrayWithObject:parabola];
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
