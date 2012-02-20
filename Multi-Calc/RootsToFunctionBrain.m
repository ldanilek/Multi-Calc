//
//  RootsToFunctionBrain.m
//  Calculator
//
//  Created by Lee Danilek on 8/26/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//



#import "RootsToFunctionBrain.h"

@implementation RootsToFunctionBrain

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
        name = @"Function";
    }
    return name;
}

- (NSString *)formula
{
    if (!formula){
        formula = @"0=ax⁵+bx⁴+cx³+dx²+ex+f, (h,k)";
    }
    return formula;
}

@synthesize x1, x2, x3, x4, h, k, a, b, c, d, e;

- (void)compute
{
    self.x1 = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:0] delegate:self.delegate].value;
    self.x2 = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:1] delegate:self.delegate].value;
    self.x3 = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:2] delegate:self.delegate].value;
    self.x4 = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:3] delegate:self.delegate].value;
    self.h = [ProgramBrain analyzeCoordinateX:[self.inputs objectAtIndex:4] delegate:self.delegate].value;
    self.k = [ProgramBrain analyzeCoordinateY:[self.inputs objectAtIndex:4] delegate:self.delegate].value;
    if ((x1==NIL_VALUE)||(x2==NIL_VALUE)||(x3==NIL_VALUE)||(x4==NIL_VALUE)||(h==NIL_VALUE)||(k==NIL_VALUE)) {
        [self setOutputsToNil];
        return;
    }
    //add programming stuff
    self.a=0;
    self.b=0;
    self.c=0;
    self.d=0;
    self.e=0;
    if (x1&&x2&&x3&&x4) {
        //(x-x1)(x-x2)(x-x3)(x-x4)
        x1*=-1;
        x2*=-1;
        x3*=-1;
        x4*=-1;
        //(x+x1)(x+x2)(x+x3)(x+x4)
        //(x²+fx+g)(x+x3)(x+x4)
        //(x³+ix²+jx+l)(x+x4)
        b=x1+x2+x4+x3;
        c=(x3+x1+x2)*x4+(x1+x2)*x3+x1*x2;
        d=((x1+x2)*x3+x1*x2)*x4+x1*x2*x3;
        e=x1*x2*x3*x4;
        //(x⁴+mx³+nx²+ox+p)
        //k=a(h⁴+mh³+nh²+oh+p)
        if (k) {
            a=(pow(h,4) + b*pow(h,3) + c*pow(h,2) + d*pow(h,1) + e)/k;
        } else {
            a=1;
        }
        b*=a;
        c*=a;
        d*=a;
        e*=a;
    } else if (x1&&x2&&x3) {
        //(x-x1)(x-x2)(x-x3)
        x1*=-1;
        x2*=-1;
        x3*=-1;
        //(x+x1)(x+x2)(x+x3)
        double f=x1+x2;
        double g=x1*x2;
        //(x²+fx+g)(x+x3)
        //(x³+cx²+dx+e)
        c=x1+x2+x3;
        d=x3*f+g;
        e=x1*x2*x3;
        //k=b(h³+ch²+dh+e)
        if (k) {
            b=(pow(h,3) + c*pow(h,2) + d*pow(h,1) + e)/k;
        } else {
            b=1;
        }
        c*=b;
        d*=b;
        e*=b;
    } else if (x1&&x3&&x4) {
        //(x-x1)(x-x2)(x-x3)
        x1*=-1;
        x4*=-1;
        x3*=-1;
        //(x+x1)(x+x2)(x+x3)
        double f=x1+x4;
        double g=x1*x4;
        //(x²+fx+g)(x+x3)
        //(x³+cx²+dx+e)
        c=x1+x4+x3;
        d=x3*f+g;
        e=x1*x4*x3;
        //k=b(h³+ch²+dh+e)
        if (k) {
            b=(pow(h,3) + c*pow(h,2) + d*pow(h,1) + e)/k;
        } else {
            b=1;
        }
        c*=b;
        d*=b;
        e*=b;
    } else if (x1&&x2&&x4) {
        //(x-x1)(x-x2)(x-x3)
        x1*=-1;
        x2*=-1;
        x4*=-1;
        //(x+x1)(x+x2)(x+x3)
        double f=x1+x2;
        double g=x1*x2;
        //(x²+fx+g)(x+x3)
        //(x³+cx²+dx+e)
        c=x1+x2+x4;
        d=x4*f+g;
        e=x1*x2*x4;
        //k=b(h³+ch²+dh+e)
        if (k) {
            b=(pow(h,3) + c*pow(h,2) + d*pow(h,1) + e)/k;
        } else {
            b=1;
        }
        c*=b;
        d*=b;
        e*=b;
    } else if (x2&&x3&&x4) {
        //(x-x1)(x-x2)(x-x3)
        x4*=-1;
        x2*=-1;
        x3*=-1;
        //(x+x1)(x+x2)(x+x3)
        double f=x4+x2;
        double g=x4*x2;
        //(x²+fx+g)(x+x3)
        //(x³+cx²+dx+e)
        c=x4+x2+x3;
        d=x3*f+g;
        e=x4*x2*x3;
        //k=b(h³+ch²+dh+e)
        if (k) {
            b=(pow(h,3) + c*pow(h,2) + d*pow(h,1) + e)/k;
        } else {
            b=1;
        }
        c*=b;
        d*=b;
        e*=b;
    } else if (x1&&x2) {
        //(x-x1)(x-x2)
        x1*=-1;
        x2*=-1;
        //(x+x1)(x+x2)
        d=x1+x2;
        e=x1*x2;
        //(x²+dx+e)
        //k=b(h³+ch²+dh+e)
        if (k) {
            c=(pow(h,2) + d*pow(h,1) + e)/k;
        } else {
            c=1;
        }
        d*=c;
        e*=c;
    } else if (x3&&x2) {
        //(x-x1)(x-x2)
        x3*=-1;
        x2*=-1;
        //(x+x1)(x+x2)
        d=x3+x2;
        e=x3*x2;
        //(x²+dx+e)
        //k=b(h³+ch²+dh+e)
        if (k) {
            c=(pow(h,2) + d*pow(h,1) + e)/k;
        } else {
            c=1;
        }
        d*=c;
        e*=c;
    } else if (x4&&x2) {
        //(x-x1)(x-x2)
        x4*=-1;
        x2*=-1;
        //(x+x1)(x+x2)
        d=x4+x2;
        e=x4*x2;
        //(x²+dx+e)
        //k=b(h³+ch²+dh+e)
        if (k) {
            c=(pow(h,2) + d*pow(h,1) + e)/k;
        } else {
            c=1;
        }
        d*=c;
        e*=c;
    } else if (x1&&x3) {
        //(x-x1)(x-x2)
        x1*=-1;
        x3*=-1;
        //(x+x1)(x+x2)
        d=x1+x3;
        e=x1*x3;
        //(x²+dx+e)
        //k=b(h³+ch²+dh+e)
        if (k) {
            c=(pow(h,2) + d*pow(h,1) + e)/k;
        } else {
            c=1;
        }
        d*=c;
        e*=c;
    } else if (x1&&x4) {
        //(x-x1)(x-x2)
        x1*=-1;
        x4*=-1;
        //(x+x1)(x+x2)
        d=x1+x4;
        e=x1*x4;
        //(x²+dx+e)
        //k=b(h³+ch²+dh+e)
        if (k) {
            c=(pow(h,2) + d*pow(h,1) + e)/k;
        } else {
            c=1;
        }
        d*=c;
        e*=c;
    } else if (x3&&x4) {
        //(x-x1)(x-x2)
        x3*=-1;
        x4*=-1;
        //(x+x1)(x+x2)
        d=x3+x4;
        e=x3*x4;
        //(x²+dx+e)
        //k=b(h³+ch²+dh+e)
        if (k) {
            c=(pow(h,2) + d*pow(h,1) + e)/k;
        } else {
            c=1;
        }
        d*=c;
        e*=c;
    } else {//only one
        e=-(x1+x2+x3+x4);
        if (k) {
            d=(pow(h,1) + e)/k;
        } else {
            d=1;
        }
    }
    
    
    
    
    [self.outputs replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%g", self.a]];
    [self.outputs replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%g", self.b]];
    [self.outputs replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%g", self.c]];
    [self.outputs replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"%g", self.d]];
    [self.outputs replaceObjectAtIndex:4 withObject:[NSString stringWithFormat:@"%g", self.e]];
}

@synthesize inputs, outputs;

- (NSArray *)inputs
{
    if (!inputs){
        inputs = [[NSMutableArray alloc] initWithObjects:@"x", @"x", @"x", @"x", @"(h,k)", nil];
    }
    return inputs;
}

- (NSArray *)outputs
{
    if (!outputs){
        outputs = [[NSMutableArray alloc] initWithObjects:@"a", @"b", @"c", @"d", @"e", nil];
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
