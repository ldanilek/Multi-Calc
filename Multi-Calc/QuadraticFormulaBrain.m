//
//  QuadraticFormulaBrain.m
//  Programs
//
//  Created by Lee Danilek on 8/2/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "QuadraticFormulaBrain.h"

@implementation QuadraticFormulaBrain

@synthesize formula, name;


- (NSString *)name
{
    if (!name){
        name= @"Quadratic";
    }
    return name;
}

- (void)setOutputsToNil
{
    for (int n=0; n<self.outputs.count; n++) {
        [self.outputs replaceObjectAtIndex:n withObject:[NSNumber numberWithDouble:NIL_VALUE]];
    }
}

- (NSString *)formula
{
    if (!formula){
        formula= @"ax²+bx+c=y (x,0) (h,k) (x,0) D=b²-4ac x=(-b±√(D))/(2a)";
    }
    return formula;
}

@synthesize a, b, c, x1, x2, h, k;

- (void)compute
{
    self.a = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:0] delegate:self.delegate];
    self.b = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:1] delegate:self.delegate];
    self.c = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:2] delegate:self.delegate];
    if ((a==NIL_VALUE)||(b==NIL_VALUE)||(c==NIL_VALUE)) {
        [self setOutputsToNil];
        return;
    }
    double discriminant=0;
    if (a) {
        discriminant = sqrt((b*b)-4*a*c);
        double negativeB = (-1*b);
        double twoA = (2*a);
        self.x1 = ((negativeB+discriminant)/twoA);
        self.x2 = ((negativeB-discriminant)/twoA);
        self.h = (negativeB/twoA);
        self.k = a*(h*h)+b*h+c;
    } else {
        //bx+c=0
        self.x1 = -c/b;
        self.x1 = -c/b;
        self.k=c;
        self.h=0;
    }
    
    
    [self.outputs replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%g", self.x1]];
    [self.outputs replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%g", self.x2]];
    [self.outputs replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%g", self.h]];
    [self.outputs replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"%g", self.k]];
    [self.outputs replaceObjectAtIndex:4 withObject:[NSString stringWithFormat:@"%g", discriminant]];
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
        outputs = [[NSMutableArray alloc] initWithObjects:@"x", @"x", @"h", @"k", @"D", nil];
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
