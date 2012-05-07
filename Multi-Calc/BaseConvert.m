//
//  BaseConvert.m
//  Calculator
//
//  Created by Lee Danilek on 9/28/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "BaseConvert.h"

@implementation BaseConvert

@synthesize onlyOneInput;

- (BOOL)onlyOneInput {
    return NO;
}

@synthesize decimal=_decimal, binary=_binary, hexadecimal=_hexadecimal, base=_base, value=_value, desiredBase=_desiredBase, finalValue=_finalValue;

- (NSString *)hitchhikerQuote
{
    NSString *quote = @"<h3>Congratulations! You've discovered the answer to life, the universe, and everything! Read below for a quote.</h3> <h2>–</h2><h4><p>Narrator: There is a theory which states that if ever anyone discovers exactly what the Universe is for and why it is here, it will instantly disappear and be replaced by something even more bizarre and inexplicable. There is another theory which states that this has already happened.</p><p>Later: I checked it very thoroughly, said the computer, and that quite definitely is the answer. I think the problem, to be quite honest with you, is that you've never actually known what the question is.</p><p>But it was the Great Question! The Ultimate Question of Life, the Universe and Everything, howled Loonquawl.</p><p>Yes, said Deep Thought with the air of one who suffers fools gladly, but what actually is it?</p><p>A slow stupefied silence crept over the men as they stared at the computer and then at each other. Well, you know, it's just Everything ... Everything ... offered Phouchg weakly. Exactly! said Deep Thought. So once you know what the question actually is, you'll know what the answer means.</p><p>Later: Six by nine. Forty two. That's it. That's all there is. I always thought something was fundamentally wrong with the universe</p>";
    return quote;
}

@synthesize formula=_formula;
@synthesize name=_name;

- (void)compute
{
    self.decimal = [[self.inputs objectAtIndex:0] analyzeExpression].value;
    self.binary = [self.inputs objectAtIndex:1];
    self.hexadecimal = [self.inputs objectAtIndex:2];
    self.value = [self.inputs objectAtIndex:3];
    self.base = [[self.inputs objectAtIndex:4] analyzeExpression].value;
    self.desiredBase = [[self.inputs objectAtIndex:5] analyzeExpression].value;
    double valueDouble = [self.value analyzeExpression].value;
    if ((valueDouble==54)&&((self.base==13)||(self.desiredBase==13))) {
        _formula = [self hitchhikerQuote];
        _name = @"Answer";
        self.outputs = [NSArray arrayWithObjects:@"42", nil];
        return;
    }
    
    if ((self.decimal==NIL_VALUE)||(self.base==NIL_VALUE)||(self.desiredBase==NIL_VALUE)) {
        self.outputs=[NSArray arrayWithObjects:@"Invalid", @"Input", nil];
        return;
    }
    //add programming stuff
    
    if (![self.value equals:@""]&&!self.base) self.base=10;
    
    for (int n=0; n<8; n++) {
        if (self.decimal) {
            self.binary=[[NSString stringWithFormat:@"%g", self.decimal] convertBase:10 toBase:2];
            NSLog(@"Binary is %@", self.binary);
            self.hexadecimal=[[NSString stringWithFormat:@"%g", self.decimal] convertBase:10 toBase:16];
            NSLog(@"Hex is %@", self.hexadecimal);
            self.finalValue=[[NSString stringWithFormat:@"%g", self.decimal] convertBase:10 toBase:self.desiredBase];
            NSLog(@"Other is %@", self.finalValue);
        }
        if (![self.binary isEqual:@""]) {
            self.decimal=[[self.binary convertBase:2 toBase:10] doubleValue];
            NSLog(@"Decimal is %@", [NSString stringWithFormat:@"%g", self.decimal]);
        }
        if (![self.hexadecimal isEqual:@""]) {
            self.decimal=[[self.hexadecimal convertBase:16 toBase:10] doubleValue];
            NSLog(@"Decimal is %@", [NSString stringWithFormat:@"%g", self.decimal]);
        }
        if (self.base) {
            self.decimal=[[self.value convertBase:self.base toBase:10] doubleValue];
            NSLog(@"Decimal is %@", [NSString stringWithFormat:@"%g", self.decimal]);
        }
    }
    if (!self.finalValue) {
        self.finalValue=@"0";
        self.binary=@"0";
        self.hexadecimal=@"0";
    }
    
    self.outputs = [NSArray arrayWithObjects:[NSString displayOfDouble:self.decimal], self.binary, self.hexadecimal, self.finalValue, nil];
}

@synthesize inputTitles=_inputTitles, outputTitles=_outputTitles;

- (NSArray *)inputTitles
{
    if (!_inputTitles) {
        _inputTitles = [[NSMutableArray alloc] initWithObjects:@"dec", @"bi", @"hex", @"value", @"base", @"New", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = [[NSMutableArray alloc] initWithObjects:@"dec", @"bi", @"hex", @"final", nil];
    }
    return _outputTitles;
}

- (NSString *)name
{
    if (!_name){
        _name = @"Base";
    }
    return _name;
}

- (NSString *)formula
{
    if (!_formula){
        _formula = @"Input numbers in decimal, binary, or hexadecimal and get the conversion into the other two and a base of your choice. Input a value and a base to convert to decimal, binary, hexadecimal, and a new base. Unfortunately, due to the nature of bases which use letters, syntax is not as lenient as usual. Letters mustn't be captialized and no operations are supported, except in decimal, base, and new base.";
    }
    return _formula;
}

@end
