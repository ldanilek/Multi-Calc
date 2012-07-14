//
//  AxesView.h
//  Multi-Calc
//
//  Created by Lee Danilek on 6/15/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "GraphView.h"

@interface AxesView : UIView//the purpose of this class is to draw axes on screen and coordinate graph movement and respond to touches
{
    float _conversionFactorGraphUnitsXPerBoundUnit;
    float _conversionFactorBoundUnitsPerGraphUnitX;
    float _conversionFactorBoundUnitsPerGraphUnitY;
    float _conversionFactorGraphUnitsYPerBoundUnit;
    CGPoint pointToScaleAround;
}
- (void)recalcDrawingValues;

- (void)refresh;

- (BOOL)changedOrientation;

- (IBAction)zoom:(UIPinchGestureRecognizer *)pinch;
- (IBAction)scroll:(UIPanGestureRecognizer *)pan;
- (IBAction)doubleTap:(UITapGestureRecognizer *)tap;

@property (weak)IBOutlet GraphView *graph;
@property (weak)IBOutlet GraphView *functionGraph;

@property (nonatomic) CGPoint graphOrigin;//in bounds point coordinates
//@property (nonatomic) double xScale;
@property (nonatomic) double xScale;//scale of 1 means 10 graph coordinates high and wide for whole view. Scale decrease, capacity increase (scale of .5, 2 graph coordinates high and wide.
@property (nonatomic) double yScale;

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

- (void)setBrain:(id)brain;

@end
