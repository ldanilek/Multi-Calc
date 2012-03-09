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
    poundpersquarefoot = [[self.inputs objectAtIndex:0] analyzeExpressionDelegate:self.delegate];
    poundpersquareinch = [[self.inputs objectAtIndex:1] analyzeExpressionDelegate:self.delegate];
    atmosphere = [[self.inputs objectAtIndex:2] analyzeExpressionDelegate:self.delegate];
    bars = [[self.inputs objectAtIndex:3] analyzeExpressionDelegate:self.delegate];
    inchesOfMercury = [[self.inputs objectAtIndex:4] analyzeExpressionDelegate:self.delegate];
    centimetersOfMercury = [[self.inputs objectAtIndex:5] analyzeExpressionDelegate:self.delegate];
    milimetersOfMercury=[[self.inputs objectAtIndex:6] analyzeExpressionDelegate:self.delegate];
    kilogramspersquaremeter = [[self.inputs objectAtIndex:7] analyzeExpressionDelegate:self.delegate];
    pascals = [[self.inputs objectAtIndex:8] analyzeExpressionDelegate:self.delegate];
    kiloPascals=[[self.inputs objectAtIndex:9] analyzeExpressionDelegate:self.delegate];
    
	if ((!GoodValue(poundpersquarefoot))||(!GoodValue(poundpersquareinch))||(!GoodValue(atmosphere))||(!GoodValue(bars))||(!GoodValue(inchesOfMercury))||(!GoodValue(centimetersOfMercury))||(!GoodValue(kilogramspersquaremeter))||(!GoodValue(pascals))) {
        self.outputs=[NSArray arrayWithObject:@"Invalid"];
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
            kiloPascals=Divide(pascals, value(1000));
        }
        if (kilogramspersquaremeter.value||kilogramspersquaremeter.imaginaryPart) {
            atmosphere=Divide(kilogramspersquaremeter,value(10332.274));
        }
        if (centimetersOfMercury.value||centimetersOfMercury.imaginaryPart) {
            atmosphere=Divide(centimetersOfMercury,value(76));
            milimetersOfMercury=Multiply(centimetersOfMercury, value(10));
        }
        if (milimetersOfMercury.value||milimetersOfMercury.imaginaryPart) {
            centimetersOfMercury=Divide(milimetersOfMercury, value(10));
        }
        if (kiloPascals.value||kiloPascals.imaginaryPart) {
            pascals=Multiply(kiloPascals, value(1000));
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
        if (poundpersquarefoot.value||poundpersquarefoot.imaginaryPart) {
            atmosphere=Divide(poundpersquarefoot,value(2116.2166));
        }
    }
    
    self.inputs = [NSArray arrayWithObjects:[NSString displayOfValue:poundpersquarefoot delegate:self.delegate], [NSString displayOfValue:poundpersquareinch delegate:self.delegate], [NSString displayOfValue:atmosphere delegate:self.delegate], [NSString displayOfValue:bars delegate:self.delegate], [NSString displayOfValue:inchesOfMercury delegate:self.delegate], [NSString displayOfValue:centimetersOfMercury delegate:self.delegate], [NSString displayOfValue:milimetersOfMercury delegate:self.delegate], [NSString displayOfValue:kilogramspersquaremeter delegate:self.delegate], [NSString displayOfValue:pascals delegate:self.delegate], [NSString displayOfValue:kiloPascals delegate:self.delegate], nil];
}

@synthesize inputTitles=_inputTitles, outputTitles=_outputTitles;

//²
- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [NSArray arrayWithObjects:@"lb/ft²", @"lb/in²", @"atmospheres", @"bar", @"inches of Hg", @"cm of Hg", @"mm of Hg", @"kg/m²", @"pascals", @"kiloPascals", nil];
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

- (BOOL)onlyOneInput {
    return YES;
}

@synthesize formula, name;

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
        formula = @"Convert between pounds per square foot, pounds per square inch, atmospheres, bars, inches of mercury, centimeters of mercury, milimeters of mercury, kilograms per square meter, pascals, and kilopascals.";
    }
    return formula;
}

@end
