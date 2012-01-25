//
//  GraphView.h
//  Calculator
//
//  Created by Lee Danilek on 9/25/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <UIKit/UIKit.h>

@protocol GraphEquationsDelegate <NSObject>

- (double)function:(int)function forX:(double)x;
- (void)computeFunction:(int)function starting:(double)min ending:(double)max step:(double)xStep;
- (id)functionValues:(int)function;
- (void)functionIsMissing:(int)function xValue:(double)x;

@end

@interface GraphView : UIView {
    float _conversionFactorGraphUnitsXPerBoundUnit;
    float _conversionFactorBoundUnitsPerGraphUnitX;
    float _conversionFactorBoundUnitsPerGraphUnitY;
    float _conversionFactorGraphUnitsYPerBoundUnit;
}

- (void)zoom:(UIPinchGestureRecognizer *)pinch;

- (void)scroll:(UIPanGestureRecognizer *)pan;

@property (nonatomic) CGPoint graphOrigin;//in bounds point coordinates
@property (nonatomic) double scale;//scale of 1 means 10 graph coordinates high and wide for whole view. Scale decrease, capacity increase (scale of .5, 2 graph coordinates high and wide.
@property BOOL parametric;
@property BOOL polar;
@property (readonly) double yMax;
@property (readonly) double yMin;
@property (readonly) double xMax;
@property (readonly) double xMin;
@property (readonly) double xStep;
@property double tMin;
@property double tMax;
@property double tStep;
@property double thetaMin;
@property double thetaMax;
@property double thetaStep;

@property (assign) id <GraphEquationsDelegate> delegate;

@end
