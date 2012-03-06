//
//  CodeBrain.m
//  Calculator
//
//  Created by Lee Danilek on 12/10/11.
//  Copyright (c) 2011 Hanover High School. All rights reserved.
//


#import "CodeBrain.h"

@implementation CodeBrain

@synthesize formula=_formula;

- (void)compute
{
    clearText = [self.inputs objectAtIndex:0];
    hazyText = [self.inputs objectAtIndex:1];
    type = [[self.inputs objectAtIndex:2] analyzeExpressionDelegate:self.delegate].value;
    variance = [[self.inputs objectAtIndex:3] analyzeExpressionDelegate:self.delegate].value;
    if (!variance) variance=2;
    BOOL inputClearText = ![clearText isEqualToString:@""];
	if ((type==NIL_VALUE)||(variance==NIL_VALUE)) {
        self.outputs=[NSArray arrayWithObject:@"Invalid"];
        return;
    }
    NSString *final = @"";
    //add programming stuff
    
    if (inputClearText) {
        if (type==1) {
            final = [ProgramBrain codeClearText:clearText withCodeType:BaseSwitch variation:variance];
        }
        hazyText=final;
    } else {
        if (type==1) {
            final = [ProgramBrain decodeCode:hazyText withCodeType:BaseSwitch variation:variance];
        }
        clearText=final;
    }
    
    _formula = final;
    self.outputs=[NSArray arrayWithObject:final];
}

@synthesize inputTitles=_inputTitles, outputTitles=_outputTitles;

- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [NSArray arrayWithObjects:@"Clear", @"Code", @"Type", @"V", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = [NSArray arrayWithObjects:@"Final", nil];
    }
    return _outputTitles;
}

@synthesize onlyOneInput;

- (BOOL)onlyOneInput {
    return NO;
}

@synthesize name;

- (NSString *)name
{
    if (!name){
        name = @"Coding";
    }
    return name;
}

- (NSString *)formula
{
    if (!_formula){
        _formula = @"This program is for encoding messages using special cyphers specific to this app. They are most easily decoded using this program (on someone else's device). Input Clear message or Coded message. Then input Type (currently 1-2). Finally input variation (completely changes final but uses the same cypher), which practically allows integers 2-10.";
    }
    return _formula;
}

@end
