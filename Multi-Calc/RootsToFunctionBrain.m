//
//  RootsToFunctionBrain.m
//  Calculator
//
//  Created by Lee Danilek on 8/26/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//


#import "Equation.h"
#import "RootsToFunctionBrain.h"

@implementation RootsToFunctionBrain

@synthesize formula, name;

- (NSString *)name
{
    if (!name){
        name = @"Function";
    }
    return name;
}

- (NSString *)formula
{
    if (!formula){
        formula = @"0=ax⁴+bx³+cx²+dx+e, (h,k)";
    }
    return formula;
}

- (BOOL)autoCalculate {
    return YES;
}

@synthesize x1, x2, x3, x4, h, k, a, b, c, d, e;

- (NSArray *)equationsForGraphing {
    NSString *string = [NSString stringWithFormat:@"%gx^4+%gx^3+%gx^2+%gx+%g", self.a, self.b, self.c, self.d, self.e];
    Equation *equation = [[Equation alloc] initWithFunction:string variable:@"x"];
    equation.color.uiColor=[UIColor redColor];
    return [NSArray arrayWithObject:equation];
}

- (void)compute
{
    self.x1 = [[self.inputs objectAtIndex:0] analyzeExpression].value;
    self.x2 = [[self.inputs objectAtIndex:1] analyzeExpression].value;
    self.x3 = [[self.inputs objectAtIndex:2] analyzeExpression].value;
    self.x4 = [[self.inputs objectAtIndex:3] analyzeExpression].value;
    NumberCoordinate * point = [[self.inputs objectAtIndex:4] analyzePoint];
    self.h = point.x.value;
    self.k = point.y.value;
    if ((x1==NIL_VALUE)||(x2==NIL_VALUE)||(x3==NIL_VALUE)||(x4==NIL_VALUE)||(h==NIL_VALUE)||(k==NIL_VALUE)) {
        self.outputs = [NSArray arrayWithObjects:@"Invalid", @"", @"", @"", @"", nil];
        return;
    }
    //add programming stuff
    self.a=0;
    self.b=0;
    self.c=0;
    self.d=0;
    self.e=0;
    if (x1&&x2&&x3&&x4) {
        //(x-x1)(x-x2)(x-x3)(x-x4)
        x1*=-1;
        x2*=-1;
        x3*=-1;
        x4*=-1;
        //(x+x1)(x+x2)(x+x3)(x+x4)
        //(x²+fx+g)(x+x3)(x+x4)
        //(x³+ix²+jx+l)(x+x4)
        b=x1+x2+x4+x3;
        c=(x3+x1+x2)*x4+(x1+x2)*x3+x1*x2;
        d=((x1+x2)*x3+x1*x2)*x4+x1*x2*x3;
        e=x1*x2*x3*x4;
        //(x⁴+mx³+nx²+ox+p)
        //k=a(h⁴+mh³+nh²+oh+p)
        if (k) {
            a=(pow(h,4) + b*pow(h,3) + c*pow(h,2) + d*pow(h,1) + e)/k;
        } else {
            a=1;
        }
        b*=a;
        c*=a;
        d*=a;
        e*=a;
    } else if (x1&&x2&&x3) {
        //(x-x1)(x-x2)(x-x3)
        x1*=-1;
        x2*=-1;
        x3*=-1;
        //(x+x1)(x+x2)(x+x3)
        double f=x1+x2;
        double g=x1*x2;
        //(x²+fx+g)(x+x3)
        //(x³+cx²+dx+e)
        c=x1+x2+x3;
        d=x3*f+g;
        e=x1*x2*x3;
        //k=b(h³+ch²+dh+e)
        if (k) {
            b=(pow(h,3) + c*pow(h,2) + d*pow(h,1) + e)/k;
        } else {
            b=1;
        }
        c*=b;
        d*=b;
        e*=b;
    } else if (x1&&x3&&x4) {
        //(x-x1)(x-x2)(x-x3)
        x1*=-1;
        x4*=-1;
        x3*=-1;
        //(x+x1)(x+x2)(x+x3)
        double f=x1+x4;
        double g=x1*x4;
        //(x²+fx+g)(x+x3)
        //(x³+cx²+dx+e)
        c=x1+x4+x3;
        d=x3*f+g;
        e=x1*x4*x3;
        //k=b(h³+ch²+dh+e)
        if (k) {
            b=(pow(h,3) + c*pow(h,2) + d*pow(h,1) + e)/k;
        } else {
            b=1;
        }
        c*=b;
        d*=b;
        e*=b;
    } else if (x1&&x2&&x4) {
        //(x-x1)(x-x2)(x-x3)
        x1*=-1;
        x2*=-1;
        x4*=-1;
        //(x+x1)(x+x2)(x+x3)
        double f=x1+x2;
        double g=x1*x2;
        //(x²+fx+g)(x+x3)
        //(x³+cx²+dx+e)
        c=x1+x2+x4;
        d=x4*f+g;
        e=x1*x2*x4;
        //k=b(h³+ch²+dh+e)
        if (k) {
            b=(pow(h,3) + c*pow(h,2) + d*pow(h,1) + e)/k;
        } else {
            b=1;
        }
        c*=b;
        d*=b;
        e*=b;
    } else if (x2&&x3&&x4) {
        //(x-x1)(x-x2)(x-x3)
        x4*=-1;
        x2*=-1;
        x3*=-1;
        //(x+x1)(x+x2)(x+x3)
        double f=x4+x2;
        double g=x4*x2;
        //(x²+fx+g)(x+x3)
        //(x³+cx²+dx+e)
        c=x4+x2+x3;
        d=x3*f+g;
        e=x4*x2*x3;
        //k=b(h³+ch²+dh+e)
        if (k) {
            b=(pow(h,3) + c*pow(h,2) + d*pow(h,1) + e)/k;
        } else {
            b=1;
        }
        c*=b;
        d*=b;
        e*=b;
    } else if (x1&&x2) {
        //(x-x1)(x-x2)
        x1*=-1;
        x2*=-1;
        //(x+x1)(x+x2)
        d=x1+x2;
        e=x1*x2;
        //(x²+dx+e)
        //k=b(h³+ch²+dh+e)
        if (k) {
            c=(pow(h,2) + d*pow(h,1) + e)/k;
        } else {
            c=1;
        }
        d*=c;
        e*=c;
    } else if (x3&&x2) {
        //(x-x1)(x-x2)
        x3*=-1;
        x2*=-1;
        //(x+x1)(x+x2)
        d=x3+x2;
        e=x3*x2;
        //(x²+dx+e)
        //k=b(h³+ch²+dh+e)
        if (k) {
            c=(pow(h,2) + d*pow(h,1) + e)/k;
        } else {
            c=1;
        }
        d*=c;
        e*=c;
    } else if (x4&&x2) {
        //(x-x1)(x-x2)
        x4*=-1;
        x2*=-1;
        //(x+x1)(x+x2)
        d=x4+x2;
        e=x4*x2;
        //(x²+dx+e)
        //k=b(h³+ch²+dh+e)
        if (k) {
            c=(pow(h,2) + d*pow(h,1) + e)/k;
        } else {
            c=1;
        }
        d*=c;
        e*=c;
    } else if (x1&&x3) {
        //(x-x1)(x-x2)
        x1*=-1;
        x3*=-1;
        //(x+x1)(x+x2)
        d=x1+x3;
        e=x1*x3;
        //(x²+dx+e)
        //k=b(h³+ch²+dh+e)
        if (k) {
            c=(pow(h,2) + d*pow(h,1) + e)/k;
        } else {
            c=1;
        }
        d*=c;
        e*=c;
    } else if (x1&&x4) {
        //(x-x1)(x-x2)
        x1*=-1;
        x4*=-1;
        //(x+x1)(x+x2)
        d=x1+x4;
        e=x1*x4;
        //(x²+dx+e)
        //k=b(h³+ch²+dh+e)
        if (k) {
            c=(pow(h,2) + d*pow(h,1) + e)/k;
        } else {
            c=1;
        }
        d*=c;
        e*=c;
    } else if (x3&&x4) {
        //(x-x1)(x-x2)
        x3*=-1;
        x4*=-1;
        //(x+x1)(x+x2)
        d=x3+x4;
        e=x3*x4;
        //(x²+dx+e)
        //k=b(h³+ch²+dh+e)
        if (k) {
            c=(pow(h,2) + d*pow(h,1) + e)/k;
        } else {
            c=1;
        }
        d*=c;
        e*=c;
    } else {//only one
        e=-(x1+x2+x3+x4);
        if (k) {
            d=(pow(h,1) + e)/k;
        } else {
            d=1;
        }
    }
    
    self.outputs=[NSArray arrayWithObjects:[NSString displayOfDouble:self.a], [NSString displayOfDouble:self.b], [NSString displayOfDouble:self.c], [NSString displayOfDouble:self.d], [NSString displayOfDouble:self.e], nil];
}

@synthesize inputTitles=_inputTitles, outputTitles=_outputTitles;

- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [[NSMutableArray alloc] initWithObjects:@"x", @"x", @"x", @"x", @"(h,k)", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = [[NSMutableArray alloc] initWithObjects:@"a", @"b", @"c", @"d", @"e", nil];
    }
    return _outputTitles;
}

@end
