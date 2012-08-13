//
//  GravityBrain.m
//  Calculator
//
//  Created by Lee Danilek on 9/3/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "GravityBrain.h"
#import "Equation.h"

@implementation GravityBrain

- (Equation *)equationGraph {
    double a = self.gravity/-2;
    double velocityX = cos(angle)*velocity;
    double bound = pow(5, -8);
    if (velocityX<bound&&velocityX>-1*bound) {
        velocityX=0;
    }
    double velocityY = sin(angle)*velocity;
    if (velocityY<bound&&velocityY>-1*bound) {
        velocityY=0;
    }
    double cX = self.initialX;
    double cY = self.initialY;
    Equation *equationForGraph = [[Equation alloc] initWithFunction:[NSString stringWithFormat:@"%g*t+%g",velocityX,cX] variable:@"t"];
    equationForGraph.type=EquationTypeParametric;
    equationForGraph.functionYString=[NSString stringWithFormat:@"%g*t^2+%g*t+%g",a,velocityY,cY];
    equationForGraph.minDomain=0;
    equationForGraph.maxDomain=self.time1;
    if (self.time1<self.time2) {
        equationForGraph.maxDomain=self.time2;
    }
    equationForGraph.domainIncrement=.01;
    equationForGraph.color=[UIColor redColor];
    return equationForGraph;
}

- (NSArray *)equationsForGraphing {
    [self compute];
    Equation *equationForDesired;
    if (self.desiredDistance) {
        equationForDesired=[[Equation alloc] initWithFunction:[NSString stringForDouble:self.desiredDistance] variable:@"t"];
        equationForDesired.functionYString=@"t";
        equationForDesired.minDomain=self.distance1.y.value-50;
        equationForDesired.maxDomain=self.distance1.y.value+50;
        equationForDesired.domainIncrement=2;
    } else if (!desiredTime) {//height
        equationForDesired=[[Equation alloc] initWithFunction:[NSString stringForDouble:self.desiredHeight] variable:@"x"];
        equationForDesired.domainIncrement=5;//3 pixels per graphed point
    }
    equationForDesired.color=[UIColor colorWithRed:0 green:0 blue:1 alpha:.7];
    if (equationForDesired) {
        return [NSArray arrayWithObjects:equationForDesired, [self equationGraph], nil];
    } else {
        return @[[self equationGraph]];
    }
}

@synthesize velocity, gravity, initialX, initialY, desiredHeight, desiredDistance, time1, time2, distance1, distance2;

- (void)compute
{
    self.velocity = [[self.inputs objectAtIndex:0] analyzeExpression].value;
    angle = [[self.inputs objectAtIndex:1] analyzeAngle].numberValue.value;
    self.desiredHeight = [[self.inputs objectAtIndex:2] analyzeExpression].value;
    self.desiredDistance = [[self.inputs objectAtIndex:3] analyzeExpression].value;
    desiredTime = [[self.inputs objectAtIndex:4] analyzeExpression].value;
    self.initialX = [[self.inputs objectAtIndex:5] analyzePoint].x.value;
    self.initialY = [[self.inputs objectAtIndex:5] analyzePoint].y.value;
    self.gravity = [[self.inputs objectAtIndex:6] analyzeExpression].value;
    
    self.distance1=[[NumberCoordinate alloc] initWithX:[NumberValue value:0] y:[NumberValue value:0] z:[NumberValue error:ERROR_BLANKINPUT]];
    self.distance2=[[NumberCoordinate alloc] initWithX:[NumberValue value:0] y:[NumberValue value:0] z:[NumberValue error:ERROR_BLANKINPUT]];
    
    if ((velocity==NIL_VALUE)||(angle==NIL_VALUE)||(desiredDistance==NIL_VALUE)||(desiredHeight==NIL_VALUE)||(gravity==NIL_VALUE)||(initialX==NIL_VALUE)||(initialY==NIL_VALUE)) {
        self.outputs=[NSArray arrayWithObjects:@"Bad", @"Input", @"Try", @"Again", @"", @"", @"", nil];
        return;
    }
    
    if (!gravity) {//if no gravity input, f/s^2
        if ([Setting valueForSettingTitle:@"Metric"]) {
            gravity=9.8;
        } else {
            gravity=32;
        }
    }
    if (!angle) {
        angle=[@"90°" analyzeAngle].numberValue.value;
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
        time2=time1;
        distance1.y.value=-gravity/2*square(time1) + velocityY*time1 + initialY;
        distance1.y.value=[ProgramBrain round:distance1.y.value toDecimals:6];
        distance1.x.value=desiredDistance;
        distance2=distance1;
    } else if (desiredTime) {
        distance1.x.value=velocityX*desiredTime+initialX;
        distance1.y.value=-gravity/2*(desiredTime*desiredTime) + velocityY*desiredTime + initialY;
        distance2=distance1;
        time1=desiredTime;
        time2=desiredTime;
    } else {
        //t=(velocityY - sqrt(velocityY²+2*gravity*(initialY-Y)))/gravity
        //t=(velocityY + sqrt(velocityY²+2*gravity*(initialY-Y)))/gravity
        time1=(velocityY - sqrt(square(velocityY) + 2*gravity*(initialY-desiredHeight)))/gravity;
        time2=(velocityY + sqrt(square(velocityY) + 2*gravity*(initialY-desiredHeight)))/gravity;
        distance1.x.value=velocityX*time1 + initialX;
        distance2.x.value=velocityX*time2 + initialX;
        //distance1.x.value = [ProgramBrain round:distance1.x.value toDecimals:6];
        //distance2.x.value = [ProgramBrain round:distance2.x.value toDecimals:6];
        BOOL(^insignificant)(double value) = ^(double value) {
            BOOL insignificantNumber=(value<.00001)&&(value>-.00001);
            return insignificantNumber;
        };
        if (insignificant(distance1.x.value)) {
            distance1.x=[NumberValue number:[NSDecimalNumber zero]];
        }
        if (insignificant(distance2.x.value)) {
            distance2.x=[NumberValue number:[NSDecimalNumber zero]];
        }
        distance1.y.value=desiredHeight;
        distance2.y.value=desiredHeight;
        distance1.y.error=nil;
        distance1.x.error=nil;
        distance2.y.error=nil;
        distance2.x.error=nil;
    }
    double (^average)(double, double) = ^(double first, double second) {
        return (first+second)/2;
    };
    double h=0;
    double k=0;
    double t=0;
    h=average(distance1.x.value, distance2.x.value);
    t=average(time1, time2);
    k=-gravity/2*square(t) + velocityY*t + initialY;
    
    //Y(x)=-gravity/2*(x-initialX)/velocityX + velocityY*(x-initialX)/velocityX + initialY
    
    self.outputs=[NSArray arrayWithObjects:[NSString displayOfDouble:self.time1], self.distance1.display, [NSString displayOfDouble:self.time2], self.distance2.display, [NSString stringWithFormat:@"(%g, %g)", h,k], [NSString displayOfDouble:t], nil];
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
        NSString *gravityDefault = @"32";
        if ([Setting valueForSettingTitle:@"Metric"]) {
            gravityDefault=@"9.8";
        }
        _inputs=[NSArray arrayWithObjects:@"", @"90°", @"0", @"", @"", @"(0,0)", gravityDefault, nil];
    }
    return _inputs;
}
- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = [NSArray arrayWithObjects:@"Time", @"Location", @"Time", @"Location", @"Vertex", @"Time", nil];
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
        formula = @"Input:<ul><li>Initial speed</li><li>Angle from ground</li><li>Desired Height OR Desired Distance OR Desired time</li><li>Initial Position (x,y)</li><li> Gravity.</li></ul>Outputs:<ul><li>Time and location of 2 possible points</li><li>Vertex (time and place (h,k)) of fall</li></ul><p>Gravity will be 32 or 9.8 (for Earth) depending on Metric setting</p><p>This program is to find the location of an object in freefall in a two-dimenstional plane.</p>";
    }
    return formula;
}

@end