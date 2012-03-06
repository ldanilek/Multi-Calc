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
        formula = @"Multiple = Factor*Factor";
    }
    return formula;
}

@synthesize outputTitles=_outputTitles;
@synthesize inputTitles=_inputTitles;

@synthesize multiple, other;

- (void)updateOutputTitles {
    NSMutableArray *mutableOutputTitles=[[NSMutableArray alloc] init];
    for (NSString *output in self.outputs) {
        [mutableOutputTitles addObject:@"factor"];
    }
    _outputTitles=[mutableOutputTitles copy];
}

- (void)compute
{
    self.multiple = [[self.inputs objectAtIndex:0] analyzeExpressionDelegate:self.delegate].value;
    self.other = [[self.inputs objectAtIndex:1] analyzeExpressionDelegate:self.delegate].value;
    if ((multiple==NIL_VALUE)||(other==NIL_VALUE)) {
        self.outputs=[NSArray arrayWithObjects:@"0", nil];
        [self updateOutputTitles];
        return;
    }
    NSMutableArray *factors = nil;
    if (multiple&&other) {
        factors = [ProgramBrain commonFactorsOf:multiple andOf:other];
    } else {
        factors = [ProgramBrain factor:multiple];
        [factors addObjectsFromArray:[ProgramBrain factor:other]];
    }
        
    for (int n=0; n<factors.count; n++) {
        NSString *replacement = [NSString stringWithFormat:@"%g", [[factors objectAtIndex:n] doubleValue]];
        [factors replaceObjectAtIndex:n withObject:replacement];
    }
    NSString *string1 = @"1";
    [factors removeObject:string1];
    [factors addObject:string1];
    self.outputs = factors;
    [self updateOutputTitles];
}

@synthesize inputs, outputs;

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
        outputs = [[NSMutableArray alloc] initWithObjects:@"factor", nil];
    }
    return _outputTitles;
}

@end
