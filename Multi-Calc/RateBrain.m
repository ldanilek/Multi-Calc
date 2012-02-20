//
//  RateBrain.m
//  Calculator
//
//  Created by Lee Danilek on 9/17/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "RateBrain.h"

@implementation RateBrain

- (void)setOutputsToNil
{
    for (int n=0; n<self.outputs.count; n++) {
        [self.outputs replaceObjectAtIndex:n withObject:[NSNumber numberWithDouble:NIL_VALUE]];
    }
}

@synthesize time, distance, rate;

- (void)compute
{
    self.distance = [ProgramBrain analyzeInput:[self.inputs objectAtIndex:0] delegate:self.delegate];
    self.time = [ProgramBrain analyzeInput:[self.inputs objectAtIndex:1] delegate:self.delegate];
    self.rate = [ProgramBrain analyzeInput:[self.inputs objectAtIndex:2] delegate:self.delegate];
    if ((!GoodValue(distance))||(!GoodValue(time))||(!GoodValue(rate))) {
        [self setOutputsToNil];
        return;
    }
    //add programming stuff
    if (!rate.value&&time.value) {
        rate=Divide(distance,time);
    }
    if (!distance.value) {
        distance=Multiply(rate,time);
    }
    if (!time.value&&rate.value) {
        time=Divide(distance,rate);
    }
    
    [self.outputs replaceObjectAtIndex:0 withObject:[self.class displayForValue:self.distance delegate:self.delegate]];
    [self.outputs replaceObjectAtIndex:1 withObject:[self.class displayForValue:self.time delegate:self.delegate]];
    [self.outputs replaceObjectAtIndex:2 withObject:[self.class displayForValue:self.rate delegate:self.delegate]];
}

- (BOOL)onlyOneInput {
    return NO;
}

@synthesize inputs, outputs;

- (NSArray *)inputs
{
    if (!inputs){
        inputs = [[NSMutableArray alloc] initWithObjects:@"w/d", @"t", @"r", nil];
    }
    return inputs;
}

- (NSArray *)outputs
{
    if (!outputs){
        outputs = [[NSMutableArray alloc] initWithObjects:@"w/d", @"t", @"r", nil];
    }
    return outputs;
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

- (id)init
{
    self = [super init];
    if (self) {
        // Initialization code here.
    }
    
    return self;
}

- (void)dealloc
{/*
    [name release];
    [formula release];
    [inputs release];
    [outputs release];
    [super dealloc];*/
}


@end
