//
//  System2EquationsBrain.m
//  Calculator
//
//  Created by Lee Danilek on 8/25/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "System2EquationsBrain.h"

@implementation System2EquationsBrain

@synthesize formula, name;

- (NSString *)name
{
    if (!name){
        name = @"2 Equations";
    }
    return name;
}

- (NSString *)formula
{
    if (!formula){
        formula = @"ax+by=c, dx+ey=f";
    }
    return formula;
}

@synthesize a, b, c, d, e, f, x, y;

- (void)setOutputsToNil
{
    for (int n=0; n<self.outputs.count; n++) {
        [self.outputs replaceObjectAtIndex:n withObject:[NSNumber numberWithDouble:NIL_VALUE]];
    }
}

- (void)compute
{
    self.a = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:0] delegate:self.delegate].value;
    self.b = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:1] delegate:self.delegate].value;
    self.c = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:2] delegate:self.delegate].value;
    self.d = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:3] delegate:self.delegate].value;
    self.e = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:4] delegate:self.delegate].value;
    self.f = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:5] delegate:self.delegate].value;
    if ((a==NIL_VALUE)||(b==NIL_VALUE)||(c==NIL_VALUE)||(d==NIL_VALUE)||(e==NIL_VALUE)||(f==NIL_VALUE)) {
        [self setOutputsToNil];
        return;
    }
    //uses augmented matrix method
    b=b/a;
    c=c/a;
    e=e-d*b;
    f=f-d*c;
    f=f/e;
    c=c-b*f;
    
    x=c;
    y=f;
    
    [self.outputs replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%g", self.x]];
    [self.outputs replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%g", self.y]];
}

@synthesize inputs, outputs;

- (NSArray *)inputs
{
    if (!inputs){
        inputs = [[NSMutableArray alloc] initWithObjects:@"a", @"b", @"c", @"d", @"e", @"f", nil];
    }
    return inputs;
}

- (NSArray *)outputs
{
    if (!outputs){
        outputs = [[NSMutableArray alloc] initWithObjects:@"x", @"y", nil];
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

