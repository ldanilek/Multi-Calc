//
//  CosinesBrain.h
//  Programs
//
//  Created by Lee Danilek on 8/2/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ProgramBrain.h"

@interface CosinesBrain : ProgramBrain {
    double a2;
    double angleA2;
    double b2;
    double angleB2;
    double c2;
    double angleC2;
    NumberValue *anumber;
    NumberAngle *angleAnumber;
    NumberValue *bnumber;
    NumberAngle *angleBnumber;
    NumberValue *cnumber;
    NumberAngle *angleCnumber;
    int possibleTriangles;
}

@property double a;
@property double b;
@property double c;
@property double angleA;
@property double angleB;
@property double angleC;
@property double area;

@end
