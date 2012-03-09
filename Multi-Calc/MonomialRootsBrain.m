//
//  MonomialRootsBrain.m
//  Multi-Calc
//
//  Created by Lee Danilek on 3/8/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "MonomialRootsBrain.h"

@implementation MonomialRootsBrain

@synthesize roots=_roots;

@synthesize constant=_constant;
@synthesize exponent=_exponent;

@synthesize inputTitles=_inputTitles;
@synthesize outputTitles=_outputTitles;

- (void)loadInputs {
    self.constant = [[self.inputs objectAtIndex:0] analyzeExpressionDelegate:self.delegate];
    self.exponent = [[self.inputs objectAtIndex:1] analyzeExpressionDelegate:self.delegate];
}

- (void)compute
{
	[self loadInputs];
    
	if (!GoodValue(self.exponent)||!GoodValue(self.constant)) {
        self.outputs=[NSArray arrayWithObjects:@"Bad Input", nil];
        return;
    }
    //add programming stuff
    //double angleToProgress=(2*M_PI)/self.exponent.value;
    //double rootAngle=[ProgramBrain directionOfVector:VectorWithComponents(value(self.constant.value), value(self.constant.imaginaryPart), value(0))].value;
    
    self.outputs=[self.roots copy];
}


- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [NSArray arrayWithObjects:@"C", @"N", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles
{
    NSMutableArray *arrayOfRoot=[NSMutableArray arrayWithCapacity:self.outputs.count];
    for (int n=0; n<self.outputs.count; n++) {
        [arrayOfRoot addObject:@"x ="];
    }
    _outputTitles=[arrayOfRoot copy];
    return _outputTitles;
}

- (BOOL)onlyOneInput {
    return NO;
}

@synthesize formula=_formula;
@synthesize name=_name;

- (NSString *)name
{
    if (!_name){
        _name = @"Roots";
    }
    return _name;
}

- (NSString *)formula
{
    if (!_formula){
        _formula = @"x^N=C, solve for x. Constant can be any real, imaginary, or complex number.";
    }
    return _formula;
}

@end
