//
//  SequencesBrain.m
//  Multi-Calc
//
//  Created by Lee Danilek on 7/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "SequencesBrain.h"

@implementation SequencesBrain

@synthesize inputTitles=_inputTitles;
@synthesize outputTitles=_outputTitles;

- (void)loadInputs {
    self.explicitFormula=[Expression expressionForString:[[self.inputs objectAtIndex:0] pad]];
    if (![[self.inputs objectAtIndex:0] length]) {
        self.explicitFormula=nil;
    }
    NumberValue *n = [self analyzeExpressionInput:1];
    self.n = [n.real intValue];
    if (n.error) {
        self.n=0;
    }
}

- (BOOL)inputsGood {
	return YES;
}

- (void)compute
{
	[self loadInputs];
    
	if (![self inputsGood]) return;
    //add programming stuff
    NSString *variable;
    if ([self.explicitFormula respondsToSelector:@selector(independentVariable)]) {
        variable=self.explicitFormula.independentVariable;
    }
    Function sequenceFunction = [self.explicitFormula functionWithVariable:variable];
    self.tn = sequenceFunction(self.n);
    
    self.outputs=[NSArray arrayWithObjects:[self.explicitFormula description], [NSString displayOfDouble:self.tn], nil];
}


- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [NSArray arrayWithObjects:@"Explicit", @"n", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = [NSArray arrayWithObjects:@"Explicit", @"tn", nil];
    }
    return _outputTitles;
}
/*//uncomment to be like a conversion
 - (BOOL)onlyOneInput {
 return YES;
 }*/

@synthesize formula=_formula;
@synthesize name=_name;

- (NSString *)name
{
    if (!_name){
        _name = @"Sequences";
    }
    return _name;
}

- (NSString *)formula
{
    if (!_formula){
        _formula = @"Sequences and series are very important. They can be defined explicitly or recursively.";
    }
    return _formula;
}

- (BOOL)autoCalculate {
    return YES;
}


@end
