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
    
	if ((!GoodValue(poundpersquarefoot))||(!GoodValue(poundpersquareinch))||(!GoodValue(atmosphere))||(!GoodValue(bars))||(!GoodValue(inchesOfMercury))||(!GoodValue(centimetersOfMercury))||(!GoodValue(kilogramspersquaremeter))||(!GoodValue(pascals))) {
        [self setOutputsToNil];
        return;
    }
    //add programming stuff
    
    for (int n=0; n<20; n++) {
        if (atmosphere.value||atmosphere.imaginaryPart) {
            pascals=Multiply(atmosphere,value(101325));
            kilogramspersquaremeter=Multiply(atmosphere,value(10332.274));
            centimetersOfMercury=Multiply(atmosphere,value(76));
            inchesOfMercury=Multiply(atmosphere,value(19.921255));
            bars=Multiply(atmosphere,value(1.01325));
            poundpersquareinch=Multiply(atmosphere,value(14.695949));
            poundpersquarefoot=Multiply(atmosphere,value(2116.2166));
        }
        if (pascals.value||pascals.imaginaryPart) {
            atmosphere=Divide(pascals,value(101325));
        }
        if (kilogramspersquaremeter.value||kilogramspersquaremeter.imaginaryPart) {
            atmosphere=Divide(kilogramspersquaremeter,value(10332.274));
        }
        if (centimetersOfMercury.value||centimetersOfMercury.imaginaryPart) {
            atmosphere=Divide(centimetersOfMercury,value(76));
        }
        if (inchesOfMercury.value||inchesOfMercury.imaginaryPart) {
            atmosphere=Divide(inchesOfMercury,value(19.921255));
        }
        if (bars.value||bars.imaginaryPart) {
            atmosphere=Divide(bars,value(1.01325));
        }
        if (poundpersquareinch.value||poundpersquareinch.imaginaryPart) {
            atmosphere=Divide(poundpersquareinch,value(14.695949));
        }
        if (poundpersquarefoot.value) {
            atmosphere=Divide(poundpersquarefoot,value(2116.2166));
        }
    }
    
    [self.outputs replaceObjectAtIndex:0 withObject:[self.class displayForValue:poundpersquarefoot delegate:self.delegate]];
    [self.outputs replaceObjectAtIndex:1 withObject:[self.class displayForValue:poundpersquareinch delegate:self.delegate]];
    [self.outputs replaceObjectAtIndex:2 withObject:[self.class displayForValue:atmosphere delegate:self.delegate]];
    [self.outputs replaceObjectAtIndex:3 withObject:[self.class displayForValue:bars delegate:self.delegate]];
    [self.outputs replaceObjectAtIndex:4 withObject:[self.class displayForValue:inchesOfMercury delegate:self.delegate]];
    [self.outputs replaceObjectAtIndex:5 withObject:[self.class displayForValue:centimetersOfMercury delegate:self.delegate]];
    [self.outputs replaceObjectAtIndex:6 withObject:[self.class displayForValue:kilogramspersquaremeter delegate:self.delegate]];
    [self.outputs replaceObjectAtIndex:7 withObject:[self.class displayForValue:pascals delegate:self.delegate]];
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
