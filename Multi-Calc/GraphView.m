//
//  GraphView.m
//  Calculator
//
//  Created by Lee Danilek on 9/25/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "GraphView.h"
#import "ProgramBrain.h"
#import "NSArray+Convenience.h"
#import "UIBezierPath+ColorPath.h"
#import "MathExpressionProtocol.h"

#import "Equation.h"

@interface MockPinchGestureRecognizer : NSObject

@property CGPoint location;
- (CGPoint)locationInView:(UIView *)view;
@property float scale;

@end

@interface GraphView()

- (void)recalcDrawingValues;

@property (nonatomic, strong) NSMutableDictionary *labels;

@end

@implementation GraphView

- (NSMutableDictionary *)labels {
    if (!_labels) {
        _labels = [NSMutableDictionary dictionary];
    }
    return _labels;
}

@synthesize pointToScaleAround=pointToScaleAround;

- (IBAction)scroll:(UIPanGestureRecognizer *)pan
{
    if ((pan.state==UIGestureRecognizerStateChanged)||(pan.state==UIGestureRecognizerStateEnded)) {
        CGPoint translation = [pan translationInView:self];
        [self moveTranslation:translation];
        self.grid=nil;
        self.fastGraphs=nil;
        //don't set slow graphs to nil so they don't reload
        for (UIBezierPath *slowPath in self.slowGraphs) {
            [slowPath applyTransform:CGAffineTransformMakeTranslation(translation.x, translation.y)];
        }
        [pan setTranslation:CGPointZero inView:self];
    }
    
    if (pan.state==UIGestureRecognizerStateEnded) {
        self.slowGraphs=nil;
    }
    
    [self setNeedsDisplay];
}

- (IBAction)zoom:(UIPinchGestureRecognizer *)pinch
{
    if ((pinch.state==UIGestureRecognizerStateChanged)||(pinch.state==UIGestureRecognizerStateEnded)) {
        pointToScaleAround=[pinch locationInView:self];
        float scale = pinch.scale;
        self.xScale*=scale;
        self.yScale*=scale;
        
        //scales around top left corner
        CGAffineTransform moveToCenter = CGAffineTransformMakeTranslation(pointToScaleAround.x, pointToScaleAround.y);//translate to center at pointToScaleAround. At this point top left is at point to scale
        CGAffineTransform zoom = CGAffineTransformScale(moveToCenter, scale, scale);//zoom here
        CGAffineTransform moveBack = CGAffineTransformTranslate(zoom, -1*pointToScaleAround.x,-1*pointToScaleAround.y);
        for (UIBezierPath *slowPath in self.slowGraphs) {
            [slowPath applyTransform:moveBack];
        }
        self.grid=nil;
        self.fastGraphs=nil;
        
        pinch.scale=1;
    }
    if (pinch.state==UIGestureRecognizerStateEnded) {
        self.slowGraphs=nil;
    }
    [self setNeedsDisplay];
}

- (IBAction)doubleTap:(UITapGestureRecognizer *)tap {
    MockPinchGestureRecognizer *pinch = [[MockPinchGestureRecognizer alloc] init];
    pinch.location=[tap locationInView:self];
    if (tap.numberOfTouches<=1) {
        pinch.scale=2;
    } else {
        pinch.scale=1/(float)tap.numberOfTouches;
    }
    [self zoom:(UIPinchGestureRecognizer *)pinch];
}

- (BOOL)changedOrientation {
    double oldXStep = self.xStep;
    [self recalcDrawingValues];
    return oldXStep!=self.xStep;
}

- (void)refresh {
    [self reloadEquations];
    self.grid=nil;
    self.fastGraphs=nil;
    self.slowGraphs=nil;
    [self recalcDrawingValues];
    [self setNeedsDisplay];
}

@synthesize equations=_equations;

- (void)reloadEquations {
    _equations=nil;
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
@synthesize yStep=_yStep;

@synthesize graphOrigin=_graphOrigin;
@synthesize xScale=_xScale;
@synthesize yScale=_yScale;

- (void)setPointToScaleAround:(CGPoint)point {
    pointToScaleAround=point;
}

- (void)moveTranslation:(CGPoint)translation {
    if (!CGPointEqualToPoint(translation, CGPointZero)) {
        self.graphOrigin=CGPointMake(self.graphOrigin.x+translation.x, self.graphOrigin.y+translation.y);
    }
}

- (void)scaleXAroundPointToScale:(double)scale {
    float difference = _graphOrigin.x - pointToScaleAround.x;
    float timesScale = difference*(scale/_xScale);
    float newX = pointToScaleAround.x + timesScale;
    _graphOrigin.x = newX;
}

- (void)scaleYAroundPointToScale:(double)scale {
    float difference = _graphOrigin.y - pointToScaleAround.y;
    float timesScale = difference*(scale/_yScale);
    float newY = pointToScaleAround.y + timesScale;
    _graphOrigin.y = newY;
}

- (void)setXScale:(double)scale
{
    if (scale==0) {
        scale=1;
    }
    if (scale!=_xScale) {
        [self scaleXAroundPointToScale:scale];
        _xScale=scale;
        [self recalcDrawingValues];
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
    }
}

- (void)setGraphOrigin:(CGPoint)graphOrigin
{
    if ((graphOrigin.x!=_graphOrigin.x)||(graphOrigin.y!=_graphOrigin.y)) {
        _graphOrigin=graphOrigin;
        [self recalcDrawingValues];
    }
}

- (void)setUp {
    _xScale=.5;
    _yScale=.5;
    _graphOrigin=CGPointMake(self.bounds.size.width/2, self.bounds.size.height/2);
    [self recalcDrawingValues];
    self.backgroundColor=[UIColor whiteColor];
}

- (id)initWithFrame:(CGRect)frame {
    self=[super initWithFrame:frame];
    if (self) {
        [self setUp];
    }
    return self;
}

- (id)initWithCoder:(NSCoder *)aDecoder {
    self = [super initWithCoder:aDecoder];
    [self setUp];
    return self;
}

@synthesize tMax=_tMax, tMin=_tMin, tStep=_tStep;

@synthesize thetaMax=_thetaMax, thetaMin=_thetaMin, thetaStep=_thetaStep;

@synthesize brain=_brain;

- (void)recalcDrawingValues{
    CGSize size = self.bounds.size;
    _conversionFactorBoundUnitsPerGraphUnitX = size.width*_xScale/10;
    _conversionFactorBoundUnitsPerGraphUnitY = size.width*_yScale/10;
    _conversionFactorGraphUnitsXPerBoundUnit= 1/_conversionFactorBoundUnitsPerGraphUnitX;
    _conversionFactorGraphUnitsYPerBoundUnit= 1/_conversionFactorBoundUnitsPerGraphUnitY;
    
    float originXDistance = _graphOrigin.x;
    _xMin= -1*originXDistance*_conversionFactorGraphUnitsXPerBoundUnit;
    
    float originXDistanceFromMaxBounds = size.width-originXDistance;
    _xMax= originXDistanceFromMaxBounds*_conversionFactorGraphUnitsXPerBoundUnit;
    
    float originYDistanceFromMinBounds=_graphOrigin.y;
    _yMax=originYDistanceFromMinBounds*_conversionFactorGraphUnitsYPerBoundUnit;
    
    float originYDistanceFromMaxBounds= size.height-originYDistanceFromMinBounds;
    _yMin=-1*originYDistanceFromMaxBounds*_conversionFactorGraphUnitsYPerBoundUnit;
    
    double inverseContentScaleFactor = 1/self.contentScaleFactor;
    _xStep=inverseContentScaleFactor*_conversionFactorGraphUnitsXPerBoundUnit;
    _yStep=inverseContentScaleFactor*_conversionFactorGraphUnitsYPerBoundUnit;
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

- (UIBezierPath *)polar:(Function)polar min:(double)minDomain max:(double)maxDomain increment:(double)domainIncrement {
    UIBezierPath *polarPath = [UIBezierPath bezierPath];
    [polarPath setLineWidth:1/self.contentScaleFactor];
    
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
    [polarPath moveToPoint:CGPointMake([self xInBoundsFromGraphX:initialCartesian.x], [self yInBoundsFromGraphY:initialCartesian.y])];
    CGPoint previousPoint = CGPointMake([self xInBoundsFromGraphX:initialCartesian.x], [self yInBoundsFromGraphY:initialCartesian.y]);
    CGRect myBounds = self.bounds;
    for (double theta=minDomain; theta<=maxDomain+domainIncrement; theta+=domainIncrement) {
        double r=polar(theta);
        Polar polarCoordinate;
        polarCoordinate.r=r;
        polarCoordinate.theta=theta;
        Cartesian cartesian = [self cartesianCoordinateFromPolarCoordinate:polarCoordinate];
        CGPoint point = CGPointMake([self xInBoundsFromGraphX:cartesian.x], [self yInBoundsFromGraphY:cartesian.y]);
        BOOL badRadius = isnan(r)||isnan(previousR);
        CGRect betweenPoints = rectFromPoints(point, previousPoint);
        BOOL notInBounds = !CGRectIntersectsRect(betweenPoints, myBounds);
        if (badRadius||notInBounds) {
            [polarPath moveToPoint:point];
        } else {
            [polarPath addLineToPoint:point];
        }
        previousPoint=point;
        previousR=r;
    }
    return polarPath;
}

- (UIBezierPath *)verticalAsymptoteAtX:(CGFloat)x {
    UIBezierPath *asymptote = [UIBezierPath bezierPath];
    [asymptote setLineWidth:1/self.contentScaleFactor];
    CGFloat dashArray[]={4,6};
    [asymptote setLineDash:dashArray count:2 phase:3];
    [asymptote moveToPoint:CGPointMake(x, [self yInBoundsFromGraphY:_yMax])];
    [asymptote addLineToPoint:CGPointMake(x, [self yInBoundsFromGraphY:_yMin])];;
    return asymptote;
}

- (NSArray *)function:(Function)function increment:(double)domainIncrement {
    UIBezierPath *functionPath = [UIBezierPath bezierPath];
    [functionPath setLineWidth:1/self.contentScaleFactor];
    NSMutableArray *paths = [NSMutableArray arrayWithObject:functionPath];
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
    if (!isnan(previousY)) [functionPath moveToPoint:CGPointMake([self xInBoundsFromGraphX:minDomain], [self yInBoundsFromGraphY:previousY])];
    for (double x=minDomain; x<=maxDomain+domainIncrement; x+=domainIncrement) {
        double y=function(x);
        BOOL wasBadValue = isnan(previousY);
        BOOL badValue = isnan(y);
        //really can't do anything with a bad value. skip to the next one
        if (!badValue) {
            BOOL tooFarToDraw = tooFarAway(y, previousY);
            CGPoint point = CGPointMake([self xInBoundsFromGraphX:x], [self yInBoundsFromGraphY:y]);
            CGRect betweenPoints = rectFromPoints(point, previousPoint);
            BOOL notInBounds = !CGRectIntersectsRect(betweenPoints, myBounds);
            if (wasBadValue||notInBounds) {
                [functionPath moveToPoint:point];
            } else {
                if (tooFarToDraw) {
                    if (y>0) {//jumped from bottom to top
                        [functionPath addLineToPoint:CGPointMake(point.x, [self yInBoundsFromGraphY:_yMin])];
                        [functionPath moveToPoint:CGPointMake(point.x, [self yInBoundsFromGraphY:_yMax])];
                    } else {//jumped from top to bottom
                        [functionPath addLineToPoint:CGPointMake(point.x, [self yInBoundsFromGraphY:_yMax])];
                        [functionPath moveToPoint:CGPointMake(point.x, [self yInBoundsFromGraphY:_yMin])];
                    }
                    UIBezierPath *asymptote = [self verticalAsymptoteAtX:point.x];
                    [paths addObject:asymptote];
                }
                [functionPath addLineToPoint:point];
            }
            previousY=y;
            previousPoint=point;
        }
        
    }
    return [paths copy];
}

- (UIBezierPath *)parametricX:(Function)xFunction Y:(Function)yFunction min:(double)minDomain max:(double)maxDomain increment:(double)domainIncrement {
    UIBezierPath *parametric = [UIBezierPath bezierPath];
    [parametric setLineWidth:1/self.contentScaleFactor];
    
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
    [parametric moveToPoint:CGPointMake([self xInBoundsFromGraphX:previousX], [self yInBoundsFromGraphY:previousY])];
    CGPoint previousPoint = CGPointZero;
    for (double t=minDomain; t<=maxDomain+domainIncrement; t+=domainIncrement) {
        double x=xFunction(t);
        double y=yFunction(t);
        BOOL badPoint=isnan(x)||isnan(previousX)||isnan(y)||isnan(previousY);
        CGPoint point = CGPointMake([self xInBoundsFromGraphX:x], [self yInBoundsFromGraphY:y]);
        CGRect betweenPoints = rectFromPoints(point, previousPoint);
        BOOL notInBounds = !CGRectIntersectsRect(betweenPoints, myBounds);
        if (badPoint||notInBounds) {
            [parametric moveToPoint:point];
        } else {
            [parametric addLineToPoint:point];
        }
        previousX=x;
        previousY=y;
        previousPoint=point;
    }
    return parametric;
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

- (UIBezierPath *)implicit:(ImplicitFunction)function relationship:(Relationship)relationship
{
    UIBezierPath *implicit = [UIBezierPath bezierPath];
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
        UIBezierPath *rectangle = [UIBezierPath bezierPathWithRect:CGRectMake([self xInBoundsFromGraphX:x], [self yInBoundsFromGraphY:y], rectSize, rectSize)];
        [implicit appendPath:rectangle];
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
    [implicit setLineWidth:1/self.contentScaleFactor];
    return implicit;
}

- (int)precision {//as high as possible to maintain accuracy
    //if ten, good to nearest .00001
    //double xStep = self.xStep;
    //NSLog(@"X Step %g", xStep);
    return 10;
}

- (UIBezierPath *)implicitExact:(ImplicitValue)implicit {
    UIBezierPath *implicitPath = [UIBezierPath bezierPath];
    [implicitPath setLineWidth:1/self.contentScaleFactor];
    double pixel = 1/self.contentScaleFactor;
    void(^drawPixel)(double x, double y) = ^(double x, double y) {
        //UIBezierPath *pixelPath = [UIBezierPath bezierPathWithRect:CGRectMake([self xInBoundsFromGraphX:x], [self yInBoundsFromGraphY:y], pixel, pixel)];
        //[implicitPath appendPath:pixelPath];
        CGPoint point = CGPointMake([self xInBoundsFromGraphX:x], [self yInBoundsFromGraphY:y]);
        [implicitPath moveToPoint:point];
        CGPoint nextPoint=point;
        nextPoint.x+=pixel;//much faster than rectangle, doesn't look as nice
        [implicitPath addLineToPoint:nextPoint];
    };
    double xMax = self.xMax;
    double xStep = self.xStep;
    //960 vertical pixels
    double yStep = self.yStep*50;//only need 10 per xStep
    int precision = [self precision];
    double maxY = (_yMax+yStep);//don't want to cut off at top
    double yMin = _yMin;
    for (double x = _xMin; x<=xMax; x+=xStep) {
        for (double guess=yMin; guess<=maxY; guess+=yStep) {
            double y = implicit(x, guess, precision);
            if (!isnan(y)) {
                if (y>=yMin) {
                    if (y<=maxY) {
                        drawPixel(x,y);
                    }
                }
            }
        }
    }
    return implicitPath;
}

/*
 double xMax = self.xMax;
 double xStep = self.xStep;
 //960 vertical pixels
 double yMax=_yMax;
 int precision = [self precision];
 double maxY = _yMax;
 double yMin = _yMin;
 double firstThirdY = (yMin+yMax)/3;
 double secondThirdY = ((yMin+yMax)*2)/3;
 for (double x = _xMin; x<=xMax; x+=xStep) {
 double y = implicit(x, yMin, precision);//do bottom, top, and 2 in between
 if (y!=NIL_VALUE) {drawPixel(x,y);}
 y = implicit(x, maxY, precision);
 if (y!=NIL_VALUE) {drawPixel(x,y);}
 y = implicit(x, firstThirdY, precision);
 if (y!=NIL_VALUE) {drawPixel(x,y);}
 y = implicit(x, secondThirdY, precision);
 if (y!=NIL_VALUE) {drawPixel(x,y);}
 }*/

- (NSSet *)fastGraphs {
    if (!_fastGraphs) {
        [self.labels removeAllObjects];
        NSMutableSet *mutableGraphs = [NSMutableSet set];
        for (Equation *equation in [self equations]) {
            if ([equation fast]) {
                NSArray *pathsForEquation = [self pathsForEquation:equation];
                for (UIBezierPath *path in pathsForEquation) {
                    path.color=equation.color;
                    [mutableGraphs addObject:path];
                }
            }
        }
        _fastGraphs=[mutableGraphs copy];
    }
    return _fastGraphs;
}

- (NSSet *)slowGraphs {
    if (!_slowGraphs) {
        NSMutableSet *mutableGraphs = [NSMutableSet set];
        for (Equation *equation in [self equations]) {
            if (![equation fast]) {
                NSArray *pathsForEquation = [self pathsForEquation:equation];
                for (UIBezierPath *path in pathsForEquation) {
                    path.color=equation.color;
                    [mutableGraphs addObject:path];
                }
            }
        }
        _slowGraphs=[mutableGraphs copy];
    }
    return _slowGraphs;
}

#define INFO_PRECISION 6
#define ROOT_RADIUS 3

#define GUESS_INCREMENT 30 //only guesses once every (GUESS_INCREMENTs of independent variable)

#define CLOSE_MINIMUM 15 //roots/inflections/extrema cannot be this close together (in pixels)

static BOOL veryClosePoints(double num, double num2) {
    double diff = ABS(num-num2);
    return diff<=CLOSE_MINIMUM;
}

+ (UIFont *)labelFont {
    static UIFont *font;
    if (!font) {
        font = [UIFont systemFontOfSize:9];
    }
    return font;
}

- (void)drawString:(NSString *)string atPoint:(CGPoint)point {
    CGSize size = [string sizeWithFont:[self.class labelFont]];
    CGRect rect = CGRectMake(point.x, point.y, size.width, size.height);
    self.labels[rectMake(rect)]=string;
}

//returns array of UIBezierPaths
- (NSArray *)displayInfoForEquation:(Equation *)equation {
    
    BOOL isParametric = [equation isMemberOfClass:[ParametricEquation class]];
    BOOL isPolar = [equation isMemberOfClass:[PolarEquation class]];
    BOOL isImplicit = [equation isMemberOfClass:[ImplicitEquation class]];
    BOOL isFunction = [equation isMemberOfClass:[FunctionEquation class]];
    
    ImplicitEquation *implicitEquation;
    if (isImplicit) implicitEquation = (ImplicitEquation *)equation;
    ParametricEquation *parametricEquation;
    if (isParametric) parametricEquation = (ParametricEquation *)equation;
    PolarEquation *polarEquation;
    if (isPolar) polarEquation = (PolarEquation *)equation;
    FunctionEquation *functionEquation;
    if (isFunction) functionEquation = (FunctionEquation *)equation;
    
    NSMutableArray *paths = [NSMutableArray array];
    
    double lineWidth = 1/self.contentScaleFactor;
    double xAxis = [self yInBoundsFromGraphY:0];
    double yAxis = [self xInBoundsFromGraphX:0];
    
    double start = self.xMin; double end = self.xMax; double increment = self.xStep*GUESS_INCREMENT;
    if (isParametric) {start = self.tMin; end = self.tMax; increment  = self.tStep*GUESS_INCREMENT;}
    if (isPolar) {start = self.thetaMin; end = self.thetaMax; increment = self.thetaStep*GUESS_INCREMENT;}
    double secondStart = 0; double secondEnd = 0; double secondIncrement = 1;
    if (isImplicit) {secondStart=self.yMin; secondEnd=self.yMax; secondIncrement = (secondEnd-secondStart)/5;}
    
    Function xForIndependent = ^(double x){return x;};
    Function yForIndependent = [equation function];
    if (isParametric){ xForIndependent = [parametricEquation function]; yForIndependent = [parametricEquation functionY];}
    if (isPolar){ xForIndependent = [polarEquation xFunction]; yForIndependent = [polarEquation yFunction];}
    
    Root roots = [equation roots];
    Root yIntercepts = [equation yIntercepts];
    Root maxMins = [equation extrema];
    Root xExtrema = [polarEquation xExtrema];
    if (isParametric) xExtrema=[parametricEquation xExtrema];
    Root inflectionPoints = [equation inflectionPoints];
    Function slope = [equation slopes];
    
    ImplicitValue implicitValues = [implicitEquation implicitValues];
    ImplicitValue implicitInflections = [implicitEquation implicitInflectionPoints];
    ImplicitValue implicitExtrema = [implicitEquation implicitExtrema];
    ImplicitValue2 implicitSlopes = [implicitEquation implicitSlopes];
    
    //in bounds units, to insure no duplication (drawing points on top of each other)
    double previousRoot = -10;
    double previousYIntercept = -10;
    double previousMaxMinX = -10;
    double previousMaxMinY = -10;
    double previousInflectionPointX = -10;
    double previousInflectionPointY = -10;
    
    CGRect bounds = [self bounds];
    
    UIBezierPath *(^inflectionPointDrawing)(CGPoint, double) = ^(CGPoint point, double slopeAtPoint) {
        UIBezierPath *path = [UIBezierPath bezierPath];
        
#define INFLECTION_POINT_SIZE 10
        double halfRadius = INFLECTION_POINT_SIZE/2.0;
        double radius = halfRadius;
        
        double angleForSlope = atan(slopeAtPoint);
        
        double startAngle = M_PI/2-angleForSlope;
        double endAngle = startAngle+M_PI;
        
        CGPoint circleCenter = CGPointMake(point.x-radius*cos(angleForSlope), point.y+radius*sin(angleForSlope));
        [path addArcWithCenter:circleCenter radius:radius startAngle:startAngle endAngle:endAngle clockwise:NO];
        
        
        [path moveToPoint:point];
        circleCenter = CGPointMake(point.x+radius*cos(angleForSlope), point.y-radius*sin(angleForSlope));
        
        startAngle = M_PI-angleForSlope;
        //end angle says same
        [path addArcWithCenter:circleCenter radius:radius startAngle:startAngle endAngle:endAngle clockwise:YES];
        
        [path moveToPoint:point];
        //start angle doesn't change
        endAngle=M_PI/2-angleForSlope;
        [path addArcWithCenter:circleCenter radius:radius startAngle:startAngle endAngle:endAngle clockwise:NO];
        
        [path setLineWidth:lineWidth];
        
        return path;
    };
    
    UIBezierPath *(^criticalValuePointDrawing)(CGPoint, BOOL) = ^(CGPoint point, BOOL horizontal) {//if horizontal, dy/dx is 0, if vertical dx/dy is 0
        UIBezierPath *path = [UIBezierPath bezierPath];
        
#define CRITICAL_VALUE_POINT_SIZE 8
#define DISTANCE_BETWEEN_BRACKETS 1.5
        double halfSize = CRITICAL_VALUE_POINT_SIZE/2.0;
        
        //create path centered at 0,0 as if horizontal (works with horizontal line)
        //then rotate if needed to horizontal
        //then translate to point
        
        [path moveToPoint:CGPointMake(.5*DISTANCE_BETWEEN_BRACKETS, halfSize)];
        [path addLineToPoint:CGPointMake(.5*DISTANCE_BETWEEN_BRACKETS, -halfSize)];
        [path addLineToPoint:CGPointMake(.5*DISTANCE_BETWEEN_BRACKETS+halfSize, -halfSize)];
        [path moveToPoint:CGPointMake(.5*DISTANCE_BETWEEN_BRACKETS, halfSize)];
        [path addLineToPoint:CGPointMake(.5*DISTANCE_BETWEEN_BRACKETS+halfSize, halfSize)];
        
        [path moveToPoint:CGPointMake(-.5*DISTANCE_BETWEEN_BRACKETS, halfSize)];
        [path addLineToPoint:CGPointMake(-.5*DISTANCE_BETWEEN_BRACKETS, -halfSize)];
        [path addLineToPoint:CGPointMake(-.5*DISTANCE_BETWEEN_BRACKETS-halfSize, -halfSize)];
        [path moveToPoint:CGPointMake(-.5*DISTANCE_BETWEEN_BRACKETS, halfSize)];
        [path addLineToPoint:CGPointMake(-.5*DISTANCE_BETWEEN_BRACKETS-halfSize, halfSize)];
        
        if (!horizontal) {
            [path applyTransform:CGAffineTransformMakeRotation(M_PI/2)];
        }
        [path applyTransform:CGAffineTransformMakeTranslation(point.x, point.y)];
        
        [path setLineWidth:lineWidth];
        
        return path;
    };
    
    UIBezierPath *(^rootDrawing)(double, BOOL) = ^(double rootInBounds, BOOL isxAxis) {
        CGPoint center;
        if (isxAxis) center = CGPointMake(rootInBounds, xAxis);
        else center = CGPointMake(yAxis, rootInBounds);
        UIBezierPath *circleAtRoot = [UIBezierPath bezierPathWithArcCenter:center radius:ROOT_RADIUS startAngle:0 endAngle:2*M_PI clockwise:YES];
        [circleAtRoot setLineWidth:lineWidth];
        return circleAtRoot;
    };
    
    for (double independent=start; independent<=end; independent+=increment) {
        for (double second=secondStart; second<=secondEnd; second+=secondIncrement) {
            
            //root
            double rootAtIndependent = roots(independent, INFO_PRECISION);
            
            if (!isnan(rootAtIndependent) && rootAtIndependent>=start && rootAtIndependent<=end) {
                double x = xForIndependent(rootAtIndependent);
                
                double rootXInBounds = [self xInBoundsFromGraphX:x];
                
                if (CGRectContainsPoint(bounds, CGPointMake(rootXInBounds, xAxis)) && !veryClosePoints(rootXInBounds, previousRoot)) {//don't do it if too close to last one
                    UIBezierPath *circleAtRoot = rootDrawing(rootXInBounds, YES);
                    [paths addObject:circleAtRoot];
                    previousRoot=rootXInBounds;
                    
                    if (ABS(x)<.00001) x=0;
                    
                    NSString *coord = [NSString stringWithFormat:@"(%g, 0)", x];
                    [self drawString:coord atPoint:CGPointMake(rootXInBounds+8, xAxis-12)];
                }
            }
            
            //y-intercept
            double interceptAtIndependent = yIntercepts(independent, INFO_PRECISION);
            
            if (!isnan(interceptAtIndependent) && interceptAtIndependent>=start && interceptAtIndependent<=end) {
                double y;
                if (isImplicit) {
                    y = interceptAtIndependent;
                } else {
                    y = yForIndependent(interceptAtIndependent);
                }
                
                double interceptInBounds = [self yInBoundsFromGraphY:y];
                
                if (CGRectContainsPoint(bounds, CGPointMake(yAxis, interceptInBounds)) && !veryClosePoints(interceptInBounds, previousYIntercept)) {//don't do it if too close to last one
                    UIBezierPath *circleAtRoot = rootDrawing(interceptInBounds, NO);
                    [paths addObject:circleAtRoot];
                    previousYIntercept=interceptInBounds;
                    
                    if (ABS(y)<.00001) y=0;
                    
                    NSString *coord = [NSString stringWithFormat:@"(0, %g)", y];
                    [self drawString:coord atPoint:CGPointMake(yAxis+5, interceptInBounds-4)];
                }
            }
            
            //max min
            int times = 1+isPolar+isParametric;//do twice if polar or parametric
            for (int time = 0; time<times; time++) {
                BOOL xExtremes = (BOOL)time;
                double maxMinByIndependent;
                if (implicitEquation) {
                    maxMinByIndependent = implicitExtrema(independent, second, INFO_PRECISION);
                } else if (xExtremes) {
                    maxMinByIndependent = xExtrema(independent, INFO_PRECISION);
                } else {
                    maxMinByIndependent = maxMins(independent, INFO_PRECISION);
                }
                
                if (!isnan(maxMinByIndependent) && maxMinByIndependent>=start && maxMinByIndependent<=end) {
                    double x = xForIndependent(maxMinByIndependent);
                    double maxMinInBounds = [self xInBoundsFromGraphX:x];
                    
                    double y;
                    if (implicitEquation) {
                        y = implicitValues(x, second, INFO_PRECISION);
                    } else {
                        y = yForIndependent(maxMinByIndependent);
                    }
                    
                    double slopeNum;//must check slope
                    if (!xExtremes) {//should be horizontal
                        if (isImplicit) {
                            slopeNum = implicitSlopes(x, y, 0, INFO_PRECISION);
                        } else {
                            slopeNum = slope(maxMinByIndependent);
                        }
                    }
                    if (xExtremes || ABS(slopeNum)<.001) {
                        double yInBounds = [self yInBoundsFromGraphY:y];
                        
                        if (!(veryClosePoints(maxMinInBounds, previousMaxMinX)&&veryClosePoints(yInBounds, previousMaxMinY))) {//not too close to previous point
                            if (CGRectContainsPoint(bounds, CGPointMake(maxMinInBounds, yInBounds))) {
                                UIBezierPath *circleAtMaxMin = criticalValuePointDrawing(CGPointMake(maxMinInBounds, yInBounds), !xExtremes);
                                
                                [circleAtMaxMin setLineWidth:lineWidth];
                                [paths addObject:circleAtMaxMin];
                                previousMaxMinX=maxMinInBounds;
                                previousMaxMinY = yInBounds;
                                
                                //x or y might be very close to 0. make them 0
                                if (ABS(x)<.000001) x=0;
                                if (ABS(y)<.000001) y=0;
                                
                                NSString *coord = [NSString stringWithFormat:@"(%g, %g)", x, y];
                                [self drawString:coord atPoint:CGPointMake(maxMinInBounds+8, yInBounds-5)];
                            }
                        }
                    }
                }
            }
            
            
            //Inflection Points
            double inflectionByIndependent;
            if (implicitExtrema) {
                inflectionByIndependent = implicitInflections(independent, second, INFO_PRECISION);
            } else {
                inflectionByIndependent = inflectionPoints(independent, INFO_PRECISION);
            }
            
            if (!isnan(inflectionByIndependent) && inflectionByIndependent>=start && inflectionByIndependent<=end) {
                double x = xForIndependent(inflectionByIndependent);
                double inflectionInBounds = [self xInBoundsFromGraphX:x];
                
                double y;
                if (isImplicit) {
                    y = implicitValues(x, second, INFO_PRECISION);
                } else {
                    y = yForIndependent(inflectionByIndependent);
                }
                double yInBounds = [self yInBoundsFromGraphY:y];
                
                if (!(veryClosePoints(inflectionInBounds, previousInflectionPointX) && veryClosePoints(yInBounds, previousInflectionPointY))) {
                    
                    if (CGRectContainsPoint(bounds, CGPointMake(inflectionInBounds, yInBounds))) {
                        double slopeNum;
                        if (isImplicit) {
                            slopeNum = implicitSlopes(x, second, 0, INFO_PRECISION);
                        } else {
                            slopeNum = slope(inflectionByIndependent);
                        }
                        
                        UIBezierPath *circleAtInflection = inflectionPointDrawing(CGPointMake(inflectionInBounds, yInBounds), slopeNum);
                        [paths addObject:circleAtInflection];
                        previousInflectionPointX=inflectionInBounds;
                        previousInflectionPointY=yInBounds;
                        
                        //x or y might be very close to 0. make them 0
                        if (ABS(x)<.000001) x=0;
                        if (ABS(y)<.000001) y=0;
                        
                        NSString *coord = [NSString stringWithFormat:@"(%g, %g)", x, y];
                        [self drawString:coord atPoint:CGPointMake(inflectionInBounds+8, yInBounds-5)];
                    }
                }
            }
        }
    }
    
    return [paths copy];
}

- (NSArray *)pathsForEquation:(Equation *)equation//equation can have multiple paths (asymptote etc)
{
    UIBezierPath *path;
    NSMutableArray *paths = [NSMutableArray array];
    if ([equation isKindOfClass:[FunctionEquation class]]) {
        paths=[[self function:equation.function increment:equation.domainIncrement] mutableCopy];
    } else if ([equation isKindOfClass:[ParametricEquation class]]) {
        path=[self parametricX:equation.function Y:[(ParametricEquation *)equation functionY] min:equation.minDomain max:equation.maxDomain increment:equation.domainIncrement];
    } else if ([equation isKindOfClass:[PolarEquation class]]) {
        path=[self polar:equation.function min:equation.minDomain max:equation.maxDomain increment:equation.domainIncrement];
    } else if ([equation isKindOfClass:[ImplicitEquation class]]) {
        if ([equation.functionString relationship]==isEqualTo) {
            path=[self implicitExact:[(ImplicitEquation *)equation implicitValues]];
        } else {
            path=[self implicit:[(ImplicitEquation *)equation implicitFunction] relationship:[equation.functionString relationship]];
        }
    }
    if (equation.displayInfo) {
        [paths addObjectsFromArray:[self displayInfoForEquation:equation]];
    }
    if (path) {
        [paths addObject:path];
    }
    return [paths copy];
}

static CGRect cgrectMake(id rectangle) {
    return CGRectFromString(rectangle);
}

static id rectMake(CGRect cgrect) {
    return NSStringFromCGRect(cgrect);
}

- (void)drawRect:(CGRect)rect
{
    [self.grid stroke];
    [self.axes stroke];
    
    for (UIBezierPath *path in self.fastGraphs) {
        [path stroke];
    }
    for (UIBezierPath *path in self.slowGraphs) {
        [path stroke];
    }
    NSMutableArray *rectanglesDrawn = [NSMutableArray array];
    for (id rectangle in self.labels) {
        CGRect rect = cgrectMake(rectangle);
        
        BOOL shouldDraw = YES;
        for (id rectangleDrawn in rectanglesDrawn) {
            CGRect compareRect = cgrectMake(rectangleDrawn);
            shouldDraw=shouldDraw&&(!CGRectIntersectsRect(compareRect, rect));
        }
        
        if (shouldDraw) {
            NSString *labelString = [self.labels objectForKey:rectangle];
            [labelString drawInRect:rect withFont:[self.class labelFont]];
            [rectanglesDrawn addObject:rectangle];
        }
    }
}


#pragma mark - Axes

- (UIBezierPath *)axes {
    UIBezierPath *axes=[UIBezierPath bezierPath];
    axes.color=[UIColor blackColor];
    [axes setLineWidth:1/self.contentScaleFactor];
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
    
    [axes moveToPoint:CGPointMake(xMin, [self yInBoundsFromGraphY:0])];
    [axes addLineToPoint:CGPointMake(xMax, [self yInBoundsFromGraphY:0])];
    [axes moveToPoint:CGPointMake([self xInBoundsFromGraphX:0], yMin)];
    [axes addLineToPoint:CGPointMake([self xInBoundsFromGraphX:0], yMax)];
    //want xincrement and yincrement to be like .00001, .0005, 5, 1000, or 50000
    
    double xinbounds = [self xInBoundsFromGraphX:0];
    for (NSNumber *number in [self yTicks]) {//along y axis
        double y=[number doubleValue];
        double yinbounds = [self yInBoundsFromGraphY:y];
        [axes moveToPoint:CGPointMake(xinbounds-tickPixels, yinbounds)];
        [axes addLineToPoint:CGPointMake(xinbounds+tickPixels, yinbounds)];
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
        [axes moveToPoint:CGPointMake(xinbounds, yinbounds-tickPixels)];
        [axes addLineToPoint:CGPointMake(xinbounds, yinbounds+tickPixels)];
        NSString *tickTitle = [xrounder stringFromNumber:number];
        CGSize sizeOfText = [tickTitle sizeWithFont:font];
        CGPoint pointForTickTitle = CGPointMake(xinbounds-sizeOfText.width/2, yinbounds+tickPixels);
        double maximumY = self.bounds.size.height-sizeOfText.height;
        if (pointForTickTitle.y<0) {
            pointForTickTitle.y=0;
        } else if (pointForTickTitle.y>maximumY) {
            pointForTickTitle.y=maximumY;
        }
        [tickTitle drawAtPoint:pointForTickTitle withFont:font];//have to do this when drawing, can't store
    }
    
    return axes;
}

- (double)yTickScale {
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

- (double)xTickScale {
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
    double yincrement = [self yTickScale];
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
    double xincrement = [self xTickScale];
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

- (UIBezierPath *)grid {
    if (!_grid) {
        _grid = [UIBezierPath bezierPath];
        [_grid setLineWidth:1/self.contentScaleFactor];
        _grid.color = [UIColor colorWithWhite:.8 alpha:1];
        
        double xMin = [self xInBoundsFromGraphX:_xMin];
        double xMax = [self xInBoundsFromGraphX:_xMax];
        double yMin = [self yInBoundsFromGraphY:_yMin];
        double yMax = [self yInBoundsFromGraphY:_yMax];
        
        for (NSNumber *xTick in [self xTicks]) {
            double x = [xTick doubleValue];
            double xInBounds = [self xInBoundsFromGraphX:x];
            [_grid moveToPoint:CGPointMake(xInBounds, yMin)];
            [_grid addLineToPoint:CGPointMake(xInBounds, yMax)];
        }
        
        for (NSNumber *yTick in [self yTicks]) {
            double y = [yTick doubleValue];
            double yInBounds = [self yInBoundsFromGraphY:y];
            [_grid moveToPoint:CGPointMake(xMin, yInBounds)];
            [_grid addLineToPoint:CGPointMake(xMax, yInBounds)];
        }
    }
    return _grid;
}

@end


@implementation MockPinchGestureRecognizer

- (UIGestureRecognizerState)state {return UIGestureRecognizerStateEnded;}
@synthesize location;
- (CGPoint)locationInView:(UIView *)view {return self.location;}
@synthesize scale=_scale;

@end