//
//  WeightConvert.m
//  Calculator
//
//  Created by Lee Danilek on 12/16/11.
//  Copyright (c) 2011 Hanover High School. All rights reserved.
//

#import "WeightConvert.h"

@implementation WeightConvert

- (void)compute
{
    gram = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:0] delegate:self.delegate].value;
    ounce = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:1] delegate:self.delegate].value;
    pound = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:2] delegate:self.delegate].value;
    kilogram = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:3] delegate:self.delegate].value;
    ton = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:4] delegate:self.delegate].value;
    metricTon = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:5] delegate:self.delegate].value;
    
	if ((gram==NIL_VALUE)||(ounce==NIL_VALUE)||(pound==NIL_VALUE)||(kilogram==NIL_VALUE)||(ton==NIL_VALUE)||(metricTon==NIL_VALUE)) {
        [self setOutputsToNil];
        return;
    }
    //add programming stuff
    
    for (int n=0; n<10; n++) {
        if (pound) {
            ounce=16*pound;
            ton=pound/2000;
            metricTon=pound/2204.6226;
            kilogram=pound/2.2046226;
            gram=pound*453.59237;
        }
        if (metricTon) {
            kilogram=metricTon*1000;
            pound=metricTon*2204.6226;
        }
        if (kilogram) {
            metricTon=kilogram/1000;
        }
        if (ounce) {
            pound=ounce/16;
        }
        if (ton) {
            pound=ton*2000;
        }
        if (gram) {
            pound=gram*.0022046226;
        }
    }
    
    
    [self.outputs replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%g", gram]];
    [self.outputs replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%g", ounce]];
    [self.outputs replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%g", pound]];
    [self.outputs replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"%g", kilogram]];
    [self.outputs replaceObjectAtIndex:4 withObject:[NSString stringWithFormat:@"%g", ton]];
    [self.outputs replaceObjectAtIndex:5 withObject:[NSString stringWithFormat:@"%g", metricTon]];
}

@synthesize inputs, outputs;

- (NSArray *)inputs
{
    if (!inputs){
        inputs = [[NSMutableArray alloc] initWithObjects:@"gram", @"ounce", @"pound", @"kilogram", @"ton", @"metric ton", nil];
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
        name = @"Weight";
    }
    return name;
}

- (NSString *)formula
{
    if (!formula){
        formula = @"Okay, this is mass, not weight. Convert grams, ounces, pound, kilogram, ton, and metric ton. I called it weight because for all practical purposes weight is mass.";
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
