//
//  PythagoreanBrain.m
//  Programs
//
//  Created by Lee Danilek on 8/2/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "PythagoreanBrain.h"

@implementation PythagoreanBrain

- (BOOL)onlyOneInput {
    return NO;
}

@synthesize formula, name;

- (NSString *)name
{
    if (!name){
        name = @"Right Triangle";
    }
    return name;
}

- (NSString *)formula
{
    if (!formula){
        formula = @"a²+b²=c². Input 2 of three values";
    }
    return formula;
}

@synthesize a, b, c;

- (void)compute
{
    self.a = [[self.inputs objectAtIndex:0] analyzeExpression];
    self.b = [[self.inputs objectAtIndex:1] analyzeExpression];
    self.c = [[self.inputs objectAtIndex:2] analyzeExpression];
    if ((!GoodValue(a))||(!GoodValue(b))||(!GoodValue(c))) {
        self.outputs=[NSArray arrayWithObjects:@"Bad", @"Input", @"Retry", nil];
        return;
    }
    if (!self.c.value){
        self.c = value(sqrt(Add(Multiply(a, a), Multiply(b, b)).value));
    }
    if (!self.b.value){
        self.b = value(sqrt(Subtract(Multiply(c,c),Multiply(a,a)).value));
    }
    if (!self.a.value){
        self.a = value(sqrt(Subtract(Multiply(c,c),Multiply(b,b)).value));
    }
    self.outputs=[NSArray arrayWithObjects:[NSString displayOfValue:self.a], [NSString displayOfValue:self.b], [NSString displayOfValue:self.c], nil];
}

@synthesize inputTitles=_inputTitles;
@synthesize outputTitles=_outputTitles;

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
        _outputTitles = [NSArray arrayWithObjects:@"a", @"b", @"c", nil];
    }
    return _outputTitles;
}

@end
