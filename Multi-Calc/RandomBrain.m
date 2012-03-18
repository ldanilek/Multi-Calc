//
//  RandomBrain.m
//  Calculator
//
//  Created by Lee Danilek on 8/25/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "RandomBrain.h"

@implementation RandomBrain

@synthesize formula, name;

- (NSString *)name
{
    if (!name){
        name = @"Random";
    }
    return name;
}

- (NSString *)formula
{
    if (!formula){
        formula = @"<p>min&ltx&ltmax.</p><p>For best results, keep maximum less than or equal to 1 billion and minimum greater than or equal to negative 1 billion.</p>";
    }
    return formula;
}

@synthesize max, min, x;

- (void)compute
{
    self.min = [[self.inputs objectAtIndex:0] analyzeExpressionDelegate:self.delegate];
    self.max = [[self.inputs objectAtIndex:1] analyzeExpressionDelegate:self.delegate];
    if ((!GoodValue(min))||(!GoodValue(max))) {
        self.outputs=[NSArray arrayWithObject:@"Invalid"];
        return;
    }
    self.x = value([ProgramBrain randomBetweenMin:self.min.value andMax:self.max.value]);
    
    self.outputs=[NSArray arrayWithObject:[NSString displayOfValue:self.x delegate:self.delegate]];
}

@synthesize inputTitles=_inputTitles, outputTitles=_outputTitles;

- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [[NSMutableArray alloc] initWithObjects:@"min", @"max", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = [[NSMutableArray alloc] initWithObjects:@"x", nil];
    }
    return _outputTitles;
}

@end
