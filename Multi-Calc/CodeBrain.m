//
//  CodeBrain.m
//  Calculator
//
//  Created by Lee Danilek on 12/10/11.
//  Copyright (c) 2011 Hanover High School. All rights reserved.
//


#import "CodeBrain.h"

@implementation CodeBrain

- (void)compute
{
    clearText = [self.inputs objectAtIndex:0];
    hazyText = [self.inputs objectAtIndex:1];
    type = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:2] delegate:self.delegate].value;
    variance = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:3] delegate:self.delegate].value;
    if (!variance) variance=2;
    BOOL inputClearText = ![clearText isEqualToString:@""];
	if ((type==NIL_VALUE)||(variance==NIL_VALUE)) {
        [self setOutputsToNil];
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
    
    self.formula = final;
    //[self copy:final];
    [self.outputs replaceObjectAtIndex:0 withObject:final];
}

@synthesize inputs, outputs;

- (NSArray *)inputs
{
    if (!inputs){
        inputs = [[NSMutableArray alloc] initWithObjects:@"Clear", @"Code", @"Type", @"V", nil];
    }
    return inputs;
}

- (NSArray *)outputs
{
    if (!outputs){
        outputs = [[NSMutableArray alloc] initWithObjects:@"Final", nil];
    }
    return outputs;
}

@synthesize onlyOneInput;

- (BOOL)onlyOneInput {
    return NO;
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
        name = @"Coding";
    }
    return name;
}

- (NSString *)formula
{
    if (!formula){
        formula = @"This program is for encoding messages using special cyphers specific to this app. They are most easily decoded using this program (on someone else's device). Input Clear message or Coded message. Then input Type (currently 1-2). Finally input variation (completely changes final but uses the same cypher), which practically allows integers 2-10.";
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
