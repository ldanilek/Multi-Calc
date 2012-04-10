//
//  ConicBrain.h
//  Multi-Calc
//
//  Created by Lee Danilek on 4/4/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "ProgramBrain.h"
#import "Equation.h"

typedef enum {
    ConicEllipse,
    ConicHyperbola,
    ConicParabola,
    ConicLine,
    ConicPoint,
    ConicNone
} ConicType;

typedef enum {
    OrientationLeftRight,
    OrientationUpDown,
    OrientationSkew
} Orientation;

@interface ConicBrain : ProgramBrain

@property NumberValue A;//Ax^2+Bxy+Cy^2+Dx+Ey+F
@property NumberValue B;
@property NumberValue C;
@property NumberValue D;
@property NumberValue E;
@property NumberValue F;
@property ConicType conicType;
@property ThreeD center;
@property ThreeD vertex1;
@property ThreeD vertex2;
@property ThreeD coVertex1;
@property ThreeD coVertex2;
@property ThreeD focus1;
@property ThreeD focus2;
@property (nonatomic, strong) Equation *directrix;
@property Orientation orientation;
@property double distanceToVertex;//a
@property double distanceToCovertex;//b
@property double distanceToFocus;//c
@property BOOL typeGiven;
@property double eccentricity;
@property (nonatomic, strong) Equation *asymptote1;
@property (nonatomic, strong) Equation *asymptote2;
@property (nonatomic) double slope;//slope of asymptote

@end
