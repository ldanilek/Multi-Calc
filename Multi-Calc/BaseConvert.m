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

@synthesize decimal, binary, hexadecimal, base, value, desiredBase, finalValue;

- (NSString *)hitchhikerQuote
{
    NSString *quote = @"Congratulations! You've discovered the answer to life, the universe, and everything! Read below for a quote. \n–\n Narrator: There is a theory which states that if ever anyone discovers exactly what the Universe is for and why it is here, it will instantly disappear and be replaced by something even more bizarre and inexplicable. There is another theory which states that this has already happened.\n\nLater: I checked it very thoroughly, said the computer, and that quite definitely is the answer. I think the problem, to be quite honest with you, is that you've never actually known what the question is. \n\nBut it was the Great Question! The Ultimate Question of Life, the Universe and Everything, howled Loonquawl. \n\nYes, said Deep Thought with the air of one who suffers fools gladly, but what actually is it? \n\nA slow stupefied silence crept over the men as they stared at the computer and then at each other. Well, you know, it's just Everything ... Everything ... offered Phouchg weakly. Exactly! said Deep Thought. So once you know what the question actually is, you'll know what the answer means.\n\nLater: Six by nine. Forty two. That's it. That's all there is. I always thought something was fundamentally wrong with the universe";
    return quote;
}

@synthesize formula=_formula;
@synthesize name=_name;

- (void)compute
{
    self.decimal = [[self.inputs objectAtIndex:0] analyzeExpressionDelegate:self.delegate].value;
    self.binary = [self.inputs objectAtIndex:1];
    self.hexadecimal = [self.inputs objectAtIndex:2];
    self.value = [self.inputs objectAtIndex:3];
    self.base = [[self.inputs objectAtIndex:4] analyzeExpressionDelegate:self.delegate].value;
    self.desiredBase = [[self.inputs objectAtIndex:5] analyzeExpressionDelegate:self.delegate].value;
    double valueDouble = [self.value analyzeExpressionDelegate:self.delegate].value;
    if ((valueDouble==54)&&(self.base==13)) {
        _formula = [self hitchhikerQuote];
        _name = @"Answer";
        self.outputs = [NSArray arrayWithObjects:@"42", nil];
        return;
    }
    
    if ((decimal==NIL_VALUE)||(base==NIL_VALUE)||(base==NIL_VALUE)||(desiredBase==NIL_VALUE)) {
        self.outputs=[NSArray arrayWithObjects:@"Invalid", @"Input", nil];
        return;
    }
    //add programming stuff
    
    if (![value isEqualToString:@""]&&!base) base=10;
    
    for (int n=0; n<8; n++) {
        if (decimal) {
            self.binary=[ProgramBrain value:[NSString stringWithFormat:@"%g", decimal] convertBase:10 toBase:2];
            NSLog(@"Binary is %@", self.binary);
            self.hexadecimal=[ProgramBrain value:[NSString stringWithFormat:@"%g", decimal] convertBase:10 toBase:16];
            NSLog(@"Hex is %@", self.hexadecimal);
            self.finalValue=[ProgramBrain value:[NSString stringWithFormat:@"%g", decimal] convertBase:10 toBase:desiredBase];
            NSLog(@"Other is %@", self.finalValue);
        }
        if (![binary isEqual:@""]) {
            self.decimal=[[ProgramBrain value:binary convertBase:2 toBase:10] doubleValue];
            NSLog(@"Decimal is %@", [NSString stringWithFormat:@"%g", decimal]);
        }
        if (![hexadecimal isEqual:@""]) {
            decimal=[[ProgramBrain value:hexadecimal convertBase:16 toBase:10] doubleValue];
            NSLog(@"Decimal is %@", [NSString stringWithFormat:@"%g", decimal]);
        }
        if (base) {
            self.decimal=[[ProgramBrain value:value convertBase:base toBase:10] doubleValue];
            NSLog(@"Decimal is %@", [NSString stringWithFormat:@"%g", decimal]);
        }
    }
    if (!finalValue) {
        finalValue=@"0";
        binary=@"0";
        hexadecimal=@"0";
    }
    
    self.outputs = [NSArray arrayWithObjects:[NSString stringWithFormat:@"%g", decimal], self.binary, self.hexadecimal, self.finalValue, nil];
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
