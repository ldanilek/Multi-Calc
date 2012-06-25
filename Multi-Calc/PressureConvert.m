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
    poundpersquarefoot = [[self.inputs objectAtIndex:0] analyzeExpression];
    poundpersquareinch = [[self.inputs objectAtIndex:1] analyzeExpression];
    atmosphere = [[self.inputs objectAtIndex:2] analyzeExpression];
    bars = [[self.inputs objectAtIndex:3] analyzeExpression];
    inchesOfMercury = [[self.inputs objectAtIndex:4] analyzeExpression];
    centimetersOfMercury = [[self.inputs objectAtIndex:5] analyzeExpression];
    milimetersOfMercury=[[self.inputs objectAtIndex:6] analyzeExpression];
    kilogramspersquaremeter = [[self.inputs objectAtIndex:7] analyzeExpression];
    pascals = [[self.inputs objectAtIndex:8] analyzeExpression];
    kiloPascals=[[self.inputs objectAtIndex:9] analyzeExpression];
    
	if ((![poundpersquarefoot goodNumber])||(![poundpersquareinch goodNumber])||(![atmosphere goodNumber])||(![bars goodNumber])||(![inchesOfMercury goodNumber])||(![centimetersOfMercury goodNumber])||(![kilogramspersquaremeter goodNumber])||(![pascals goodNumber])) {
        self.outputs=[NSArray arrayWithObject:@"Invalid"];
        return;
    }
    //add programming stuff
    
    NumberValue *(^valueString)(NSString *) = ^(NSString *numberString) {
        return [NumberValue number:[NSDecimalNumber decimalNumberWithString:numberString]];
    };
    
    NumberValue *value101325 = [NumberValue number:[NSDecimalNumber decimalNumberWithString:@"101325"]];
    NumberValue *value10332 = [NumberValue value:10332.274];
    NumberValue *value76 = valueString(@"76");
    NumberValue *value10 = valueString(@"10");
    NumberValue *value19 = valueString(@"19.921255");
    NumberValue *value1 = valueString(@"1.01325");
    NumberValue *value1000=valueString(@"1000");
    NumberValue *value14 = valueString(@"14.695949");
    NumberValue *value2116 = valueString(@"2116.2166");
    for (int n=0; n<3; n++) {
        if (atmosphere.value||atmosphere.imaginaryPart) {
            pascals=[atmosphere multiplyBy:value101325];
            kilogramspersquaremeter=[atmosphere multiplyBy:value10332];
            centimetersOfMercury=[atmosphere multiplyBy:value76];
            inchesOfMercury=[atmosphere multiplyBy:value19];
            bars=[atmosphere multiplyBy:value1];
            poundpersquareinch=[atmosphere multiplyBy:value14];
            poundpersquarefoot=[atmosphere multiplyBy:value2116];
        }
        if (pascals.value||pascals.imaginaryPart) {
            atmosphere=[pascals divideBy:value101325];
            kiloPascals=[pascals divideBy:value1000];
        }
        if (kilogramspersquaremeter.value||kilogramspersquaremeter.imaginaryPart) {
            atmosphere=[kilogramspersquaremeter divideBy:value10332];
        }
        if (centimetersOfMercury.value||centimetersOfMercury.imaginaryPart) {
            atmosphere=[centimetersOfMercury divideBy:value76];
            milimetersOfMercury=[centimetersOfMercury multiplyBy:value10];
        }
        if (milimetersOfMercury.value||milimetersOfMercury.imaginaryPart) {
            centimetersOfMercury=[milimetersOfMercury divideBy:value10];
        }
        if (kiloPascals.value||kiloPascals.imaginaryPart) {
            pascals=[kiloPascals multiplyBy:value1000];
        }
        if (inchesOfMercury.value||inchesOfMercury.imaginaryPart) {
            atmosphere=[inchesOfMercury divideBy:value19];
        }
        if (bars.value||bars.imaginaryPart) {
            atmosphere=[bars divideBy:value1];
        }
        if (poundpersquareinch.value||poundpersquareinch.imaginaryPart) {
            atmosphere=[poundpersquareinch divideBy:value14];
        }
        if (poundpersquarefoot.value||poundpersquarefoot.imaginaryPart) {
            atmosphere=[poundpersquarefoot divideBy:value2116];
        }
    }
    
    self.inputs = [NSArray arrayWithObjects:[poundpersquarefoot display], [poundpersquareinch display], [atmosphere display], [bars display], [inchesOfMercury display], [centimetersOfMercury display], [milimetersOfMercury display], [kilogramspersquaremeter display], [pascals display], [kiloPascals display], nil];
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
