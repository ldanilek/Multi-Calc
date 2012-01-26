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

- (void)setOutputsToNil
{
    for (int n=0; n<self.outputs.count; n++) {
        [self.outputs replaceObjectAtIndex:n withObject:[NSNumber numberWithDouble:NIL_VALUE]];
    }
}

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
    self.centimeter = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:0] delegate:self.delegate];
    self.inch = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:1] delegate:self.delegate];
    self.foot = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:2] delegate:self.delegate];
    self.yard = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:3] delegate:self.delegate];
    self.meter = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:4] delegate:self.delegate];
    self.kilometer = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:5] delegate:self.delegate];
    self.nauticalMile = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:6] delegate:self.delegate];
    self.mile = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:7] delegate:self.delegate];
    
    if ((centimeter==NIL_VALUE)||(inch==NIL_VALUE)||(foot==NIL_VALUE)||(yard==NIL_VALUE)||(meter==NIL_VALUE)||(kilometer==NIL_VALUE)||(nauticalMile==NIL_VALUE)||(mile==NIL_VALUE)) {
        [self setOutputsToNil];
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
    
    [self.outputs replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%g", self.centimeter]];
    [self.outputs replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%g", self.inch]];
    [self.outputs replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%g", self.foot]];
    [self.outputs replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"%g", self.yard]];
    [self.outputs replaceObjectAtIndex:4 withObject:[NSString stringWithFormat:@"%g", self.meter]];
    [self.outputs replaceObjectAtIndex:5 withObject:[NSString stringWithFormat:@"%g", self.kilometer]];
    [self.outputs replaceObjectAtIndex:6 withObject:[NSString stringWithFormat:@"%g", self.nauticalMile]];
    [self.outputs replaceObjectAtIndex:7 withObject:[NSString stringWithFormat:@"%g", self.mile]];
}

@synthesize inputs, outputs;

- (NSArray *)inputs
{
    if (!inputs){
        inputs = [[NSMutableArray alloc] initWithObjects:@"cm", @"in", @"ft", @"yd", @"m", @"km", @"nm", @"mi", nil];
    }
    return inputs;
}

- (NSArray *)outputs
{
    if (!outputs){
        outputs = [[NSMutableArray alloc] initWithObjects:@"cm", @"in", @"ft", @"yd", @"m", @"km", @"nm", @"mi", nil];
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
