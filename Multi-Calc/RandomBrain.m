//
//  RandomBrain.m
//  Calculator
//
//  Created by Lee Danilek on 8/25/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "RandomBrain.h"

@implementation RandomBrain

- (void)setOutputsToNil
{
    for (int n=0; n<self.outputs.count; n++) {
        [self.outputs replaceObjectAtIndex:n withObject:[NSNumber numberWithDouble:NIL_VALUE]];
    }
}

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
        formula = @"min<x<max. For best results, keep maximum less than or equal to 1 billion and minimum greater than or equal to negative 1 billion.";
    }
    return formula;
}

@synthesize max, min, x;

- (void)compute
{
    self.min = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:0] delegate:self.delegate];
    self.max = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:1] delegate:self.delegate];
    if ((!GoodValue(min))||(!GoodValue(max))) {
        [self setOutputsToNil];
        return;
    }
    self.x = value([ProgramBrain randomBetweenMin:self.min.value andMax:self.max.value]);
    
    [self.outputs replaceObjectAtIndex:0 withObject:[self.class displayForValue:self.x delegate:self.delegate]];
}

@synthesize inputs, outputs;

- (NSArray *)inputs
{
    if (!inputs){
        inputs = [[NSMutableArray alloc] initWithObjects:@"min", @"max", nil];
    }
    return inputs;
}

- (NSArray *)outputs
{
    if (!outputs){
        outputs = [[NSMutableArray alloc] initWithObjects:@"x", nil];
    }
    return outputs;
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
