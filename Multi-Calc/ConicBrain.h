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

@property (strong) NumberValue *A;//Ax^2+Bxy+Cy^2+Dx+Ey+F
@property (strong) NumberValue *B;
@property (strong) NumberValue *C;
@property (strong) NumberValue *D;
@property (strong) NumberValue *E;
@property (strong) NumberValue *F;
@property ConicType conicType;
@property (strong) NumberCoordinate *center;
@property (strong) NumberCoordinate * vertex1;
@property (strong) NumberCoordinate * vertex2;
@property (strong) NumberCoordinate * coVertex1;
@property (strong) NumberCoordinate * coVertex2;
@property (strong) NumberCoordinate * focus1;
@property (strong) NumberCoordinate * focus2;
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
