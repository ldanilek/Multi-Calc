//
//  LengthConvert.m
//  Calculator
//
//  Created by Lee Danilek on 8/27/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "LengthConvert.h"

@implementation NSString (FeetInches)

- (NumberValue *)analyzeFeetInches {
    NumberValue *interpretation;
    NSString *inchesIdentifier;
    if ([self containsString:@"\""]) {
        inchesIdentifier=@"\"";
    }
    if ([self containsString:@"''"]) {
        inchesIdentifier=@"''";
    }
    
    NSString *feetIdentifier;
    if ([self containsString:@"'"]) {
        feetIdentifier=@"'";
    }
    if ([self containsString:@"feet"]) {
        feetIdentifier=@"feet";
    }
    if ([self containsString:@"foot"]) {
        feetIdentifier=@"foot";
    }
    
    if (inchesIdentifier) {//has quote, means inches
        NumberValue *feet;
        NumberValue *inches;
        
        if (feetIdentifier) {
            NSString *feetString = [self substringToIndex:[self rangeOfString:feetIdentifier].location];
            NSString *inchesString = [[[[self deleteSubstring:@" "] deleteFirst:feetString] deleteSubstring:inchesIdentifier] deleteSubstring:feetIdentifier];
            feet=[feetString analyzeExpression];
            inches = [inchesString analyzeExpression];
        } else {
            //just inches
            inches = [[self deleteSubstring:inchesIdentifier] analyzeExpression];
        }
        
        NumberValue *twelve = [NumberValue integer:12];
        interpretation = feet;//if just inches, still nil
        NumberValue *inchesInTermsOfFeet = [inches divideBy:twelve];
        if (!interpretation) {//just inches
            interpretation = inchesInTermsOfFeet;
        } else {
            //add inches
            interpretation = [inchesInTermsOfFeet add:feet];
        }
        
    } else {
        //just feet
        interpretation = [[self deleteSubstring:feetIdentifier] analyzeExpression];
    }
    return interpretation;
}

+ (NSString *)displayFeet:(double)feetAndInches {
    int feet = floor(feetAndInches);
    if (!feet) {
        return [self displayOfDouble:feetAndInches];
    }
    double inchesInTermsOfFeet = feetAndInches-feet;//in feet
    double inches = ( inchesInTermsOfFeet * 12 );
    NSString *inchesDisplay = [[NSString stringForDouble:inches] roundDecimalPlaces:2];
    if ([inchesDisplay isEqualToString:@"0"]) {//no inches
        return [NSString stringWithFormat:@"%d", feet];
    }
    NSString *display = [NSString stringWithFormat:@"%d' %@\"", feet, inchesDisplay];
    return display;
}

@end

@implementation LengthConvert

@synthesize formula, name;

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
        formula = @"Length, like temperature, mass, and time, is a fundamental property. Unlike density, speed, and pressure, it is found by measurement, rather than computation.";
    }
    return formula;
}

@synthesize mile, foot, inch, centimeter, meter, nauticalMile, yard, kilometer;

- (void)compute
{
    self.centimeter = [self.inputs[0] analyzeExpression].value;
    self.inch = [[self.inputs objectAtIndex:1] analyzeExpression].value;
    self.foot = [self.inputs[2] analyzeFeetInches].value;
    self.yard = [[self.inputs objectAtIndex:3] analyzeExpression].value;
    self.meter =[[self.inputs objectAtIndex:4] analyzeExpression].value;
    self.kilometer = [[self.inputs objectAtIndex:5] analyzeExpression].value;
    self.nauticalMile = [[self.inputs objectAtIndex:6] analyzeExpression].value;
    self.mile = [[self.inputs objectAtIndex:7] analyzeExpression].value;
    
    if (isnan(centimeter)||isnan(inch)||isnan(foot)||isnan(yard)||isnan(meter)||isnan(kilometer)||isnan(nauticalMile)||isnan(mile)) {
        self.outputs=@[@"Invalid"];
        return;
    }
    //add programming stuff
    static DecimalNumber *feetPerMile;
    if (!feetPerMile) feetPerMile = [DecimalNumber integer:5280];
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
    
    self.inputs=[NSArray arrayWithObjects:[NSString displayOfDouble:self.centimeter], [NSString displayOfDouble:self.inch], [NSString displayFeet:self.foot], [NSString displayOfDouble:self.yard], [NSString displayOfDouble:self.meter], [NSString displayOfDouble:self.kilometer], [NSString displayOfDouble:self.nauticalMile], [NSString displayOfDouble:self.mile], nil];
}

@synthesize inputTitles=_inputTitles, outputTitles=_outputTitles;

- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [[NSMutableArray alloc] initWithObjects:@"centimeter", @"inch", @"foot", @"yard", @"meter", @"kilometer", @"nautical mile", @"mile", nil];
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


