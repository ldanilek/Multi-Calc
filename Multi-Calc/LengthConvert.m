//
//  LengthConvert.m
//  Calculator
//
//  Created by Lee Danilek on 8/27/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "LengthConvert.h"

@implementation LengthConvert

@synthesize formula, name;

@synthesize onlyOneInput;

- (BOOL)onlyOneInput {
    return YES;
}

- (NSString *)name
{
    if (!name){
        name = @"Length";
    }
    return name;
}

- (NSString *)formula
{
    if (!formula){
        formula = @"";
    }
    return formula;
}

@synthesize mile, foot, inch, centimeter, meter, nauticalMile, yard, kilometer;

- (void)compute
{
    self.centimeter = [[self.inputs objectAtIndex:0] analyzeExpressionDelegate:self.delegate].value;
    self.inch = [[self.inputs objectAtIndex:1] analyzeExpressionDelegate:self.delegate].value;
    self.foot = [[self.inputs objectAtIndex:2] analyzeExpressionDelegate:self.delegate].value;
    self.yard = [[self.inputs objectAtIndex:3] analyzeExpressionDelegate:self.delegate].value;
    self.meter =[[self.inputs objectAtIndex:4] analyzeExpressionDelegate:self.delegate].value;
    self.kilometer = [[self.inputs objectAtIndex:5] analyzeExpressionDelegate:self.delegate].value;
    self.nauticalMile = [[self.inputs objectAtIndex:6] analyzeExpressionDelegate:self.delegate].value;
    self.mile = [[self.inputs objectAtIndex:7] analyzeExpressionDelegate:self.delegate].value;
    
    if ((centimeter==NIL_VALUE)||(inch==NIL_VALUE)||(foot==NIL_VALUE)||(yard==NIL_VALUE)||(meter==NIL_VALUE)||(kilometer==NIL_VALUE)||(nauticalMile==NIL_VALUE)||(mile==NIL_VALUE)) {
        self.outputs=[NSArray arrayWithObject:@"Invalid"];
        return;
    }
    //add programming stuff
    for (int n=0; n<=10; n++) {
        if (mile) {
            foot=mile*5280;
            kilometer=mile*1.609344;
            nauticalMile=mile/0.86897624;
        }
        if (kilometer) {
            mile=kilometer*0.62137119;
            meter=kilometer*1000;
        }
        if (foot) {
            mile=foot/5280;
            inch=foot*12;
            yard=foot/3;
        }
        if (meter) {
            kilometer=meter/1000;
            yard=meter*1.0936133;
            centimeter=meter*100;
        }
        if (yard) {
            foot=yard*3;
            meter=yard*0.9144;
        }
        if (inch) {
            foot=inch/12;
            centimeter=inch*2.54;
        }
        if (centimeter) {
            inch=centimeter*0.39370079;
            meter=centimeter/100;
        }
        if (nauticalMile) {
            mile=nauticalMile*0.86897624;
        }
    }
    
    self.outputs=[NSArray arrayWithObjects:[NSString stringWithFormat:@"%g", self.centimeter], [NSString stringWithFormat:@"%g", self.inch], [NSString stringWithFormat:@"%g", self.foot], [NSString stringWithFormat:@"%g", self.yard], [NSString stringWithFormat:@"%g", self.meter], [NSString stringWithFormat:@"%g", self.kilometer], [NSString stringWithFormat:@"%g", self.nauticalMile], [NSString stringWithFormat:@"%g", self.mile], nil];
}

@synthesize inputs, outputs;

- (NSArray *)inputs
{
    if (!inputs){
        inputs = [[NSMutableArray alloc] initWithObjects:@"centimeter", @"inch", @"foot", @"yard", @"meter", @"kilometer", @"nautical mile", @"mile", nil];
    }
    return inputs;
}

- (NSArray *)outputs
{
    if (!outputs){
        outputs = self.inputs;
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
    name;
    formula;
    inputs;
    outputs;*/
    //[super dealloc];
}

@end
