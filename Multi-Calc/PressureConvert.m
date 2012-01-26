//
//  PressureConvert.m
//  Calculator
//
//  Created by Lee Danilek on 8/29/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "PressureConvert.h"

@implementation PressureConvert

- (void)compute
{
    poundpersquarefoot = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:0] delegate:self.delegate];
    poundpersquareinch = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:1] delegate:self.delegate];
    atmosphere = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:2] delegate:self.delegate];
    bars = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:3] delegate:self.delegate];
    inchesOfMercury = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:4] delegate:self.delegate];
    centimetersOfMercury = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:5] delegate:self.delegate];
    kilogramspersquaremeter = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:6] delegate:self.delegate];
    pascals = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:7] delegate:self.delegate];
    
	if ((poundpersquarefoot==NIL_VALUE)||(poundpersquareinch==NIL_VALUE)||(atmosphere==NIL_VALUE)||(bars==NIL_VALUE)||(inchesOfMercury==NIL_VALUE)||(centimetersOfMercury==NIL_VALUE)||(kilogramspersquaremeter==NIL_VALUE)||(pascals==NIL_VALUE)) {
        [self setOutputsToNil];
        return;
    }
    //add programming stuff
    
    for (int n=0; n<20; n++) {
        if (atmosphere) {
            pascals=atmosphere*101325;
            kilogramspersquaremeter=atmosphere*10332.274;
            centimetersOfMercury=atmosphere*76;
            inchesOfMercury=atmosphere*19.921255;
            bars=atmosphere*1.01325;
            poundpersquareinch=atmosphere*14.695949;
            poundpersquarefoot=atmosphere*2116.2166;
        }
        if (pascals) {
            atmosphere=pascals/101325;
        }
        if (kilogramspersquaremeter) {
            atmosphere=kilogramspersquaremeter/10332.274;
        }
        if (centimetersOfMercury) {
            atmosphere=centimetersOfMercury/76;
        }
        if (inchesOfMercury) {
            atmosphere=inchesOfMercury/19.921255;
        }
        if (bars) {
            atmosphere=bars/1.01325;
        }
        if (poundpersquareinch) {
            atmosphere=poundpersquareinch/14.695949;
        }
        if (poundpersquarefoot) {
            atmosphere=poundpersquarefoot/2116.2166;
        }
    }
    
    
    [self.outputs replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%g", poundpersquarefoot]];
    [self.outputs replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%g", poundpersquareinch]];
    [self.outputs replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%g", atmosphere]];
    [self.outputs replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"%g", bars]];
    [self.outputs replaceObjectAtIndex:4 withObject:[NSString stringWithFormat:@"%g", inchesOfMercury]];
    [self.outputs replaceObjectAtIndex:5 withObject:[NSString stringWithFormat:@"%g", centimetersOfMercury]];
    [self.outputs replaceObjectAtIndex:6 withObject:[NSString stringWithFormat:@"%g", kilogramspersquaremeter]];
    [self.outputs replaceObjectAtIndex:7 withObject:[NSString stringWithFormat:@"%g", pascals]];
}

@synthesize inputs, outputs;

//²
- (NSArray *)inputs
{
    if (!inputs){
        inputs = [[NSMutableArray alloc] initWithObjects:@"lb/ft²", @"lb/in²", @"atmospheres", @"bar", @"inches of Hg", @"centimeters of Hg", @"kg/m²", @"pascals", nil];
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

@synthesize onlyOneInput;

- (BOOL)onlyOneInput {
    return YES;
}

@synthesize formula, name;

- (void)setOutputsToNil
{
    for (int n=0; n<self.outputs.count; n++) {
        [self.outputs replaceObjectAtIndex:n withObject:[NSNumber numberWithDouble:NIL_VALUE]];
    }
}

- (NSString *)name
{
    if (!name){
        name = @"Pressure";
    }
    return name;
}

- (NSString *)formula
{
    if (!formula){
        formula = @"Convert between pounds per square foot, pounds per square inch, atmospheres, bars, inches of mercury, centimeters of mercury, kilograms per square meter, and pascals.";
    }
    return formula;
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
