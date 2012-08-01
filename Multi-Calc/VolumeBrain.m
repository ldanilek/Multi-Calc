//
//  VolumeBrain.m
//  Multi-Calc
//
//  Created by Lee Danilek on 8/1/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "VolumeBrain.h"

@implementation VolumeBrain

@synthesize inputTitles=_inputTitles;
@synthesize outputTitles=_outputTitles;

- (void)loadInputs {
    self.liter = [self analyzeExpressionInput:0].value;
    self.gallon = [self analyzeExpressionInput:1].value;
    self.cubicCentimeter=[self analyzeExpressionInput:2].value;
}

- (BOOL)inputsGood {
	return YES;
}

- (void)compute
{
	[self loadInputs];
    
	if (![self inputsGood]) return;
    //add programming stuff
    
    self.outputs=[NSArray arrayWithObjects:[NSString displayOfDouble:self.liter], [NSString displayOfDouble:self.gallon], [NSString displayOfDouble:self.cubicCentimeter], nil];
}


- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [NSArray arrayWithObjects:@"liter", @"gallon", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = self.inputTitles;
    }
    return _outputTitles;
}
//uncomment to be like a conversion
- (BOOL)onlyOneInput {
    return YES;
}

@synthesize formula=_formula;
@synthesize name=_name;

- (NSString *)name
{
    if (!_name){
        _name = @"Volume";
    }
    return _name;
}

- (NSString *)formula
{
    if (!_formula){
        _formula = @"Not done yet";
    }
    return _formula;
}

- (BOOL)autoCalculate {
    return YES;
}

- (NSArray *)equationsForGraphing {
    return nil;
}

@end
