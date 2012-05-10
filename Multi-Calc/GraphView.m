//
//  GraphView.m
//  Calculator
//
//  Created by Lee Danilek on 9/25/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "GraphView.h"
#import "ProgramBrain.h"

@interface GraphView()

- (void)recalcDrawingValues;

@end

@implementation GraphView
@synthesize equations=_equations;

- (void)reloadEquations {
    _equations=[self.brain graphEquations];
}

- (NSArray *)equations {
    if (!_equations) {
        _equations=[self.brain graphEquations];
    }
    return _equations;
}

- (Cartesian)cartesianCoordinateFromPolarCoordinate:(Polar)polarCoordinate {
    Cartesian cartesian;
    cartesian.x=cos(polarCoordinate.theta)*polarCoordinate.r;
    cartesian.y=sin(polarCoordinate.theta)*polarCoordinate.r;
    return cartesian;
}

@synthesize xMin=_xMin;//in graph units
@synthesize xMax=_xMax;
@synthesize yMax=_yMax;
@synthesize yMin=_yMin;
@synthesize xStep=_xStep;

@synthesize graphOrigin=_graphOrigin;
@synthesize scale=_scale;

- (IBAction)scroll:(UIPanGestureRecognizer *)pan
{
    if ((pan.state==UIGestureRecognizerStateChanged)||(pan.state==UIGestureRecognizerStateEnded)) {
        CGPoint translation = [pan translationInView:self];
        [self moveTranslation:translation];
        [pan setTranslation:CGPointZero inView:self];
    }
}

- (void)moveTranslation:(CGPoint)translation {
    self.graphOrigin=CGPointMake(self.graphOrigin.x+translation.x, self.graphOrigin.y+translation.y);
}

- (IBAction)zoom:(UIPinchGestureRecognizer *)pinch
{
    if ((pinch.state==UIGestureRecognizerStateChanged)||(pinch.state==UIGestureRecognizerStateEnded)) {
         pointToScaleAround=[pinch locationInView:self];
         float scale = pinch.scale;
         self.scale*=scale;
         pinch.scale=1;
     }
}

- (IBAction)doubleTap:(UITapGestureRecognizer *)tap {
    if (tap.state==UIGestureRecognizerStateEnded) {
        pointToScaleAround=[tap locationInView:self];
        if (tap.numberOfTouches<=1) {
            self.scale*=2;
        } else {
            self.scale/=(float)tap.numberOfTouches;
        }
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

- (BOOL)changedOrientation {
    double oldXStep = self.xStep;
    [self recalcDrawingValues];
    return oldXStep!=self.xStep;
}

- (id)initWithFrame:(CGRect)frame {
    self=[super initWithFrame:frame];
    if (self) {
        _scale=.5;
        _graphOrigin=CGPointMake(self.bounds.size.width/2, self.bounds.size.height/2);
        [self recalcDrawingValues];
    }
    return self;
}

- (id)initWithCoder:(NSCoder *)aDecoder {
    self = [super initWithCoder:aDecoder];
    _scale=.5;
    _graphOrigin=CGPointMake(self.bounds.size.width/2, self.bounds.size.height/2);
    [self recalcDrawingValues];
    return self;
}

@synthesize tMax=_tMax, tMin=_tMin, tStep=_tStep;

@synthesize thetaMax=_thetaMax, thetaMin=_thetaMin, thetaStep=_thetaStep;

@synthesize brain=_brain;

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
    //NSLog(@"XStep:%g", _xStep);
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

- (double)yScale {
    double height = _yMax-_yMin;
    double heightInWhich1TickMarkShouldBe=height/6;
    double yincrement=0;
    if (heightInWhich1TickMarkShouldBe<1) {
        for (int exponent=0; pow(10, exponent)>heightInWhich1TickMarkShouldBe; exponent--) {
            yincrement = pow(10, exponent);
            double dividedByTwo = yincrement/2;
            double dividedByFive = yincrement/5;
            if (dividedByTwo>heightInWhich1TickMarkShouldBe) {
                yincrement=dividedByTwo;
            }
            if (dividedByFive>heightInWhich1TickMarkShouldBe) {
                yincrement=dividedByFive;
            }
        }
    } else {
        for (int exponent=0; pow(10, exponent)<heightInWhich1TickMarkShouldBe; exponent++) {
            yincrement = pow(10, exponent);
            double timesTwo = yincrement*2;
            double timesFive = yincrement*5;
            if (timesTwo<heightInWhich1TickMarkShouldBe) {
                yincrement=timesTwo;
            }
            if (timesFive<heightInWhich1TickMarkShouldBe) {
                yincrement=timesFive;
            }
        }
    }
    return yincrement;
}

- (double)xScale {
    double width = _xMax-_xMin;
    double widthInWhich1TickMarkShouldBe=width/6;
    double xincrement=0;
    if (widthInWhich1TickMarkShouldBe<1) {
        for (int exponent=0; pow(10, exponent)>widthInWhich1TickMarkShouldBe; exponent--) {
            xincrement = pow(10, exponent);
            double dividedByTwo = xincrement/2;
            double dividedByFive = xincrement/5;
            if (dividedByTwo>widthInWhich1TickMarkShouldBe) {
                xincrement=dividedByTwo;
            }
            if (dividedByFive>widthInWhich1TickMarkShouldBe) {
                xincrement=dividedByFive;
            }
        }
    } else {
        for (int exponent=0; pow(10, exponent)<widthInWhich1TickMarkShouldBe; exponent++) {
            xincrement = pow(10, exponent);
            double timesTwo = xincrement*2;
            double timesFive = xincrement*5;
            if (timesTwo<widthInWhich1TickMarkShouldBe) {
                xincrement=timesTwo;
            }
            if (timesFive<widthInWhich1TickMarkShouldBe) {
                xincrement=timesFive;
            }
        }
    }
    return xincrement;
}

- (int)xPrecision {
    double width = _xMax-_xMin;
    double widthInWhich1TickMarkShouldBe=width/6;
    double precision = 0;
    if (widthInWhich1TickMarkShouldBe<1) {
        for (int exponent=0; pow(10, exponent)>widthInWhich1TickMarkShouldBe; exponent--) {
            precision=-1*exponent+1;
        }
    } else {
        for (int exponent=0; pow(10, exponent)<widthInWhich1TickMarkShouldBe; exponent++) {
            precision=exponent+1;
        }
    }
    return precision;
}

- (double)yPrecision {
    double height = _yMax-_yMin;
    double heightInWhich1TickMarkShouldBe=height/6;
    double precision = 0;
    if (heightInWhich1TickMarkShouldBe<1) {
        for (int exponent=0; pow(10, exponent)>heightInWhich1TickMarkShouldBe; exponent--) {
            precision=-1*exponent+1;
        }
    } else {
        for (int exponent=0; pow(10, exponent)<heightInWhich1TickMarkShouldBe; exponent++) {
            precision=exponent+1;
        }
    }
    return precision;
}

- (NSArray *)yTicks {
    double yincrement = [self yScale];
    NSMutableArray *yTicks = [NSMutableArray array];
    for (double n=yincrement; n<=_yMax; n+=yincrement) {
        if (n>=_yMin) {
            [yTicks addObject:[NSNumber numberWithDouble:n]];
        }
    }
    for (double n=-1*yincrement; n>=_yMin; n-=yincrement) {
        if (n<=_yMax) {
            [yTicks addObject:[NSNumber numberWithDouble:n]];
        }
    }
    return [yTicks copy];
}

- (NSArray *)xTicks {
    double xincrement = [self xScale];
    NSMutableArray *xTicks = [NSMutableArray array];
    for (double n=xincrement; n<=_xMax; n+=xincrement) {
        if (n>=_xMin) {
            [xTicks addObject:[NSNumber numberWithDouble:n]];
        }
    }
    for (double n=-1*xincrement; n>=_xMin; n-=xincrement) {
        if (n<=_xMax) {
            [xTicks addObject:[NSNumber numberWithDouble:n]];
        }
    }
    return [xTicks copy];
}

- (void)drawGridInContext:(CGContextRef)context {
    [[UIColor colorWithWhite:.8 alpha:1] setStroke];
    UIGraphicsPushContext(context);
    CGContextBeginPath(context);
    
    double xMin = [self xInBoundsFromGraphX:_xMin];
    double xMax = [self xInBoundsFromGraphX:_xMax];
    double yMin = [self yInBoundsFromGraphY:_yMin];
    double yMax = [self yInBoundsFromGraphY:_yMax];
    
    for (NSNumber *xTick in [self xTicks]) {
        double x = [xTick doubleValue];
        double xInBounds = [self xInBoundsFromGraphX:x];
        CGContextMoveToPoint(context, xInBounds, yMin);
        CGContextAddLineToPoint(context, xInBounds, yMax);
    }
    
    for (NSNumber *yTick in [self yTicks]) {
        double y = [yTick doubleValue];
        double yInBounds = [self yInBoundsFromGraphY:y];
        CGContextMoveToPoint(context, xMin, yInBounds);
        CGContextAddLineToPoint(context, xMax, yInBounds);
    }
    
    CGContextStrokePath(context);
    UIGraphicsPopContext();
}

- (void)drawAxesInContext:(CGContextRef)context
{
    [self drawGridInContext:context];
    [[UIColor blackColor] setStroke];
    UIFont *font = [UIFont systemFontOfSize:10];
    double tickPixels = 4;
    double xPrecision = [self xPrecision];
    double yPrecision = [self yPrecision];
    NSNumberFormatter *xrounder = [[NSNumberFormatter alloc] init];
    xrounder.maximumFractionDigits=xPrecision;
    NSNumberFormatter *yrounder = [[NSNumberFormatter alloc] init];
    yrounder.maximumFractionDigits=yPrecision;
    
    double xMin = [self xInBoundsFromGraphX:_xMin];
    double xMax = [self xInBoundsFromGraphX:_xMax];
    double yMin = [self yInBoundsFromGraphY:_yMin];
    double yMax = [self yInBoundsFromGraphY:_yMax];
    
    UIGraphicsPushContext(context);
    CGContextBeginPath(context);
    
    CGContextMoveToPoint(context, xMin, [self yInBoundsFromGraphY:0]);
    CGContextAddLineToPoint(context, xMax, [self yInBoundsFromGraphY:0]);
    CGContextMoveToPoint(context, [self xInBoundsFromGraphX:0], yMin);
    CGContextAddLineToPoint(context, [self xInBoundsFromGraphX:0], yMax);
    //want xincrement and yincrement to be like .00001, .0005, 5, 1000, or 50000
    
    double xinbounds = [self xInBoundsFromGraphX:0];
    for (NSNumber *number in [self yTicks]) {//along y axis
        double y=[number doubleValue];
        double yinbounds = [self yInBoundsFromGraphY:y];
        CGContextMoveToPoint(context, xinbounds-tickPixels, yinbounds);
        CGContextAddLineToPoint(context, xinbounds+tickPixels, yinbounds);
        NSString *tickTitle = [yrounder stringFromNumber:number];
        CGSize sizeOfText = [tickTitle sizeWithFont:font];
        CGPoint pointForTickTitle = CGPointMake(xinbounds-tickPixels-sizeOfText.width, yinbounds-sizeOfText.height/2);
        double maximumX = self.bounds.size.width-sizeOfText.width;
        if (pointForTickTitle.x<0) {
            pointForTickTitle.x=0;
        } else if (pointForTickTitle.x>maximumX) {
            pointForTickTitle.x=maximumX;
        }
        [[yrounder stringFromNumber:number] drawAtPoint:pointForTickTitle withFont:font];
    }
    
    double yinbounds = [self yInBoundsFromGraphY:0];
    for (NSNumber *number in [self xTicks]) {
        double x = [number doubleValue];
        double xinbounds = [self xInBoundsFromGraphX:x];
        CGContextMoveToPoint(context, xinbounds, yinbounds-tickPixels);
        CGContextAddLineToPoint(context, xinbounds, yinbounds+tickPixels);
        NSString *tickTitle = [xrounder stringFromNumber:number];
        CGSize sizeOfText = [tickTitle sizeWithFont:font];
        CGPoint pointForTickTitle = CGPointMake(xinbounds-sizeOfText.width/2, yinbounds+tickPixels);
        double maximumY = self.bounds.size.height-sizeOfText.height;
        if (pointForTickTitle.y<0) {
            pointForTickTitle.y=0;
        } else if (pointForTickTitle.y>maximumY) {
            pointForTickTitle.y=maximumY;
        }
        [tickTitle drawAtPoint:pointForTickTitle withFont:font];
    }
    
    CGContextStrokePath(context);
    UIGraphicsPopContext();
}

static CGRect rectFromPoints(CGPoint point1, CGPoint point2) {
    double minX = point1.x;
    double width = point2.x-minX;
    if (point2.x<minX) {
        minX=point2.x;
        width=point1.x-minX;
    }
    double minY = point1.y;
    double height = point2.y-minY;
    if (point2.y<minY) {
        minY=point2.y;
        height=point1.y-minY;
    }
    return CGRectMake(minX, minY, width, height);
}

- (void)drawPolar:(Function)polar inContext:(CGContextRef)context min:(double)minDomain max:(double)maxDomain increment:(double)domainIncrement {
    UIGraphicsPushContext(context);
    CGContextBeginPath(context);
    
    if (minDomain==DEFAULT_EQUATION_BOUNDS_VALUE) {
        minDomain=self.thetaMin;
    }
    if (maxDomain==DEFAULT_EQUATION_BOUNDS_VALUE) {
        maxDomain=self.thetaMax;
    }
    if (domainIncrement==DEFAULT_EQUATION_BOUNDS_VALUE) {
        domainIncrement=self.thetaStep;
    }
    
    double previousR = polar(minDomain);
    Polar initialPolarCoordinate;
    initialPolarCoordinate.r=previousR;
    initialPolarCoordinate.theta=minDomain;
    Cartesian initialCartesian = [self cartesianCoordinateFromPolarCoordinate:initialPolarCoordinate];
    CGContextMoveToPoint(context, [self xInBoundsFromGraphX:initialCartesian.x], [self yInBoundsFromGraphY:initialCartesian.y]);
    CGPoint previousPoint = CGPointMake([self xInBoundsFromGraphX:initialCartesian.x], [self yInBoundsFromGraphY:initialCartesian.y]);
    CGRect myBounds = self.bounds;
    for (double theta=minDomain; theta<=maxDomain+domainIncrement; theta+=domainIncrement) {
        double r=polar(theta);
        Polar polarCoordinate;
        polarCoordinate.r=r;
        polarCoordinate.theta=theta;
        Cartesian cartesian = [self cartesianCoordinateFromPolarCoordinate:polarCoordinate];
        CGPoint point = CGPointMake([self xInBoundsFromGraphX:cartesian.x], [self yInBoundsFromGraphY:cartesian.y]);
        BOOL badRadius = (r==NIL_VALUE)||(previousR==NIL_VALUE);
        CGRect betweenPoints = rectFromPoints(point, previousPoint);
        BOOL notInBounds = !CGRectIntersectsRect(betweenPoints, myBounds);
        if (badRadius||notInBounds) {
            CGContextMoveToPoint(context, point.x, point.y);
        } else {
            CGContextAddLineToPoint(context, point.x, point.y);
        }
        previousPoint=point;
        previousR=r;
    }
    
    CGContextStrokePath(context);
    UIGraphicsPopContext();
}

- (void)drawFunction:(Function)function inContext:(CGContextRef)context increment:(double)domainIncrement {
    UIGraphicsPushContext(context);
    CGContextBeginPath(context);
    double minDomain = self.xMin;
    double maxDomain = self.xMax;
    if (domainIncrement==DEFAULT_EQUATION_BOUNDS_VALUE) {
        domainIncrement=self.xStep;
    } else {//domain increment is in increment/pixel (xstep)
        domainIncrement*=self.xStep;
    }
    BOOL(^tooFarAway)(double, double) = ^(double y1, double y2) {
        BOOL onePositiveOneNegative = ((y1>0&&y2<0)||(y1<0&&y2>0));
        double distance = y1-y2;
        if (distance<0) {
            distance*=-1;
        }
        BOOL far = distance>10;
        BOOL toReturn = far&&onePositiveOneNegative;
        return toReturn;
    };
    double previousY = function(minDomain);
    CGRect myBounds = self.bounds;
    CGPoint previousPoint = CGPointZero;
    CGContextMoveToPoint(context, [self xInBoundsFromGraphX:minDomain], [self yInBoundsFromGraphY:previousY]);
    for (double x=minDomain; x<=maxDomain+domainIncrement; x+=domainIncrement) {
        double y=function(x);
        BOOL badValue = previousY==NIL_VALUE||y==NIL_VALUE;
        BOOL tooFarToDraw = tooFarAway(y, previousY);
        CGPoint point = CGPointMake([self xInBoundsFromGraphX:x], [self yInBoundsFromGraphY:y]);
        CGRect betweenPoints = rectFromPoints(point, previousPoint);
        BOOL notInBounds = !CGRectIntersectsRect(betweenPoints, myBounds);
        if (badValue||notInBounds) {
            CGContextMoveToPoint(context, point.x, point.y);
        } else {
            if (tooFarToDraw) {
                if (y>0) {//jumped from bottom to top
                    CGContextAddLineToPoint(context, point.x, [self yInBoundsFromGraphY:_yMin]);
                    CGContextMoveToPoint(context, point.x, [self yInBoundsFromGraphY:_yMax]);
                } else {//jumped from top to bottom
                    CGContextAddLineToPoint(context, point.x, [self yInBoundsFromGraphY:_yMax]);
                    CGContextMoveToPoint(context, point.x, [self yInBoundsFromGraphY:_yMin]);
                }
            }
            CGContextAddLineToPoint(context, point.x, point.y);
        }
        previousY=y;
        previousPoint=point;
    }
    
    CGContextStrokePath(context);
    UIGraphicsPopContext();
}

- (void)drawParametricX:(Function)xFunction Y:(Function)yFunction inContext:(CGContextRef)context min:(double)minDomain max:(double)maxDomain increment:(double)domainIncrement {
    UIGraphicsPushContext(context);
    CGContextBeginPath(context);
    
    if (minDomain==DEFAULT_EQUATION_BOUNDS_VALUE) {
        minDomain=self.tMin;
    }
    if (maxDomain==DEFAULT_EQUATION_BOUNDS_VALUE) {
        maxDomain=self.tMax;
    }
    if (domainIncrement==DEFAULT_EQUATION_BOUNDS_VALUE) {
        domainIncrement=self.tStep;
    }
    double previousX = xFunction(minDomain);
    double previousY = yFunction(minDomain);
    CGRect myBounds = self.bounds;
    CGContextMoveToPoint(context, [self xInBoundsFromGraphX:previousX], [self yInBoundsFromGraphY:previousY]);
    CGPoint previousPoint = CGPointZero;
    for (double t=minDomain; t<=maxDomain+domainIncrement; t+=domainIncrement) {
        double x=xFunction(t);
        double y=yFunction(t);
        BOOL badPoint=(x==NIL_VALUE)||(previousX==NIL_VALUE)||(y==NIL_VALUE)||(previousY==NIL_VALUE);
        CGPoint point = CGPointMake([self xInBoundsFromGraphX:x], [self yInBoundsFromGraphY:y]);
        CGRect betweenPoints = rectFromPoints(point, previousPoint);
        BOOL notInBounds = !CGRectIntersectsRect(betweenPoints, myBounds);
        if (badPoint||notInBounds) {
            CGContextMoveToPoint(context, point.x, point.y);
        } else {
            CGContextAddLineToPoint(context, point.x, point.y);
        }
        previousX=x;
        previousY=y;
        previousPoint=point;
    }
    
    CGContextStrokePath(context);
    UIGraphicsPopContext();
}

- (BOOL)xValuesForY:(double)y function:(ImplicitFunction)function {
    double error = _xStep*10;
    double increment=_xStep*20;
    double startRangeToSearch=_xMin;
    double endRangeToSearch = startRangeToSearch+increment;
    while (endRangeToSearch<=_xMax) {
        NumberRelationship relationshipAtStart = function(startRangeToSearch,y,error);
        NumberRelationship relationshipAtEnd = function(endRangeToSearch,y,error);
        if ((relationshipAtStart==greaterThan&&relationshipAtEnd==lessThan)||(relationshipAtStart==lessThan&&relationshipAtEnd==greaterThan)) {
            return YES;
        }
        if (relationshipAtStart==equalTo||relationshipAtEnd==equalTo) {
            return YES;
        }
        startRangeToSearch+=increment;
        endRangeToSearch+=increment;
    }
    return NO;
}

- (void)drawImplicit:(ImplicitFunction)function relationship:(Relationship)relationship inContext:(CGContextRef)context {
    UIGraphicsPushContext(context);
    CGContextBeginPath(context);
    double xStep = _xStep;
    double pixel = 1/self.contentScaleFactor;
    double multiplier=1;
    if (UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad) {//too large screen to do every pixel
        multiplier=2;//multiple of 2, because of pixel
    }
    xStep*=multiplier;
    pixel*=multiplier;
    void(^drawPoint)(double,double,BOOL) = ^(double x, double y, BOOL isEqualTo) {
        double rectSize=pixel;
        if (isEqualTo) {
            rectSize*=4;
        }
        CGContextAddRect(context, CGRectMake([self xInBoundsFromGraphX:x], [self yInBoundsFromGraphY:y], rectSize, rectSize));
    };
    double error = xStep*10;
    for (double y=_yMin-xStep; y<=_yMax; y+=xStep) {
        if ([self xValuesForY:y function:function]) {
            for (double x=_xMin; x<=_xMax; x+=xStep) {
                NumberRelationship relationshipOfPoint = function(x,y,error);
                if (relationshipOfPoint==equalTo) {
                    if (relationship==isEqualTo||relationship==isGreaterThanOrEqualTo||relationship==isLessThanOrEqualTo) {
                        drawPoint(x,y,YES);
                    }
                } else if (relationshipOfPoint==greaterThan) {
                    if (relationship==isGreaterThan||relationship==isGreaterThanOrEqualTo) {
                        drawPoint(x,y,NO);
                    }
                } else {
                    if (relationship==isLessThan||relationship==isLessThanOrEqualTo) {
                        drawPoint(x,y,NO);
                    }
                }
            }
        } else if (relationship==isGreaterThan||relationship==isGreaterThanOrEqualTo) {
            for (double x=_xMin; x<=_xMax; x+=xStep) {
                NumberRelationship relationshipOfPoint = function(x,y,error);
                if (relationshipOfPoint==greaterThan) {
                    drawPoint(x,y,NO);
                }
            }
        } else if (relationship==isLessThan||relationship==isLessThanOrEqualTo) {
            for (double x=_xMin; x<=_xMax; x+=xStep) {
                NumberRelationship relationshipOfPoint = function(x,y,error);
                if (relationshipOfPoint==lessThan) {
                    drawPoint(x,y,NO);
                }
            }
        }
    }
    CGContextStrokePath(context);
    UIGraphicsPopContext();
}

- (void)drawEquation:(Equation *)equation inContext:(CGContextRef)context
{
    [equation.color setStroke];
    if (equation.type==EquationTypeFunction) {
        [self drawFunction:(Function)equation.function inContext:context increment:equation.domainIncrement];
    } else if (equation.type==EquationTypeParametric) {
        [self drawParametricX:equation.function Y:equation.functionY inContext:context min:equation.minDomain max:equation.maxDomain increment:equation.domainIncrement];
    } else if (equation.type==EquationTypePolar) {
        [self drawPolar:equation.function inContext:context min:equation.minDomain max:equation.maxDomain increment:equation.domainIncrement];
    } else if (equation.type==EquationTypeImplicit) {
        [self drawImplicit:equation.implicitFunction relationship:[equation.functionString relationship] inContext:context];
    }
}

// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect
{
    CGContextRef context = UIGraphicsGetCurrentContext();
    CGContextSetLineWidth(context, 1/self.contentScaleFactor);
    [[UIColor blackColor] setStroke];
    [self drawAxesInContext:context];
    
    for (Equation *equation in self.equations) {
        [self drawEquation:equation inContext:context];
    }
}


@end