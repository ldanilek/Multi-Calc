//
//  TemperatureConvert.m
//  Calculator
//
//  Created by Lee Danilek on 8/26/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "TemperatureConvert.h"

@implementation TemperatureConvert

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
        formula = @"<p>C=(F-32)/1.8=273.15+K</p><p>K=R/1.8</p><ul><li>Fahrenheit is the unit of measure used in the Imperical system where water's freezing and boiling points are at 32˚ and 212˚, respectively</li><li>Celsius is the common temperature unit for the rest of the world, because it conveniently has water's freezing and boiling points at 0˚ and 100˚, respectively</li><li>Kelvin is the scientific unit of temperature. One degree change in Kelvin is the same as one degree change in Celsius, but the scale starts with 0K at absolute zero, a very important scientific value.</li><li>Rankine is an obscure unit of measure for English and American scientists, because it starts with 0 degrees Rankine as absolute zero but has one degree of change equal to one degree of change in the Fahrenheit scale.</li></ul>";
    }
    return formula;
}

@synthesize fahrenheit=_fahrenheit, celsius=_celsius, kelvin=_kelvin;

#define ABSOLUTE_ZERO_CELSUIS 273.15

- (void)compute
{
    self.fahrenheit = [[self.inputs objectAtIndex:0] analyzeExpression];
    self.celsius = [[self.inputs objectAtIndex:1] analyzeExpression];
    self.kelvin = [[self.inputs objectAtIndex:2] analyzeExpression];
    rankine = [[self.inputs objectAtIndex:3] analyzeExpression];
    //add programming stuff
    NumberValue *absoluteValue = [NumberValue value:ABSOLUTE_ZERO_CELSUIS];
    if (_fahrenheit.error!=BlankInput) {//if not blank
        _celsius.value=((_fahrenheit.value-32)/(1.8));
        _kelvin=[_celsius add:absoluteValue];
        rankine=[_kelvin multiplyBy:[NumberValue value:1.8]];
    } else if (_celsius.error!=BlankInput) {
        _fahrenheit.error=NoError;
        _fahrenheit.value=((_celsius.value*1.8)+32);
        _kelvin=[_celsius add:absoluteValue];
        rankine=[_kelvin multiplyBy:[NumberValue value:1.8]];
    } else if (_kelvin.error!=BlankInput) {
        _celsius=[_kelvin subtract:absoluteValue];
        _fahrenheit.error=NoError;
        _fahrenheit.value=((_celsius.value*1.8)+32);
        rankine=[_kelvin multiplyBy:[NumberValue value:1.8]];
    } else if (rankine.error!=BlankInput) {
        _kelvin=[rankine divideBy:[NumberValue value:1.8]];
        _celsius=[_kelvin subtract:absoluteValue];
        _fahrenheit.error=NoError;
        _fahrenheit.value=((_celsius.value*1.8)+32);
    } else {
        _kelvin=[NumberValue value:0];
        _celsius=[_kelvin subtract:absoluteValue];
        _fahrenheit.error=NoError;
        _fahrenheit.value=((_celsius.value*1.8)+32);
        rankine=[NumberValue value:0];
    }
    _celsius.error=NoError;
    _kelvin.error=NoError;
    rankine.error=NoError;
    if (_kelvin.value<0) {
        self.outputs=[NSArray arrayWithObjects:@"Negative", @"Density", @"Retry", @"Please", nil];
    }
    self.inputs=[NSArray arrayWithObjects:[self.fahrenheit display], [self.celsius display], [self.kelvin display], [rankine display], nil];
}

@synthesize onlyOneInput;

- (BOOL)onlyOneInput {
    return YES;
}

@synthesize inputTitles=_inputTitles, outputTitles=_outputTitles;

- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [NSArray arrayWithObjects:@"Fahrenheit", @"Celsius", @"Kelvin", @"Rankine", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = self.inputTitles;
    }
    return _outputTitles;
}

@end
