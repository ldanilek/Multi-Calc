//
//  FactorBrain.m
//  Calculator
//
//  Created by Lee Danilek on 8/24/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "FactorBrain.h"

@implementation FactorBrain

@synthesize formula, name;

- (NSString *)name
{
    if (!name){
        name = @"Factor";
    }
    return name;
}

- (NSString *)formula
{
    if (!formula){
        formula = @"Multiple = Factor*Factor. Can only factor integers (for now).";
    }
    return formula;
}

@synthesize outputTitles=_outputTitles;
@synthesize inputTitles=_inputTitles;

@synthesize multiple, other;

- (void)updateOutputTitles {
    NSMutableArray *mutableOutputTitles=[[NSMutableArray alloc] init];
    for (NSString *output in self.outputs) {
        NSLog(@"%@", output);
        [mutableOutputTitles addObject:@"factor"];
    }
    _outputTitles=[mutableOutputTitles copy];
}

- (BOOL)autoCalculate {
    return YES;
}

- (void)compute
{
    self.multiple = (int)[self analyzeExpressionInput:0].value;
    self.other = (int)[self analyzeExpressionInput:1].value;
    if (isnan(multiple)||isnan(other)) {
        self.outputs=[NSArray arrayWithObjects:@"Invalid", nil];
        [self updateOutputTitles];
        return;
    }
    NSMutableArray *factors = [self.class factor:other];
    if (multiple&&other) {
        factors = [self.class commonFactorsOf:multiple andOf:other];
    } else if (multiple) {
        factors = [self.class factor:multiple];
    }
    NSMutableArray *factorStrings=[[NSMutableArray alloc] initWithCapacity:factors.count];
    for (NSNumber *factor in factors) {
        NSString *replacement = [NSString displayOfDouble:[factor doubleValue]];
        [factorStrings addObject:replacement];
    }
    self.outputs = factorStrings;
    [self updateOutputTitles];
}

- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [NSArray arrayWithObjects:@"M", @"M", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = [NSArray arrayWithObjects:@"factor", nil];
    }
    return _outputTitles;
}

+ (NSMutableArray *)commonFactorsOf:(int)one andOf:(int)two
{
    NSMutableArray *factorsOf1 = [self factor:one];
    NSMutableArray *factorsOf2 = [self factor:two];
    NSMutableArray *factorsOfBoth = [[NSMutableArray alloc] init];
    for (NSNumber *factorOf1 in factorsOf1) {
        if ([factorsOf2 containsObject:factorOf1]) {
            [factorsOfBoth addObject:factorOf1];
        }
    }
    return factorsOfBoth;
}

+ (NSMutableArray *)factor:(int)multiple//NSMutableArray of NSNumbers
{
    multiple=abs(multiple);
    NSMutableArray *factors = [[NSMutableArray alloc] init];
    for (int possibleFactor = multiple; possibleFactor>=1; possibleFactor--) {
        if (!(multiple%possibleFactor)) {//doesn't have remainder, therefore factor
            [factors addObject:[NSNumber numberWithInt:possibleFactor]];
        }
    }
    return factors;
}

@end
