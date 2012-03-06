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
    gram = [[self.inputs objectAtIndex:0] analyzeExpressionDelegate:self.delegate].value;
    ounce = [[self.inputs objectAtIndex:1] analyzeExpressionDelegate:self.delegate].value;
    pound = [[self.inputs objectAtIndex:0] analyzeExpressionDelegate:self.delegate].value;
    kilogram = [[self.inputs objectAtIndex:3] analyzeExpressionDelegate:self.delegate].value;
    ton = [[self.inputs objectAtIndex:4] analyzeExpressionDelegate:self.delegate].value;
    metricTon = [[self.inputs objectAtIndex:5] analyzeExpressionDelegate:self.delegate].value;
    
	if ((gram==NIL_VALUE)||(ounce==NIL_VALUE)||(pound==NIL_VALUE)||(kilogram==NIL_VALUE)||(ton==NIL_VALUE)||(metricTon==NIL_VALUE)) {
        self.outputs=[NSArray arrayWithObjects:@"Bad", @"Input", @"", @"", @"", @"", nil];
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
    
    self.outputs = [NSArray arrayWithObjects:[NSString aDouble:gram], [NSString aDouble:ounce], [NSString aDouble:pound], [NSString aDouble:kilogram], [NSString aDouble:ton], [NSString aDouble:metricTon], nil];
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
