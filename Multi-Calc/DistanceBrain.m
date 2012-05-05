//
//  DistanceBrain.m
//  Programs
//
//  Created by Lee Danilek on 8/10/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "DistanceBrain.h"

#import "Equation.h"

@implementation DistanceBrain

- (NSArray *)equationsForGraphing {
    Cartesian(^cartesianFromThreeD)(ThreeD) = ^(ThreeD coord) {
        Cartesian cartesian;
        cartesian.x=coord.x.value;
        cartesian.y=coord.y.value;
        return cartesian;
    };
    Equation *equation = [Equation lineFromPointA:cartesianFromThreeD(self.point1) toPointB:cartesianFromThreeD(self.point2)];
    equation.color=[UIColor brownColor];
    return [NSArray arrayWithObject:equation];
}

@synthesize formula, name;

- (NSString *)name
{
    if (!name){
        name = @"Distance";
    }
    return name;
}

- (NSString *)formula
{
    if (!formula){
        formula = @"D is Distance between A and B, where A and B are points in 1, 2, or 3 dimensions. Represent points like x or (x,y) or (x,y,z). M is midpoint between A and B. D=sqrt((x1-x0)^2+(y1-y0)^2); M=((x1+x0)/2, (y1-y0)/2).";
    }
    return formula;
}

@synthesize point1, point2, d;

- (void)compute
{
    self.point1 = [[self.inputs objectAtIndex:0] analyzePoint];
    self.point2 = [[self.inputs objectAtIndex:1] analyzePoint];
    if ((!GoodCoordinate(self.point1))||(!GoodCoordinate(self.point2))) {
        self.outputs=[NSArray arrayWithObject:@"Bad Input"];
        return;
    }
    
    NumberValue(^square)(NumberValue) = ^(NumberValue toSquare) {
        return Multiply(toSquare, toSquare);
    };
    NumberValue(^average)(NumberValue, NumberValue) = ^(NumberValue first, NumberValue second) {
        return Divide(Add(first,second),value(2));
    };
    
    NumberValue zChangeSquared = square(Subtract(point2.z,point1.z));
    NumberValue xChangeSquared = square(Subtract(point2.x,point1.x));
    NumberValue yChangeSquared = square(Subtract(point2.y,point1.y));
    NumberValue distance = value(sqrt(Add(Add(xChangeSquared,yChangeSquared),zChangeSquared).value));
    self.d=distance;
    
    NumberValue averageX=average(point1.x,point2.x);
    NumberValue averageY=average(point1.y,point2.y);
    NumberValue averageZ=average(point1.z,point2.z);
    ThreeD midpoint = ThreeDCoordinate(averageX, averageY, averageZ);
    NSString *midpointOfSegment=[NSString displayOfCoordinate:midpoint];
    self.outputs=[NSArray arrayWithObjects:[NSString displayOfValue:self.d], midpointOfSegment, nil];
}

@synthesize inputTitles=_inputTitles, outputTitles=_outputTitles;

- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [NSArray arrayWithObjects:@"A", @"B", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = [NSArray arrayWithObjects:@"d",@"M", nil];
    }
    return _outputTitles;
}


@end
