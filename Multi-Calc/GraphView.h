//
//  GraphView.h
//  Calculator
//
//  Created by Lee Danilek on 9/25/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "MultiCalcProtocol.h"
#import "CalculatorBrain.h"
#import "Equation.h"

@interface GraphView : UIView { 
    float _conversionFactorGraphUnitsXPerBoundUnit;
    float _conversionFactorBoundUnitsPerGraphUnitX;
    float _conversionFactorBoundUnitsPerGraphUnitY;
    float _conversionFactorGraphUnitsYPerBoundUnit;
    
    //for zooming
    //float distanceX;
    //float distanceY;
}



@property (nonatomic) CGPoint tracePoint;//in bounds units, input from touch, changed from GraphViewController

@property (nonatomic) CGPoint pointToScaleAround;
- (void)recalcDrawingValues;
- (void)moveTranslation:(CGPoint)translation;
- (void)reloadEquations;
@property (strong, nonatomic, readonly) NSArray *equations;

@property (readonly) double yMax;
@property (readonly) double yMin;
@property (readonly) double xMax;
@property (readonly) double xMin;
@property (readonly) double xStep;
@property (readonly) double yStep;
@property double tMin;
@property double tMax;
@property double tStep;
@property double thetaMin;
@property double thetaMax;
@property double thetaStep;

@property (nonatomic) CGPoint graphOrigin;
@property (nonatomic) double xScale;//scale of 1 means 10 graph coordinates high and wide for whole view. Scale decrease, capacity increase (scale of .5, 2 graph coordinates high and wide.
- (BOOL)changedOrientation;
@property (nonatomic) double yScale;

@property (strong) id brain;

- (void)refresh;

@property (readonly, nonatomic) UIBezierPath *axes;
@property (strong, nonatomic) NSSet *fastGraphs;//uicolor key uibezierpath object
@property (strong, nonatomic) NSSet *slowGraphs;
@property (strong, nonatomic) UIBezierPath *grid;

@end
