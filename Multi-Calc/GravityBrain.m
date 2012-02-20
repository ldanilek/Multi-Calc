//
//  GravityBrain.m
//  Calculator
//
//  Created by Lee Danilek on 9/3/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "GravityBrain.h"

@implementation GravityBrain

- (void)setOutputsToNil
{
    for (int n=0; n<self.outputs.count; n++) {
        [self.outputs replaceObjectAtIndex:n withObject:[NSNumber numberWithDouble:NIL_VALUE]];
    }
}

@synthesize velocity, gravity, initialX, initialY, desiredHeight, desiredDistance, time1, time2, distance1, distance2;

- (void)compute
{
    self.velocity = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:0] delegate:self.delegate].value;
    angle = [ProgramBrain analyzeAngle:[self.inputs objectAtIndex:1] outputDefault:NO delegate:self.delegate].value;
    self.desiredHeight = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:2]  delegate:self.delegate].value;
    self.desiredDistance = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:3]  delegate:self.delegate].value;
    //desiredTime = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:4] delegate:self.delegate];
    self.initialX = [ProgramBrain analyzeCoordinateX:[self.inputs objectAtIndex:4] delegate:self.delegate].value;
    self.initialY = [ProgramBrain analyzeCoordinateY:[self.inputs objectAtIndex:4] delegate:self.delegate].value;
    self.gravity = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:5]  delegate:self.delegate].value;
   
    if ((velocity==NIL_VALUE)||(angle==NIL_VALUE)||(desiredDistance==NIL_VALUE)||(desiredHeight==NIL_VALUE)||(gravity==NIL_VALUE)||(initialX==NIL_VALUE)||(initialY==NIL_VALUE)) {
        [self setOutputsToNil];
        return;
    }
    
    //add programming stuff
    if (!gravity) {//if no gravity input, f/s^2
        if ([self.delegate valueForSettingTitle:@"Metric"]) {
            gravity=9.8;
        } else {
            gravity=32;
        }
    }
    if (!angle) {
        angle=[ProgramBrain analyzeAngle:@"90°" outputDefault:NO delegate:self.delegate].value;
    }
    double velocityX = cos(angle)*velocity;
    double velocityY = sin(angle)*velocity;
    
    double (^square)(double) = ^(double toSquare) {
        return toSquare*toSquare;
    };
    
    //Y(t)=-gravity/2*t² + velocityY*t + initialY
    //desiredDistance=velocityX*t + initialX
    if (desiredDistance) {
        //t=(X-initialX)/velocityX
        time1=(desiredDistance-initialX)/velocityX;
        distance1=-gravity/2*square(time1) + velocityY*time1 + initialY;
        distance1=[ProgramBrain round:distance1 toDecimals:6];
    } else if (desiredTime) {
#warning DESIRED_TIME
    } else {
        //t=(velocityY - sqrt(velocityY²+2*gravity*(initialY-Y)))/gravity
        //t=(velocityY + sqrt(velocityY²+2*gravity*(initialY-Y)))/gravity
        time1=(velocityY - sqrt(square(velocityY) + 2*gravity*(initialY-desiredHeight)))/gravity;
        time2=(velocityY + sqrt(square(velocityY) + 2*gravity*(initialY-desiredHeight)))/gravity;
        distance1=velocityX*time1 + initialX;
        distance2=velocityX*time2 + initialX;
        distance1 = [ProgramBrain round:distance1 toDecimals:6];
        distance2 = [ProgramBrain round:distance2 toDecimals:6];
    }
    double (^average)(double, double) = ^(double first, double second) {
        return (first+second)/2;
    };
    double h=0;
    double k=0;
    double t=0;
    h=average(distance1, distance2);
    t=average(time1, time2);
    k=-gravity/2*square(t) + velocityY*t + initialY;
    
    //Y(x)=-gravity/2*(x-initialX)/velocityX + velocityY*(x-initialX)/velocityX + initialY
    
    [self.outputs replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%g", self.time1]];
    [self.outputs replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%g", self.distance1]];
    [self.outputs replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%g", self.time2]];
    [self.outputs replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"%g", self.distance2]];
    [self.outputs replaceObjectAtIndex:4 withObject:[NSString stringWithFormat:@"%g", h]];
    [self.outputs replaceObjectAtIndex:5 withObject:[NSString stringWithFormat:@"%g", k]];
    [self.outputs replaceObjectAtIndex:6 withObject:[NSString stringWithFormat:@"%g", t]];
}

@synthesize inputs, outputs;

- (NSArray *)inputs
{
    if (!inputs){
        inputs = [[NSMutableArray alloc] initWithObjects:@"V", @"θ", @"H₁", @"D₁", /*@"T₁",*/ @"P₀", @"G", nil];
    }
    return inputs;
}

- (NSArray *)outputs
{
    if (!outputs){
        outputs = [[NSMutableArray alloc] initWithObjects:@"Time", @"Location", @"Time", @"Location", @"H", @"K", @"Time", nil];
    }
    return outputs;
}

@synthesize formula, name;

- (NSString *)name
{
    if (!name){
        name = @"Gravity";
    }
    return name;
}

- (NSString *)formula
{
    if (!formula){// OR Desired Time
        formula = @"Input:\n  Initial speed, Angle from ground, Desired Height OR Desired Distance, Initial Position, Gravity.\n  Outputs: Time and location (x or y or t, depending which other is desired), Vertex (time, place (h,k)) of fall.\n\nDefaults: Velocity - 0; Angle - vertical; Desired Height - 0; Gravity - 32 or 9.8 depending on Metric setting (Earth); Initial Position - (0, 0). This program is to find the location of an object in freefall in a two-dimenstional plane. Enter a point like usual (x, y).";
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