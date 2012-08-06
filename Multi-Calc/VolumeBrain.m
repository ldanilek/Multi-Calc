//
//  VolumeBrain.m
//  Multi-Calc
//
//  Created by Lee Danilek on 8/1/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "VolumeBrain.h"

@implementation VolumeBrain

@synthesize inputTitles=_inputTitles;
@synthesize outputTitles=_outputTitles;

- (void)loadInputs {
    self.liter = [self analyzeExpressionInput:0].value;
    self.gallon = [self analyzeExpressionInput:1].value;
    self.cubicCentimeter=[self analyzeExpressionInput:2].value;
    self.cup=[self analyzeExpressionInput:3].value;
    self.ounce=[self analyzeExpressionInput:4].value;
    self.quart=[self analyzeExpressionInput:5].value;
    self.pint=[self analyzeExpressionInput:6].value;
    self.tablespoon=[self analyzeExpressionInput:7].value;
    self.teaspoon=[self analyzeExpressionInput:8].value;
}

- (BOOL)inputsGood {
	return YES;
}

- (void)compute
{
	[self loadInputs];
    
	if (![self inputsGood]) return;
    //add programming stuff
    
    if (self.quart) {
        self.gallon=self.quart/4.0;
    }
    
    if (self.gallon) {
        self.cubicCentimeter=self.gallon*3785.41;
    }
    if (self.liter) {
        self.cubicCentimeter=self.liter*1000;
    }
    if (self.ounce) {
        self.cubicCentimeter=self.ounce*29.5735;
    }
    if (self.pint) {
        self.cubicCentimeter=self.pint*473.176;
    }
    if (self.tablespoon) {
        self.cubicCentimeter=self.tablespoon*14.7868;
    }
    if (self.teaspoon) {
        self.cubicCentimeter=self.teaspoon*4.92892;
    }
    if (self.cup) {
        self.cubicCentimeter=self.cup*236.588;
    }
    
    if (self.cubicCentimeter) {
        self.gallon=self.cubicCentimeter*.000264172;
        self.cup=self.cubicCentimeter*.00422675;
        self.liter=self.cubicCentimeter*1000;
        self.ounce=self.cubicCentimeter*.033814;
        self.pint=self.cubicCentimeter*.00211338;
        self.tablespoon=self.cubicCentimeter*.067628;
        self.teaspoon=self.cubicCentimeter*.202884;
    }
    
    if (self.gallon) {
        self.quart=self.gallon*4;
    }
    
    self.inputs=[NSArray arrayWithObjects:[NSString displayOfDouble:self.liter], [NSString displayOfDouble:self.gallon], [NSString displayOfDouble:self.cubicCentimeter], [NSString displayOfDouble:self.cup], [NSString displayOfDouble:self.ounce], [NSString displayOfDouble:self.quart], [NSString displayOfDouble:self.pint], [NSString displayOfDouble:self.tablespoon], [NSString displayOfDouble:self.teaspoon], nil];
}


- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [NSArray arrayWithObjects:@"liter", @"gallon", @"cc (mL)", @"cup", @"ounce (fl oz)", @"quart", @"pint", @"tablespoon", @"teaspoon", nil];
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
//uncomment to be like a conversion
- (BOOL)onlyOneInput {
    return YES;
}

@synthesize formula=_formula;
@synthesize name=_name;

- (NSString *)name
{
    if (!_name){
        _name = @"Volume";
    }
    return _name;
}

- (NSString *)formula
{
    if (!_formula){
        _formula = @"Different units of volume to change between. Useful for everyday kitchen work.";
    }
    return _formula;
}

- (BOOL)autoCalculate {
    return YES;
}

- (NSArray *)equationsForGraphing {
    return nil;
}

@end
