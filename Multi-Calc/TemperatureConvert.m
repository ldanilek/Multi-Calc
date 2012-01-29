//
//  TemperatureConvert.m
//  Calculator
//
//  Created by Lee Danilek on 8/26/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "TemperatureConvert.h"

@implementation TemperatureConvert

- (void)setOutputsToNil
{
    for (int n=0; n<self.outputs.count; n++) {
        [self.outputs replaceObjectAtIndex:n withObject:[NSString stringWithFormat:@"%g",0]];
    }
}

@synthesize formula, name;

- (NSString *)name
{
    if (!name){
        name = @"Temperature";
    }
    return name;
}

- (NSString *)formula
{
    if (!formula){
        formula = @"C=(F-32)/1.8=273+K";
    }
    return formula;
}

@synthesize fahrenheit=_fahrenheit, celsius=_celsius, kelvin=_kelvin;

#define ABSOLUTE_ZERO_CELSUIS 273.15

- (void)compute
{
    self.fahrenheit = [ProgramBrain analyzeConvert:[self.inputs objectAtIndex:0] delegate:self.delegate];
    self.celsius = [ProgramBrain analyzeConvert:[self.inputs objectAtIndex:1] delegate:self.delegate];
    self.kelvin = [ProgramBrain analyzeConvert:[self.inputs objectAtIndex:2] delegate:self.delegate];
    rankine = [ProgramBrain analyzeConvert:[self.inputs objectAtIndex:3] delegate:self.delegate];
    
    if (_kelvin<0) {
        [self.outputs replaceObjectAtIndex:0 withObject:@"Negative"];
        [self.outputs replaceObjectAtIndex:1 withObject:@"Density"];
        [self.outputs replaceObjectAtIndex:2 withObject:@"Retry"];
    }
    //add programming stuff
    if (_fahrenheit!=NIL_VALUE) {//if not blank
        _celsius=((_fahrenheit-32)/(1.8));
        _kelvin=_celsius+ABSOLUTE_ZERO_CELSUIS;
        rankine=_kelvin*1.8;
    } else if (_celsius!=NIL_VALUE) {
        _fahrenheit=((_celsius*1.8)+32);
        _kelvin=_celsius+ABSOLUTE_ZERO_CELSUIS;
        rankine=_kelvin*1.8;
    } else if (_kelvin!=NIL_VALUE) {
        _celsius=_kelvin-ABSOLUTE_ZERO_CELSUIS;
        _fahrenheit=((_celsius*1.8)+32);
        rankine=_kelvin*1.8;
    } else if (rankine!=NIL_VALUE) {
        _kelvin=rankine/1.8;
        _celsius=_kelvin-ABSOLUTE_ZERO_CELSUIS;
        _fahrenheit=((_celsius*1.8)+32);
    } else {
        _kelvin=0;
        _celsius=_kelvin-ABSOLUTE_ZERO_CELSUIS;
        _fahrenheit=((_celsius*1.8)+32);
        rankine=0;
    }
    [self.outputs replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%g", self.fahrenheit]];
    [self.outputs replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%g", self.celsius]];
    [self.outputs replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%g", self.kelvin]];
    [self.outputs replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"%g", rankine]];
}

@synthesize onlyOneInput;

- (BOOL)onlyOneInput {
    return YES;
}

@synthesize inputs, outputs;

- (NSArray *)inputs
{
    if (!inputs){
        inputs = [[NSMutableArray alloc] initWithObjects:@"Fahrenheit", @"Celsius", @"Kelvin", @"Rankine", nil];
    }
    return inputs;
}

- (NSArray *)outputs
{
    if (!outputs){
        outputs = inputs;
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
