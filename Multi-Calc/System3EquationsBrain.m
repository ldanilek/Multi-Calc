//
//  System3EquationsBrain.m
//  Calculator
//
//  Created by Lee Danilek on 8/25/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//


#import "System3EquationsBrain.h"

@implementation System3EquationsBrain

@synthesize formula, name;

- (NSString *)name
{
    if (!name){
        name = @"3 Equations";
    }
    return name;
}

- (NSString *)formula
{
    if (!formula){
        formula = @"ax+by+cz=d, ex+fy+gz=h, ix+jy+kz=l. A NaN means all solutions. -inf answer means no solution.";
    }
    return formula;
}

@synthesize a, b, c, d, e, f, g, h, i, j, k, l;
@synthesize x, y, z;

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
    self.g = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:6] delegate:self.delegate].value;
    self.h = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:7] delegate:self.delegate].value;
    self.i = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:8] delegate:self.delegate].value;
    self.j = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:9] delegate:self.delegate].value;
    self.k = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:10] delegate:self.delegate].value;
    self.l = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:11] delegate:self.delegate].value;
    if ((a==NIL_VALUE)||(b==NIL_VALUE)||(c==NIL_VALUE)||(d==NIL_VALUE)||(e==NIL_VALUE)||(f==NIL_VALUE)||(g==NIL_VALUE)||(h==NIL_VALUE)||(i==NIL_VALUE)||(j==NIL_VALUE)||(k==NIL_VALUE)||(l==NIL_VALUE)) {
        [self setOutputsToNil];
        return;
    }
    
    //taken from calculator (uses augmented matrix)
    b=b/a;
    c=c/a;
    d=d/a;
    f=f-e*b;
    g=g-e*c;
    h=h-e*d;
    j=j-i*b;
    k=k-i*c;
    l=l-i*d;
    if (j) {
        double m=f/j;
        k=m*k-g;
        l=m*l-h;
    }
    l=l/k;
    h=h-g*l;
    h=h/f;
    d=d-b*h;
    d=d-c*l;
    
    x=d;
    y=h;
    z=l;
    
    [self.outputs replaceObjectAtIndex:0 withObject:[ProgramBrain analyzeOutput:self.x]];
    [self.outputs replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%g", self.y]];
    [self.outputs replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%g", self.z]];
}

@synthesize inputs, outputs;

- (NSArray *)inputs
{
    if (!inputs){
        inputs = [[NSMutableArray alloc] initWithObjects:@"a", @"b", @"c", @"d", @"e", @"f", @"g", @"h", @"i", @"j", @"k", @"l", nil];
    }
    return inputs;
}

- (NSArray *)outputs
{
    if (!outputs){
        outputs = [[NSMutableArray alloc] initWithObjects:@"X", @"Y", @"Z", nil];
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

