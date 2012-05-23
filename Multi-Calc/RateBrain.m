//
//  RateBrain.m
//  Calculator
//
//  Created by Lee Danilek on 9/17/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "RateBrain.h"

@implementation RateBrain

@synthesize time, distance, rate;

- (void)compute
{
    self.distance = [[self.inputs objectAtIndex:0] analyzeExpression];
    self.time = [[self.inputs objectAtIndex:1] analyzeExpression];
    self.rate = [[self.inputs objectAtIndex:2] analyzeExpression];
    if ((![distance goodNumber])||(![time goodNumber])||(![rate goodNumber])) {
        self.outputs=[NSArray arrayWithObjects:@"Bad", @"Input", @"Retry", nil];
        return;
    }
    //add programming stuff
    if (!rate.value&&time.value) {
        rate=[distance divideBy:time];
    }
    if (!distance.value) {
        distance=[rate multiplyBy:time];
    }
    if (!time.value&&rate.value) {
        time=[distance divideBy:rate];
    }
    
    self.outputs=[NSArray arrayWithObjects:[self.distance display], [self.time display], [self.rate display], nil];
}

- (BOOL)onlyOneInput {
    return NO;
}

@synthesize inputTitles=_inputTitles, outputTitles=_outputTitles;

- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [NSArray arrayWithObjects:@"w/d", @"t", @"r", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = [NSArray arrayWithObjects:@"w/d", @"t", @"r", nil];
    }
    return _outputTitles;
}

@synthesize formula, name;

- (NSString *)name
{
    if (!name){
        name = @"Rate";
    }
    return name;
}

- (NSString *)formula
{
    if (!formula){
        formula = @"Work = Rate * Time; Rate = Distance/Time; Time = Distance/Rate. Work can be distance or another action. Units for inputs are not necessary. Outputs will be in the same units";
    }
    return formula;
}

@end
