//
//  LogBaseChangeBrain.m
//  Programs
//
//  Created by Lee Danilek on 8/5/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "LogBaseChangeBrain.h"

@implementation LogBaseChangeBrain

@synthesize formula, name;

- (NSString *)name
{
    if (!name){
        name = @"Change Base";
    }
    return name;
}

- (NSString *)formula
{
    if (!formula){
        formula = @"logb Y= X. b^X=Y.";
    }
    return formula;
}

@synthesize b, y, x;

- (void)compute
{
    self.b = [[self.inputs objectAtIndex:0] analyzeExpressionDelegate:self.delegate];
    self.y = [[self.inputs objectAtIndex:1] analyzeExpressionDelegate:self.delegate];
    if ((!GoodValue(b))||(!GoodValue(y))) {
        self.outputs=[NSArray arrayWithObjects:@"Bad Input", nil];
        return;
    }
    
    self.x = value(log(y.value)/log(b.value));
    
    self.outputs=[NSArray arrayWithObjects:[NSString displayOfValue:self.x delegate:self.delegate], nil];
}
@synthesize inputTitles=_inputTitles;
@synthesize outputTitles=_outputTitles;

- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [NSArray arrayWithObjects:@"b", @"y", nil];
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
