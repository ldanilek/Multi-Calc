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

@synthesize multiple, other;

- (void)setOutputsToNil
{
    for (int n=0; n<self.outputs.count; n++) {
        [self.outputs replaceObjectAtIndex:n withObject:[NSNumber numberWithDouble:NIL_VALUE]];
    }
}

- (void)compute
{
    self.multiple = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:0] delegate:self.delegate].value;
    self.other = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:1] delegate:self.delegate].value;
    if ((multiple==NIL_VALUE)||(other==NIL_VALUE)) {
        [self setOutputsToNil];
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
    while (factors.count<20) {
        [factors addObject:string1];
    }
    self.outputs = factors;
}

@synthesize inputs, outputs;

- (NSArray *)inputs
{
    if (!inputs){
        inputs = [[NSMutableArray alloc] initWithObjects:@"M", @"M", nil];
    }
    return inputs;
}

- (NSArray *)outputs
{
    if (!outputs){
        outputs = [[NSMutableArray alloc] initWithObjects:@"factor", @"factor", @"factor", @"factor", @"factor", @"factor", @"factor", @"factor", @"factor", @"factor", @"factor", @"factor", @"factor", @"factor", @"factor", @"factor", @"factor", @"factor", @"factor", @"factor", nil];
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
