//
//  SpeedConvert.m
//  Calculator
//
//  Created by Lee Danilek on 8/26/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "SpeedConvert.h"

@implementation SpeedConvert

@synthesize formula, name;

- (void)setOutputsToNil
{
    for (int n=0; n<self.outputs.count; n++) {
        [self.outputs replaceObjectAtIndex:n withObject:[NSNumber numberWithDouble:NIL_VALUE]];
    }
}

@synthesize onlyOneInput;

- (BOOL)onlyOneInput {
    return YES;
}

- (NSString *)name
{
    if (!name){
        name = @"Speed";
    }
    return name;
}

- (NSString *)formula
{
    if (!formula){
        formula = @"";
    }
    return formula;
}

@synthesize knots, miperhour, kmperhour, mpersecond, ftpersecond;

- (void)compute
{
    self.miperhour = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:0] delegate:self.delegate];
    self.kmperhour = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:1] delegate:self.delegate];
    self.ftpersecond = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:2] delegate:self.delegate];
    self.mpersecond = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:3] delegate:self.delegate];
    self.knots = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:4] delegate:self.delegate];
    
    if ((miperhour==NIL_VALUE)||(kmperhour==NIL_VALUE)||(ftpersecond==NIL_VALUE)||(mpersecond==NIL_VALUE)||(knots==NIL_VALUE)) {
        [self setOutputsToNil];
        return;
    }
    //add programming stuff
    for (int n=0; n<=10; n++) {
        if (miperhour) {
            kmperhour=miperhour*1.609344;
            ftpersecond=miperhour*1.4666667;
            knots=miperhour*0.86897624;
        }
        if (kmperhour) {
            miperhour=kmperhour*0.62137119;
            mpersecond=kmperhour*0.27777778;
        }
        if (mpersecond) {
            kmperhour=mpersecond*3.6;
        }
        if (ftpersecond) {
            mpersecond=ftpersecond*0.3048;
        }
        if (knots) {
            miperhour=knots*1.1507794;
        }
    }
    
    [self.outputs replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%g", self.miperhour]];
    [self.outputs replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%g", self.kmperhour]];
    [self.outputs replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%g", self.ftpersecond]];
    [self.outputs replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"%g", self.mpersecond]];
    [self.outputs replaceObjectAtIndex:4 withObject:[NSString stringWithFormat:@"%g", self.knots]];
}

@synthesize inputs, outputs;

- (NSArray *)inputs
{
    if (!inputs){
        inputs = [[NSMutableArray alloc] initWithObjects:@"mi/h", @"km/h", @"ft/s", @"m/s", @"knots", nil];
    }
    return inputs;
}

- (NSArray *)outputs
{
    if (!outputs){
        outputs = [[NSMutableArray alloc] initWithObjects:@"mi/h", @"km/h", @"ft/s", @"m/s", @"knots", nil];
    }
    return outputs;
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
