//
//  GravityBrain.m
//  Calculator
//
//  Created by Lee Danilek on 9/3/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "GravityBrain.h"

@implementation GravityBrain

@synthesize velocity, gravity, initialX, initialY, desiredHeight, desiredDistance, time1, time2, distance1, distance2;

- (void)compute
{
    self.velocity = [[self.inputs objectAtIndex:0] analyzeExpressionDelegate:self.delegate].value;
    angle = [[self.inputs objectAtIndex:1] analyzeAngleOutputDefault:NO delegate:self.delegate].value;
    self.desiredHeight = [[self.inputs objectAtIndex:2] analyzeExpressionDelegate:self.delegate].value;
    self.desiredDistance = [[self.inputs objectAtIndex:3] analyzeExpressionDelegate:self.delegate].value;
    desiredTime = [[self.inputs objectAtIndex:4] analyzeExpressionDelegate:self.delegate].value;
    self.initialX = [[self.inputs objectAtIndex:5] analyzePointDelegate:self.delegate].x.value;
    self.initialY = [[self.inputs objectAtIndex:5] analyzePointDelegate:self.delegate].y.value;
    self.gravity = [[self.inputs objectAtIndex:6] analyzeExpressionDelegate:self.delegate].value;
   
    if ((velocity==NIL_VALUE)||(angle==NIL_VALUE)||(desiredDistance==NIL_VALUE)||(desiredHeight==NIL_VALUE)||(gravity==NIL_VALUE)||(initialX==NIL_VALUE)||(initialY==NIL_VALUE)) {
        self.outputs=[NSArray arrayWithObjects:@"Bad", @"Input", @"Try", @"Again", @"", @"", @"", nil];
        return;
    }
    
    if (!gravity) {//if no gravity input, f/s^2
        if ([self.delegate valueForSettingTitle:@"Metric"]) {
            gravity=9.8;
        } else {
            gravity=32;
        }
    }
    if (!angle) {
        angle=[@"90°" analyzeAngleOutputDefault:NO delegate:self.delegate].value;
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
        distance1.y=-gravity/2*square(time1) + velocityY*time1 + initialY;
        distance1.y=[ProgramBrain round:distance1.y toDecimals:6];
        distance1.x=desiredDistance;
    } else if (desiredTime) {
        distance1.x=velocityX*desiredTime+initialX;
        distance1.y=-gravity/2*(desiredTime*desiredTime) + velocityY*desiredTime + initialY;
    } else {
        //t=(velocityY - sqrt(velocityY²+2*gravity*(initialY-Y)))/gravity
        //t=(velocityY + sqrt(velocityY²+2*gravity*(initialY-Y)))/gravity
        time1=(velocityY - sqrt(square(velocityY) + 2*gravity*(initialY-desiredHeight)))/gravity;
        time2=(velocityY + sqrt(square(velocityY) + 2*gravity*(initialY-desiredHeight)))/gravity;
        distance1.x=velocityX*time1 + initialX;
        distance2.x=velocityX*time2 + initialX;
        distance1.x = [ProgramBrain round:distance1.x toDecimals:6];
        distance2.x = [ProgramBrain round:distance2.x toDecimals:6];
        distance1.y=desiredHeight;
        distance1.y=desiredHeight;
    }
    double (^average)(double, double) = ^(double first, double second) {
        return (first+second)/2;
    };
    double h=0;
    double k=0;
    double t=0;
    h=average(distance1.x, distance2.x);
    t=average(time1, time2);
    k=-gravity/2*square(t) + velocityY*t + initialY;
    
    //Y(x)=-gravity/2*(x-initialX)/velocityX + velocityY*(x-initialX)/velocityX + initialY
    
    self.outputs=[NSArray arrayWithObjects:[NSString stringWithFormat:@"%g", self.time1], [NSString stringWithFormat:@"%g", self.distance1], [NSString stringWithFormat:@"%g", self.time2], [NSString stringWithFormat:@"%g", self.distance2], [NSString stringWithFormat:@"%g", h], [NSString stringWithFormat:@"%g", k], [NSString stringWithFormat:@"%g", t], nil];
}

@synthesize inputTitles=_inputTitles, outputTitles=_outputTitles;
@synthesize inputs=_inputs;
- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [NSArray arrayWithObjects:@"V", @"θ", @"H₁", @"D₁", @"T₁", @"P₀", @"G", nil];
    }
    return _inputTitles;
}
- (NSArray *)inputs {
    if (!_inputs) {
        _inputs=[NSArray arrayWithObjects:@"", @"90°", @"0", @"", @"", @"(0,0)", @"32", nil];
    }
    return _inputs;
}
- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = [NSArray arrayWithObjects:@"Time", @"Location", @"Time", @"Location", @"H", @"K", @"Time", nil];
    }
    return _outputTitles;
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

@end