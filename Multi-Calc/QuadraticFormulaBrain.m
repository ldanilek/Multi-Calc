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
        formula= @"ax²+bx+c=y (x,0) (h,k) (x,0)\nD=b²-4ac\nx=(-b±√(D))/(2a)";
    }
    return formula;
}

@synthesize a, b, c, x1, x2, h, k;

- (void)compute
{
    self.a = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:0] delegate:self.delegate];
    self.b = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:1] delegate:self.delegate];
    self.c = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:2] delegate:self.delegate];
    if ((!GoodValue(a))||(!GoodValue(b))||(!GoodValue(c))) {
        [self setOutputsToNil];
        return;
    }
    NumberValue(^square)(NumberValue) = ^(NumberValue toSquare) {
        return Multiply(toSquare, toSquare);
    };
    NumberValue discriminant=value(0);
    NumberValue underSQRT=value(0);
    if (a.value) {
        underSQRT = Subtract(square(b),Multiply(Multiply(value(4),a),c));
        discriminant = SquareRoot(underSQRT);
        NumberValue negativeB = Multiply(value(-1),b);
        NumberValue twoA = Multiply(value(2),a);
        self.x1 = Divide(Add(negativeB,discriminant),twoA);
        self.x2 = Divide(Subtract(negativeB,discriminant),twoA);
        self.h = Divide(negativeB,twoA);
        self.k = Add(Add(Multiply(a,square(h)),Multiply(b,h)),c);
    } else {
        //bx+c=0
        self.x1 = Multiply(value(-1),Divide(c,b));
        self.x1 = Multiply(value(-1),Divide(c,b));
        self.k=c;
        self.h=value(0);
    }
    
    
    [self.outputs replaceObjectAtIndex:0 withObject:[self.class displayForValue:self.x1 delegate:self.delegate]];
    [self.outputs replaceObjectAtIndex:1 withObject:[self.class displayForValue:self.x2 delegate:self.delegate]];
    [self.outputs replaceObjectAtIndex:2 withObject:[self.class displayForValue:self.h delegate:self.delegate]];
    [self.outputs replaceObjectAtIndex:3 withObject:[self.class displayForValue:self.k delegate:self.delegate]];
    [self.outputs replaceObjectAtIndex:4 withObject:[self.class displayForValue:underSQRT delegate:self.delegate]];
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
