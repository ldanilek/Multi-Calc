//
//  PythagoreanBrain.m
//  Programs
//
//  Created by Lee Danilek on 8/2/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "PythagoreanBrain.h"

@implementation PythagoreanBrain

- (void)setOutputsToNil
{
    for (int n=0; n<self.outputs.count; n++) {
        [self.outputs replaceObjectAtIndex:n withObject:[NSNumber numberWithDouble:NIL_VALUE]];
    }
}

- (BOOL)onlyOneInput {
    return NO;
}

@synthesize formula, name;

- (NSString *)name
{
    if (!name){
        name = @"Right Triangle";
    }
    return name;
}

- (NSString *)formula
{
    if (!formula){
        formula = @"a²+b²=c². Input 2 of three values";
    }
    return formula;
}

@synthesize a, b, c;

- (void)compute
{
    self.a = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:0] delegate:self.delegate];
    self.b = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:1] delegate:self.delegate];
    self.c = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:2] delegate:self.delegate];
    if ((a==NIL_VALUE)||(b==NIL_VALUE)||(c==NIL_VALUE)) {
        [self setOutputsToNil];
        return;
    }
    if (!self.c){
        self.c = sqrt((a*a)+(b*b));
    }
    if (!self.b){
        self.b = sqrt((c*c)-(a*a));
    }
    if (!self.a){
        self.a = sqrt((c*c)-(b*b));
    }
    [self.outputs replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%g", self.a]];
    [self.outputs replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%g", self.b]];
    [self.outputs replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%g", self.c]];
}

@synthesize inputs, outputs;

- (NSArray *)inputs
{
    if (!inputs){
        inputs = [[NSMutableArray alloc] initWithObjects:@"a", @"b", @"c", nil];
    }
    return inputs;
}

- (NSArray *)outputs
{
    if (!outputs){
        outputs = [[NSMutableArray alloc] initWithObjects:@"a", @"b", @"c", nil];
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
