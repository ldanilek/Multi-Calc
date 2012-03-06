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
    self.miperhour = [[self.inputs objectAtIndex:0] analyzeExpressionDelegate:self.delegate].value;
    self.kmperhour = [[self.inputs objectAtIndex:1] analyzeExpressionDelegate:self.delegate].value;
    self.ftpersecond = [[self.inputs objectAtIndex:2] analyzeExpressionDelegate:self.delegate].value;
    self.mpersecond = [[self.inputs objectAtIndex:3] analyzeExpressionDelegate:self.delegate].value;
    self.knots = [[self.inputs objectAtIndex:4] analyzeExpressionDelegate:self.delegate].value;
    mileperminute = [[self.inputs objectAtIndex:5] analyzeExpressionDelegate:self.delegate].value;
    mach = [[self.inputs objectAtIndex:6] analyzeExpressionDelegate:self.delegate].value;
    milepersecond = [[self.inputs objectAtIndex:7] analyzeExpressionDelegate:self.delegate].value;
    light = [[self.inputs objectAtIndex:8] analyzeExpressionDelegate:self.delegate].value;
    
    if ((miperhour==NIL_VALUE)||(kmperhour==NIL_VALUE)||(ftpersecond==NIL_VALUE)||(mpersecond==NIL_VALUE)||(knots==NIL_VALUE)||(mileperminute==NIL_VALUE)||(mach==NIL_VALUE)||(milepersecond==NIL_VALUE)||(light==NIL_VALUE)) {
        self.outputs=[NSArray arrayWithObject:@"Invalid"];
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
    
    self.outputs = [NSArray arrayWithObjects:[NSString stringWithFormat:@"%g", self.miperhour], [NSString stringWithFormat:@"%g", self.kmperhour], [NSString stringWithFormat:@"%g", self.ftpersecond], [NSString stringWithFormat:@"%g", self.mpersecond], [NSString stringWithFormat:@"%g", self.knots], [NSString stringWithFormat:@"%g", mileperminute], [NSString stringWithFormat:@"%g", mach], [NSString stringWithFormat:@"%g", milepersecond], [NSString stringWithFormat:@"%g", light], nil];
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
