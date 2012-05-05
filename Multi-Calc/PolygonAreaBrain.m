//
//  PolygonAreaBrain.m
//  Multi-Calc
//
//  Created by Lee Danilek on 2/5/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import "PolygonAreaBrain.h"
#import "Equation.h"

@implementation PolygonAreaBrain

@synthesize points=_points;

@synthesize equationsForGraphing=_equationsForGraphing;

- (NSMutableArray *)equationsForGraphing {
    if (!_equationsForGraphing) {
        _equationsForGraphing=[[NSMutableArray alloc] initWithCapacity:self.possiblePoints];
    }
    return _equationsForGraphing;
}

@synthesize possiblePoints=_possiblePoints;

- (unsigned int)possiblePoints {
    if (!_possiblePoints) {
        _possiblePoints=20;
    }
    return _possiblePoints;
}

- (void)compute
{
    self.equationsForGraphing=nil;
    self.points=[[NSMutableArray alloc] initWithCapacity:self.possiblePoints];
    for (int n=0; n<self.inputs.count; n++) {
        NSString *input = [self.inputs objectAtIndex:n];
        if (input.length) [self.points addObject:input];
    }
    perimeter=value(0);
    area=value(0);
    //add programming stuff
    double (^determinant)(Matrix22) = ^(Matrix22 matrix) {
        return (matrix.topLeft*matrix.bottomRight-matrix.topRight*matrix.bottomLeft);
    };
    Matrix22(^matrixFromPoints)(Cartesian, Cartesian) = ^(Cartesian first, Cartesian second) {
        Matrix22 matrix;
        matrix.topLeft=first.x;
        matrix.topRight=first.y;
        matrix.bottomLeft=second.x;
        matrix.bottomRight=second.y;
        return matrix;
    };
    double (^square)(double) = ^(double tosquare) {
        return tosquare*tosquare;
    };
    double (^distance)(Cartesian, Cartesian) = ^(Cartesian first, Cartesian second) {
        double xdifference = first.x-second.x;
        double ydifference = first.y-second.y;
        double undersqrt = square(xdifference)+square(ydifference);
        return sqrt(undersqrt);
    };
    Cartesian(^pointFromThreeD)(ThreeD) = ^(ThreeD point) {
        Cartesian cartesian;
        cartesian.x=point.x.value;
        cartesian.y=point.y.value;
        return cartesian;
    };
    
    for (int n=0; n<self.points.count; n++) {
        Cartesian firstPoint = pointFromThreeD([[self.points objectAtIndex:n] analyzePoint]);
        Cartesian secondPoint;
        if (n==self.points.count-1) {
            secondPoint=pointFromThreeD([[self.points objectAtIndex:0] analyzePoint]);
        } else {
            secondPoint=pointFromThreeD([[self.points objectAtIndex:n+1] analyzePoint]);
        }
        Equation *equationBetweenFirstAndSecond = [Equation lineFromPointA:firstPoint toPointB:secondPoint];
        equationBetweenFirstAndSecond.color=[UIColor orangeColor];
        [self.equationsForGraphing addObject:equationBetweenFirstAndSecond];
        perimeter.value+= distance(firstPoint, secondPoint);
        area.value+=determinant(matrixFromPoints(firstPoint, secondPoint));
    }
    area=Divide(area, value(2));
    if (area.value<0) {
        area=Multiply(value(-1), area);
    }
    
    self.outputs=[NSArray arrayWithObjects:[NSString displayOfValue:area], [NSString displayOfValue:perimeter], nil];
}

@synthesize inputTitles=_inputTitles;
@synthesize outputTitles=_outputTitles;

- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [[NSMutableArray alloc] initWithObjects:@"P", @"P", @"P", @"P", @"P", @"P",@"P", @"P",@"P", @"P",@"P", @"P",@"P", @"P",@"P", @"P",@"P", @"P",@"P", @"P", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = [[NSMutableArray alloc] initWithObjects:@"A", @"P", nil];
    }
    return _outputTitles;
}

@synthesize onlyOneInput;

- (BOOL)onlyOneInput {
    return NO;
}

@synthesize formula=_formula;
@synthesize name=_name;

- (NSString *)name
{
    if (!_name){
        _name = @"Polygon Area";
    }
    return _name;
}

- (NSString *)formula
{
    if (!_formula){
        _formula = @"Area and perimeter of polygon given 2D coordinates of vertices in order.";
    }
    return _formula;
}


@end
