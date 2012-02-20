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
    self.miperhour = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:0] delegate:self.delegate].value;
    self.kmperhour = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:1] delegate:self.delegate].value;
    self.ftpersecond = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:2] delegate:self.delegate].value;
    self.mpersecond = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:3] delegate:self.delegate].value;
    self.knots = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:4] delegate:self.delegate].value;
    mileperminute = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:5] delegate:self.delegate].value;
    mach = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:6] delegate:self.delegate].value;
    milepersecond = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:7] delegate:self.delegate].value;
    light = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:8] delegate:self.delegate].value;
    
    if ((miperhour==NIL_VALUE)||(kmperhour==NIL_VALUE)||(ftpersecond==NIL_VALUE)||(mpersecond==NIL_VALUE)||(knots==NIL_VALUE)||(mileperminute==NIL_VALUE)||(mach==NIL_VALUE)||(milepersecond==NIL_VALUE)||(light==NIL_VALUE)) {
        [self setOutputsToNil];
        return;
    }
    //add programming stuff
    for (int n=0; n<=10; n++) {
        if (miperhour) {
            kmperhour=miperhour*1.609344;
            ftpersecond=miperhour*1.4666667;
            knots=miperhour*0.86897624;
            mileperminute=miperhour/60;
            mach = miperhour/715.81961;
            milepersecond=miperhour/3600;
            light=miperhour/670616629.3844;
        }
        if (kmperhour&&!(miperhour&&mpersecond)) {
            miperhour=kmperhour*0.62137119;
            mpersecond=kmperhour*0.27777778;
        }
        if (mpersecond&&!kmperhour) {
            kmperhour=mpersecond*3.6;
        }
        if (ftpersecond&&!mpersecond) {
            mpersecond=ftpersecond*0.3048;
        }
        if (knots&&!miperhour) {
            miperhour=knots*1.1507794;
        }
        if (mileperminute&&!miperhour) {
            miperhour=mileperminute/0.01667;
        }
        if (milepersecond&&!miperhour) {
            miperhour=milepersecond/(0.00027777778);
        }
        if (mach&&!miperhour) {
            miperhour=mach/0.0014;
        }
        if (light&&!miperhour) {
            miperhour=light*670616629.3844;
        }
        
    }
    
    [self.outputs replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%g", self.miperhour]];
    [self.outputs replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%g", self.kmperhour]];
    [self.outputs replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%g", self.ftpersecond]];
    [self.outputs replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"%g", self.mpersecond]];
    [self.outputs replaceObjectAtIndex:4 withObject:[NSString stringWithFormat:@"%g", self.knots]];
    [self.outputs replaceObjectAtIndex:5 withObject:[NSString stringWithFormat:@"%g", mileperminute]];
    [self.outputs replaceObjectAtIndex:6 withObject:[NSString stringWithFormat:@"%g", mach]];
    [self.outputs replaceObjectAtIndex:7 withObject:[NSString stringWithFormat:@"%g", milepersecond]];
    [self.outputs replaceObjectAtIndex:8 withObject:[NSString stringWithFormat:@"%g", light]];
}

@synthesize inputs, outputs;

- (NSArray *)inputs
{
    if (!inputs){
        inputs = [[NSMutableArray alloc] initWithObjects:@"mile/h", @"kilometer/h", @"feet/s", @"meter/s", @"knots", @"mile/minute", @"mach", @"mile/s", @"light", nil];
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
