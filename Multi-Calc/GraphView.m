//
//  GraphView.m
//  Calculator
//
//  Created by Lee Danilek on 9/25/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "GraphView.h"
#import "ProgramBrain.h"
//!experimenting not in scrollview, loading all pixel values

@interface GraphView()

- (void)recalcDrawingValues;

@end

@implementation GraphView

@synthesize loadXStep=_loadXStep;
@synthesize loadXMax=_loadXMax;
@synthesize loadXMin =_loadXMin;

@synthesize xMin=_xMin;//in graph units
@synthesize xMax=_xMax;
@synthesize yMax=_yMax;
@synthesize yMin=_yMin;
@synthesize xStep=_xStep;
@synthesize preloadFunction=_preloadFunction;

@synthesize graphOrigin=_graphOrigin;
@synthesize scale=_scale;

- (double)easyCalculationXMoveFromRawXMove:(double)translationX
{
    double xStepInBoundCoords = 1/self.contentScaleFactor;
    double multipleOfXStep = translationX/xStepInBoundCoords;
    double rounded = floor(multipleOfXStep);
    return rounded*xStepInBoundCoords;
}

- (double)easyCalculationScaleFromRawZoom:(double)scale {
    return scale;
}

- (void)scroll:(UIPanGestureRecognizer *)pan
{
    if ((pan.state==UIGestureRecognizerStateChanged)||(pan.state==UIGestureRecognizerStateEnded)) {
        CGPoint translation = [pan translationInView:self];
        self.graphOrigin=CGPointMake([self easyCalculationXMoveFromRawXMove:self.graphOrigin.x+translation.x], self.graphOrigin.y+translation.y);
        [pan setTranslation:CGPointZero inView:self];
    }
}

- (void)zoom:(UIPinchGestureRecognizer *)pinch
{
    if ((pinch.state==UIGestureRecognizerStateChanged)||(pinch.state==UIGestureRecognizerStateEnded)) {
         pointToScaleAround=[pinch locationInView:self];
         float scale = [self easyCalculationScaleFromRawZoom:pinch.scale];
         self.scale*=scale;
         pinch.scale=1;
     }
}



- (void)scaleXAroundPointToScale:(double)scale {
    float difference = _graphOrigin.x - pointToScaleAround.x;
    float timesScale = difference*(scale/_scale);
    float newX = pointToScaleAround.x + timesScale;
    _graphOrigin.x = newX;
}

- (void)scaleYAroundPointToScale:(double)scale {
    float difference = _graphOrigin.y - pointToScaleAround.y;
    float timesScale = difference*(scale/_scale);
    float newY = pointToScaleAround.y + timesScale;
    _graphOrigin.y = newY;
}

- (void)setScale:(double)scale
{
    if (scale==0) {
        scale=1;
    }
    if (scale!=_scale) {
        [self scaleXAroundPointToScale:scale];
        [self scaleYAroundPointToScale:scale];
        _scale=scale;
        [self recalcDrawingValues];
        [self setNeedsDisplay];
    }
}


- (void)setGraphOrigin:(CGPoint)graphOrigin
{
    if ((graphOrigin.x!=_graphOrigin.x)||(graphOrigin.y!=_graphOrigin.y)) {
        _graphOrigin=graphOrigin;
        [self recalcDrawingValues];
        [self setNeedsDisplay];
    }
}

- (id)initWithCoder:(NSCoder *)aDecoder {
    self = [super initWithCoder:aDecoder];
    _scale=.543212345;
    _graphOrigin=CGPointMake(self.bounds.size.width/2, self.bounds.size.height/2);
    [self recalcDrawingValues];
    return self;
}




@synthesize tMax=_tMax, tMin=_tMin, tStep=_tStep;

@synthesize thetaMax=_thetaMax, thetaMin=_thetaMin, thetaStep=_thetaStep;


@synthesize delegate=_delegate;
@synthesize polar=_polar;

- (id)initWithFrame:(CGRect)frame///Not Called!
{
    self = [super initWithFrame:frame];
    if (self) {
        // Initialization code
        
    }
    return self;
}



- (void)recalcDrawingValues{
    _conversionFactorGraphUnitsXPerBoundUnit= (10/_scale) / self.bounds.size.width;
    _conversionFactorGraphUnitsYPerBoundUnit= (10/_scale) / self.bounds.size.height;
    _conversionFactorBoundUnitsPerGraphUnitX = self.bounds.size.width/(10/_scale);
    _conversionFactorBoundUnitsPerGraphUnitY = self.bounds.size.height/(10/_scale);
    
    float originXDistance = _graphOrigin.x;
    _xMin= -1*originXDistance*_conversionFactorGraphUnitsXPerBoundUnit;
    
    float originXDistanceFromMaxBounds = self.bounds.size.width-originXDistance;
    _xMax= originXDistanceFromMaxBounds*_conversionFactorGraphUnitsXPerBoundUnit;
    
    float originYDistanceFromMinBounds=_graphOrigin.y;
    _yMax=originYDistanceFromMinBounds*_conversionFactorGraphUnitsYPerBoundUnit;
    
    float originYDistanceFromMaxBounds= self.bounds.size.height-originYDistanceFromMinBounds;
    _yMin=-1*originYDistanceFromMaxBounds*_conversionFactorGraphUnitsYPerBoundUnit;
    
    _xStep=(1/self.contentScaleFactor)*_conversionFactorGraphUnitsXPerBoundUnit;
}


- (float)graphXFromXInBounds:(float)boundsX {//given origin and scale and boundsX in points
    //float scaleFactor = self.contentScaleFactor;
    float graphUnitsToXMin = boundsX*_conversionFactorGraphUnitsXPerBoundUnit;
    float graphUnitsX = graphUnitsToXMin + _xMin;
    return graphUnitsX;
    //if scale is 1, returns 10/self.bounds.size.width
}

- (float)graphYFromYInBounds:(float)boundsY {
    float graphUnitsToYMax = boundsY*_conversionFactorGraphUnitsYPerBoundUnit;
    float graphUnitsY = _yMax-graphUnitsToYMax;
    return graphUnitsY;
}

- (float)xInBoundsFromGraphX:(float)graphX
{
    float graphXFromMinGraphX = graphX - _xMin;
    return _conversionFactorBoundUnitsPerGraphUnitX*graphXFromMinGraphX;
}

- (float)yInBoundsFromGraphY:(float)graphY
{
    float graphYFromMaxGraphY = _yMax - graphY;
    return _conversionFactorBoundUnitsPerGraphUnitY*graphYFromMaxGraphY;
}

- (void)drawAxesInContext:(CGContextRef)context
{
    UIGraphicsPushContext(context);
    CGContextBeginPath(context);
    
    
    CGContextMoveToPoint(context, [self xInBoundsFromGraphX:_xMin], [self yInBoundsFromGraphY:0]);
    CGContextAddLineToPoint(context, [self xInBoundsFromGraphX:_xMax], [self yInBoundsFromGraphY:0]);
    CGContextMoveToPoint(context, [self xInBoundsFromGraphX:0], [self yInBoundsFromGraphY:_yMin]);
    CGContextAddLineToPoint(context, [self xInBoundsFromGraphX:0], [self yInBoundsFromGraphY:_yMax]);
    if ([_delegate.delegate valueForSettingTitle:@"Tick Marks"]) {
        double yincrement = [_delegate.delegate valueForSettingTitle:@"Y Tick Mark Increments"];
        double xincrement = [_delegate.delegate valueForSettingTitle:@"X Tick Mark Increments"];
        double tickPixels = [_delegate.delegate valueForSettingTitle:@"Line Thickness"]*1.5;
        NSMutableArray *yTicks = [NSMutableArray arrayWithObjects:[NSNumber numberWithDouble:0], nil];
        for (double n=yincrement; n<=self.yMax; n+=yincrement) {
            [yTicks addObject:[NSNumber numberWithDouble:n]];
        }
        for (double n=-1*yincrement; n>=self.yMin; n-=yincrement) {
            [yTicks addObject:[NSNumber numberWithDouble:n]];
        }
        for (NSNumber *number in yTicks) {
            CGContextMoveToPoint(context, [self xInBoundsFromGraphX:0]-tickPixels, [self yInBoundsFromGraphY:[number doubleValue]]);
            CGContextAddLineToPoint(context, [self xInBoundsFromGraphX:0]+tickPixels, [self yInBoundsFromGraphY:[number doubleValue]]);
        }
        
        NSMutableArray *xTicks = [NSMutableArray arrayWithObjects:[NSNumber numberWithDouble:0], nil];
        for (double n=xincrement; n<=self.xMax; n+=xincrement) {
            [xTicks addObject:[NSNumber numberWithDouble:n]];
        }
        for (double n=-1*xincrement; n>=self.xMin; n-=xincrement) {
            [xTicks addObject:[NSNumber numberWithDouble:n]];
        }
        for (NSNumber *number in xTicks) {
            CGContextMoveToPoint(context, [self xInBoundsFromGraphX:[number doubleValue]], [self yInBoundsFromGraphY:0]-tickPixels);
            CGContextAddLineToPoint(context, [self xInBoundsFromGraphX:[number doubleValue]], [self yInBoundsFromGraphY:0]+tickPixels);
        }
    }
    
    CGContextStrokePath(context);
    UIGraphicsPopContext();
}

@synthesize parametric=_parametric;

- (void)drawPolar:(int)polar inContext:(CGContextRef)context {
    UIGraphicsPushContext(context);
    CGContextBeginPath(context);
    
    NSArray *rvalues=[self.delegate functionValues:polar];
    NSMutableArray *thetaValues = [NSMutableArray array];
    double n=self.thetaMin;
    for (int anumber=0; anumber<rvalues.count; anumber++) {
        NSNumber *nNumber = [NSNumber numberWithDouble:n];
        [thetaValues addObject:nNumber];
        //double testN = [[thetaValues objectAtIndex:anumber] doubleValue];
        n+=_thetaStep;
    }
    NSMutableArray *xValues = [NSMutableArray array];
    NSMutableArray *yValues = [NSMutableArray array];
    for (int index=0; index<rvalues.count; index++) {
        NSNumber *rnumber = [rvalues objectAtIndex:index];
        NSNumber *thetanumber = [thetaValues objectAtIndex:index];
        Polar polarCoordinate;
        polarCoordinate.theta=[thetanumber doubleValue];
        polarCoordinate.r=[rnumber doubleValue];
        NSLog(@"Polar Coordinate (%g, %g)", polarCoordinate.theta, polarCoordinate.r);
        Cartesian cartesianCoordinate = [ProgramBrain cartesianCoordinateFromPolarCoordinate:polarCoordinate];
        [xValues addObject:[NSNumber numberWithDouble:cartesianCoordinate.x]];
        [yValues addObject:[NSNumber numberWithDouble:cartesianCoordinate.y]];
    }
    if (xValues.count&&yValues.count) {
        double xValue = [[xValues objectAtIndex:0] doubleValue];
        double yValue = [[yValues objectAtIndex:0] doubleValue];
        CGContextMoveToPoint(context, [self xInBoundsFromGraphX:xValue], [self yInBoundsFromGraphY:yValue]);
        int index = 0;
        //maxIndex = (xMax-xMin)/xStep;
        for (NSNumber *numberXValue in xValues) {
            double previousYValue=yValue;
            double previousXValue=xValue;
            yValue=[[yValues objectAtIndex:index] doubleValue];
            xValue=[numberXValue doubleValue];
            float toMoveToX = [self xInBoundsFromGraphX:xValue];
            float toMoveToY = [self yInBoundsFromGraphY:yValue];
            if ((previousYValue != NIL_VALUE) && (yValue != NIL_VALUE) && (previousXValue!=NIL_VALUE)&&(xValue!=NIL_VALUE)){
                BOOL shouldY = ((_yMin<yValue)&&(yValue<_yMax))||((_yMin<previousYValue)&&(previousYValue<_yMax));
                BOOL shouldX = ((_xMin<xValue)&&(xValue<_xMax))||((_xMin<previousXValue)&&(previousXValue<_xMax));
                if (shouldX&&shouldY) {
                    CGContextAddLineToPoint(context, toMoveToX, toMoveToY);
                    //NSLog(@"Plot (%g, %g)", xValue, yValue);
                }
                else {
                    CGContextMoveToPoint(context, toMoveToX, toMoveToY);
                }
            } else {
                CGContextMoveToPoint(context, toMoveToX, toMoveToY);
            }
            index++;
        }
    }
    
    CGContextStrokePath(context);
    UIGraphicsPopContext();
}

- (void)drawParametric:(int)parametric inContext:(CGContextRef)context {
    UIGraphicsPushContext(context);
    CGContextBeginPath(context);
    
    NSArray *xvalues=[self.delegate functionValues:parametric];
    NSArray *yvalues=[self.delegate functionValues:parametric+1];
    if (xvalues.count&&yvalues.count) {
        double xValue = [[xvalues objectAtIndex:0] doubleValue];
        double yValue = [[yvalues objectAtIndex:0] doubleValue];
        CGContextMoveToPoint(context, [self xInBoundsFromGraphX:xValue], [self yInBoundsFromGraphY:yValue]);
        int index = 0;
        //maxIndex = (xMax-xMin)/xStep;
        for (NSNumber *numberXValue in xvalues) {
            double previousYValue=yValue;
            double previousXValue=xValue;
            yValue=[[yvalues objectAtIndex:index] doubleValue];
            xValue=[numberXValue doubleValue];
            float toMoveToX = [self xInBoundsFromGraphX:xValue];
            float toMoveToY = [self yInBoundsFromGraphY:yValue];
            if ((previousYValue != NIL_VALUE) && (yValue != NIL_VALUE) && (previousXValue!=NIL_VALUE)&&(xValue!=NIL_VALUE)){
                BOOL shouldY = ((_yMin<yValue)&&(yValue<_yMax))||((_yMin<previousYValue)&&(previousYValue<_yMax));
                BOOL shouldX = ((_xMin<xValue)&&(xValue<_xMax))||((_xMin<previousXValue)&&(previousXValue<_xMax));
                if (shouldX&&shouldY) {
                    CGContextAddLineToPoint(context, toMoveToX, toMoveToY);
                    //NSLog(@"Plot (%g, %g)", xValue, yValue);
                }
                else {
                    CGContextMoveToPoint(context, toMoveToX, toMoveToY);
                }
            } else {
                CGContextMoveToPoint(context, toMoveToX, toMoveToY);
            }
            index++;
        }
    }
    
    CGContextStrokePath(context);
    UIGraphicsPopContext();
}

- (void)drawPreloadedFunction:(int)function inContext:(CGContextRef)context {
    UIGraphicsPushContext(context);
    CGContextBeginPath(context);
    
    BOOL(^shouldDraw)(double, double) = ^(double y, double previousY) {
        BOOL notNil = (previousY !=NIL_VALUE)&&(y != NIL_VALUE);//draw is yes if not nil
        BOOL yInBounds=(_yMin<y)&&(y<_yMax);
        BOOL previousInBounds=(_yMin<previousY)&&(previousY<_yMax);
        BOOL partInBounds = yInBounds||previousInBounds;
        BOOL draw = notNil&&partInBounds;
        return draw;
    };
    
    NSDictionary *values = [self.delegate functionValues:function];
    if (values.count) {
        double y = 0;
        CGContextMoveToPoint(context, [self xInBoundsFromGraphX:_loadXMin], [self yInBoundsFromGraphY:[[values objectForKey:[NSNumber numberWithDouble:_loadXMin]] doubleValue]]);
        for (double x=_loadXMin; x<=_loadXMax; x+=_loadXStep) {
            double previousY = y;
            NSNumber *xNumber = [NSNumber numberWithDouble:x];
            y = [[values objectForKey:xNumber] doubleValue];
            double boundsX = [self xInBoundsFromGraphX:x];
            double boundsY = [self yInBoundsFromGraphY:y];
            if (shouldDraw(y, previousY)) {
                CGContextAddLineToPoint(context, boundsX, boundsY);
            } else {
                CGContextMoveToPoint(context, boundsX, boundsY);
            }
        }
    }
    
    CGContextStrokePath(context);
    UIGraphicsPopContext();
}

- (void)drawFunction:(int)function inContext:(CGContextRef)context//only called for polar and function
{
    if (_polar) {
        [self drawPolar:function inContext:context];
        return;
    }
    if (_preloadFunction) {
        [self drawPreloadedFunction:function inContext:context];
        return;
    }
    
    UIGraphicsPushContext(context);
    CGContextBeginPath(context);
    
    double yValue = 0;
    CGContextMoveToPoint(context, [self xInBoundsFromGraphX:_xMin], [self yInBoundsFromGraphY:yValue]);
    for (double x=_xMin; x<=(_xMax+_xStep); x+=_xStep) {
        double previousYValue=yValue;
        yValue=[_delegate function:function forX:x];//[yValueNumber doubleValue];
        if ((previousYValue != NIL_VALUE) && (yValue != NIL_VALUE)){
            CGContextAddLineToPoint(context, [self xInBoundsFromGraphX:x],[self yInBoundsFromGraphY:yValue]);
        } else {
            CGContextMoveToPoint(context, [self xInBoundsFromGraphX:x], [self yInBoundsFromGraphY:yValue]);
        }
    }
    
    CGContextStrokePath(context);
    UIGraphicsPopContext();
}



// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect
{
    if (_scale==.543212345||!_scale) {
        _scale=[self.delegate.delegate valueForSettingTitle:@"Scale"];
        [self recalcDrawingValues];
    }
    CGContextRef context = UIGraphicsGetCurrentContext();
    double width = [_delegate.delegate valueForSettingTitle:@"Line Thickness"];
    CGContextSetLineWidth(context, width);
    [[UIColor blackColor] setStroke];
    if ([_delegate.delegate valueForSettingTitle:@"Axes"]==YES) [self drawAxesInContext:context];
    
    if (!self.parametric) {
        [[UIColor blueColor] setStroke];
        if (self.xStep) [self drawFunction:1 inContext:context];
        [[UIColor redColor] setStroke];
        if (_xStep) [self drawFunction:2 inContext:context];
        [[UIColor brownColor] setStroke];
        if (_xStep) [self drawFunction:3 inContext:context];
        [[UIColor orangeColor] setStroke];
        if (_xStep) [self drawFunction:4 inContext:context];
        [[UIColor purpleColor] setStroke];
        if (_xStep) [self drawFunction:5 inContext:context];
    } else {
        [[UIColor blueColor] setStroke];
        if (self.tStep) [self drawParametric:1 inContext:context];
        [[UIColor redColor] setStroke];
        if (self.tStep) [self drawParametric:3 inContext:context];
    }
        
    // Drawing code
}


@end


/*
 - (void)drawFunction:(int)function inContext:(CGContextRef)context
 {
 //[self.delegate computeFunction:function starting:xMin ending:xMax step:xStep];
 if (_parametric) {
 [self drawParametric:function inContext:context];
 return;
 }
 if (_polar) {
 [self drawPolar:function inContext:context];
 return;
 }
 
 //BOOL functionBOOL = !self.parametric&&!self.polar;
 UIGraphicsPushContext(context);
 CGContextBeginPath(context);
 
 //NSMutableDictionary *values=[self.delegate functionValues:function];
 //if (values.count) {
 double yValue = 0;//[[values objectForKey:[NSNumber numberWithDouble:_xMin]] doubleValue];
 CGContextMoveToPoint(context, [self xInBoundsFromGraphX:_xMin], [self yInBoundsFromGraphY:yValue]);
 for (double x=_xMin; x<=(_xMax+_xStep); x+=_xStep) {
 double previousYValue=yValue;
 //NSNumber *yValueNumber =[values objectForKey:[NSNumber numberWithDouble:x]];
 //while (!yValueNumber) {
 //    [self.delegate functionIsMissing:(int)function xValue:(double)x];
 //    yValueNumber = [values objectForKey:[NSNumber numberWithDouble:x]];
 //}
 yValue=[_delegate function:function forX:x];//[yValueNumber doubleValue];
 if ((previousYValue != NIL_VALUE) && (yValue != NIL_VALUE)){
 float toMoveTo = [self yInBoundsFromGraphY:yValue];
 //if (((_yMin<yValue)&&(yValue<_yMax))||((_yMin<previousYValue)&&(previousYValue<_yMax))) {
 CGContextAddLineToPoint(context, [self xInBoundsFromGraphX:x], toMoveTo);
 //NSLog(@"Plot (%g, %g)", x, yValue);
 //}
 //else {
 //    CGContextMoveToPoint(context, [self xInBoundsFromGraphX:x], toMoveTo);
 //}
 } else {
 CGContextMoveToPoint(context, [self xInBoundsFromGraphX:x], [self yInBoundsFromGraphY:yValue]);
 }
 //index++;
 }
 
 
 CGContextStrokePath(context);
 UIGraphicsPopContext();
 }
 */

/*For independent x y zooming
 if (pinch.state==UIGestureRecognizerStateBegan) {
 CGPoint firstFingerLocation = [pinch locationOfTouch:0 inView:self];
 CGPoint secondFingerLocation = [pinch locationOfTouch:1 inView:self];
 distanceX = fabs(firstFingerLocation.x-secondFingerLocation.x);
 distanceY = fabs(firstFingerLocation.y-secondFingerLocation.y);
 NSLog(@"Pinch began distance apart is (%f, %f)", distanceX, distanceY);
 } else if ((pinch.state==UIGestureRecognizerStateChanged)||(pinch.state==UIGestureRecognizerStateEnded)) {
 pointToScaleAround=[pinch locationInView:self];
 //CGPoint currentFirstFingerLocation;
 //CGPoint currentSecondFingerLocation;
 //if (pinch.numberOfTouches>=1) currentFirstFingerLocation = [pinch locationOfTouch:0 inView:self];
 //if (pinch.numberOfTouches>=2) currentSecondFingerLocation = [pinch locationOfTouch:1 inView:self];
 //if (!currentFirstFingerLocation.x||!currentSecondFingerLocation.x||!currentFirstFingerLocation.y||!currentSecondFingerLocation.y) { 
 float scale = pinch.scale;
 //self.xScale*=scale,
 self.scale*=scale;
 //_yScale*=scale;
 //} else {
 //float newDistanceX = fabs(currentFirstFingerLocation.x - currentSecondFingerLocation.x);
 //float newDistanceY = fabs(currentFirstFingerLocation.y - currentSecondFingerLocation.y);
 
 //double newXScale = newDistanceX/distanceX;
 //double newYScale = newDistanceY/distanceY;
 
 //self.xScale*=newXScale;
 //_yScale*=newYScale;
 
 //distanceX=newDistanceX;
 //distanceY=newDistanceY;
 //}
 [pinch setScale:1];
 }
 */


/*
 - (void)setXScale:(double)scale
 {
 if (scale==0) {
 scale=1;
 }
 if (scale!=_xScale) {
 [self scaleXAroundPointToScale:scale];
 _xScale=scale;
 [self recalcDrawingValues];
 [self setNeedsDisplay];
 }
 }
 
 - (void)setYScale:(double)scale
 {
 if (scale==0) {
 scale=1;
 }
 if (scale!=_yScale) {
 [self scaleYAroundPointToScale:scale];
 _yScale=scale;
 [self recalcDrawingValues];
 [self setNeedsDisplay];
 }
 }*/