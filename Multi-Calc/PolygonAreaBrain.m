//
//  PolygonAreaBrain.m
//  Multi-Calc
//
//  Created by Lee Danilek on 2/5/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import "PolygonAreaBrain.h"

@implementation PolygonAreaBrain


@synthesize inputs=_inputs;
@synthesize outputs=_outputs;

- (NSString *)pointForString:(NSString *)point {
    NumberValue x=[ProgramBrain analyzeCoordinateX:point delegate:self.delegate];
    NumberValue y=[ProgramBrain analyzeCoordinateY:point delegate:self.delegate];
    if ([point isEqualToString:@""]) {
        return nil;
    }
    return [NSString stringWithFormat:@"%g,%g",x.value,y.value];
}

- (void)compute
{
    points=[[NSMutableArray alloc] initWithCapacity:20];
    perimeter=value(0);
    area=value(0);
    for (NSString *input in self.inputs) {
        NSString *point = [self pointForString:input];
        if (point)[points addObject:point];
    }
    //add programming stuff
    double (^determinant)(Matrix22) = ^(Matrix22 matrix) {
        return (matrix.topLeft*matrix.bottomRight-matrix.topRight*matrix.bottomLeft);
    };
    Matrix22(^matrixFromPoints)(CGPoint, CGPoint) = ^(CGPoint first, CGPoint second) {
        Matrix22 matrix;
        matrix.topLeft=first.x;
        matrix.topRight=first.y;
        matrix.bottomLeft=second.x;
        matrix.bottomRight=second.y;
        return matrix;
    };
    CGPoint(^pointForString)(NSString *) = ^(NSString *string) {
        return CGPointMake([[[string componentsSeparatedByString:@","] objectAtIndex:0] doubleValue], [[[string componentsSeparatedByString:@","] lastObject] doubleValue]);
    };
    double (^square)(double) = ^(double tosquare) {
        return tosquare*tosquare;
    };
    double (^distance)(CGPoint, CGPoint) = ^(CGPoint first, CGPoint second) {
        double xdifference = first.x-second.x;
        double ydifference = first.y-second.y;
        double undersqrt = square(xdifference)+square(ydifference);
        return sqrt(undersqrt);
    };
    
    for (int n=0; n<points.count; n++) {
        CGPoint firstPoint = pointForString([points objectAtIndex:n]);
        CGPoint secondPoint;
        if (n==points.count-1) {
            secondPoint=pointForString([points objectAtIndex:0]);
        } else {
            secondPoint=pointForString([points objectAtIndex:n+1]);
        }
        perimeter.value+= distance(firstPoint, secondPoint);
        area.value+=determinant(matrixFromPoints(firstPoint, secondPoint));
    }
    area=Divide(area, value(2));
    if (area.value<0) {
        area=Multiply(value(-1), area);
    }
    
    [_outputs replaceObjectAtIndex:0 withObject:[self.class displayForValue:area delegate:self.delegate]];
    [_outputs replaceObjectAtIndex:1 withObject:[self.class displayForValue:perimeter delegate:self.delegate]];
}


- (NSArray *)inputs
{
    if (!_inputs){
        _inputs = [[NSMutableArray alloc] initWithObjects:@"P", @"P", @"P", @"P", @"P", @"P",@"P", @"P",@"P", @"P",@"P", @"P",@"P", @"P",@"P", @"P",@"P", @"P",@"P", @"P", nil];
    }
    return _inputs;
}

- (NSArray *)outputs
{
    if (!_outputs){
        _outputs = [[NSMutableArray alloc] initWithObjects:@"A", @"P", nil];
    }
    return _outputs;
}

@synthesize onlyOneInput;

- (BOOL)onlyOneInput {
    return NO;
}

@synthesize formula=_formula;
@synthesize name=_name;

- (void)setOutputsToNil
{
    for (int n=0; n<self.outputs.count; n++) {
        [_outputs replaceObjectAtIndex:n withObject:[NSNumber numberWithDouble:NIL_VALUE]];
    }
}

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
