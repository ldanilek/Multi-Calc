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
        formula = @"C=(F-32)/1.8=273.15+K\nK=R/1.8";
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
    //add programming stuff
    if (_fahrenheit.error!=BlankInput) {//if not blank
        _celsius.value=((_fahrenheit.value-32)/(1.8));
        _kelvin=Add(_celsius,value(ABSOLUTE_ZERO_CELSUIS));
        rankine=Multiply(_kelvin,value(1.8));
    } else if (_celsius.error!=BlankInput) {
        _fahrenheit.error=NoError;
        _fahrenheit.value=((_celsius.value*1.8)+32);
        _kelvin=Add(_celsius,value(ABSOLUTE_ZERO_CELSUIS));
        rankine=Multiply(_kelvin,value(1.8));
    } else if (_kelvin.error!=BlankInput) {
        _celsius=Subtract(_kelvin,value(ABSOLUTE_ZERO_CELSUIS));
        _fahrenheit.error=NoError;
        _fahrenheit.value=((_celsius.value*1.8)+32);
        rankine=Multiply(_kelvin,value(1.8));
    } else if (rankine.error!=BlankInput) {
        _kelvin=Divide(rankine,value(1.8));
        _celsius=Subtract(_kelvin,value(ABSOLUTE_ZERO_CELSUIS));
        _fahrenheit.error=NoError;
        _fahrenheit.value=((_celsius.value*1.8)+32);
    } else {
        _kelvin=value(0);
        _celsius=Subtract(_kelvin,value(ABSOLUTE_ZERO_CELSUIS));
        _fahrenheit.error=NoError;
        _fahrenheit.value=((_celsius.value*1.8)+32);
        rankine=value(0);
    }
    _celsius.error=NoError;
    if (_kelvin.value<0) {
        [self.outputs replaceObjectAtIndex:0 withObject:@"Negative"];
        [self.outputs replaceObjectAtIndex:1 withObject:@"Density"];
        [self.outputs replaceObjectAtIndex:2 withObject:@"Retry"];
        [self.outputs replaceObjectAtIndex:3 withObject:@"Please"];
    }
    [self.outputs replaceObjectAtIndex:0 withObject:[self.class displayForValue:self.fahrenheit delegate:self.delegate]];
    [self.outputs replaceObjectAtIndex:1 withObject:[self.class displayForValue:self.celsius delegate:self.delegate]];
    [self.outputs replaceObjectAtIndex:2 withObject:[self.class displayForValue:self.kelvin delegate:self.delegate]];
    [self.outputs replaceObjectAtIndex:3 withObject:[self.class displayForValue:rankine delegate:self.delegate]];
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
