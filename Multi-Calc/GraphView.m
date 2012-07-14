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

@interface GraphView()

- (void)recalcDrawingValues;

@end

@implementation GraphView

@synthesize equations=_equations;

- (void)reloadEquations {
    _equations=nil;
}

- (NSArray *)equations {
    if (!_equations) {
        if (self.updatesFast) {
            _equations=[[self.brain graphEquations] filter:^BOOL(Equation * equation){
                return (BOOL)[equation fast];
            }];
        } else {
            _equations=[[self.brain graphEquations] filter:^BOOL(Equation *equation) {
                return (BOOL)![equation fast];
            }];
        }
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

- (id)initWithFrame:(CGRect)frame {
    self=[super initWithFrame:frame];
    if (self) {
        _xScale=.5;
        _yScale=.5;
        _graphOrigin=CGPointMake(self.bounds.size.width/2, self.bounds.size.height/2);
        [self recalcDrawingValues];
        self.backgroundColor=[UIColor clearColor];
    }
    return self;
}

- (id)initWithCoder:(NSCoder *)aDecoder {
    self = [super initWithCoder:aDecoder];
    _xScale=.5;
    _yScale=.5;
    _graphOrigin=CGPointMake(self.bounds.size.width/2, self.bounds.size.height/2);
    [self recalcDrawingValues];
    self.backgroundColor=[UIColor clearColor];
    return self;
}

@synthesize tMax=_tMax, tMin=_tMin, tStep=_tStep;

@synthesize thetaMax=_thetaMax, thetaMin=_thetaMin, thetaStep=_thetaStep;

@synthesize brain=_brain;

- (void)recalcDrawingValues{
    _conversionFactorGraphUnitsXPerBoundUnit= (10/_xScale) / self.bounds.size.width;
    _conversionFactorGraphUnitsYPerBoundUnit= (10/_yScale) / self.bounds.size.height;
    _conversionFactorBoundUnitsPerGraphUnitX = self.bounds.size.width/(10/_xScale);
    _conversionFactorBoundUnitsPerGraphUnitY = self.bounds.size.height/(10/_yScale);
    
    float originXDistance = _graphOrigin.x;
    _xMin= -1*originXDistance*_conversionFactorGraphUnitsXPerBoundUnit;
    
    float originXDistanceFromMaxBounds = self.bounds.size.width-originXDistance;
    _xMax= originXDistanceFromMaxBounds*_conversionFactorGraphUnitsXPerBoundUnit;
    
    float originYDistanceFromMinBounds=_graphOrigin.y;
    _yMax=originYDistanceFromMinBounds*_conversionFactorGraphUnitsYPerBoundUnit;
    
    float originYDistanceFromMaxBounds= self.bounds.size.height-originYDistanceFromMinBounds;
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

- (void)drawVerticalAsymptoteAtX:(CGFloat)x inContext:(CGContextRef)context {
    //UIGraphicsPushContext(context);
    CGContextSaveGState(context);
    CGContextStrokePath(context);
    CGContextBeginPath(context);
    CGFloat dashArray[]={4,6};
    CGContextSetLineDash(context, 3, dashArray, 2);
    CGContextMoveToPoint(context, x, [self yInBoundsFromGraphY:_yMax]);
    CGContextAddLineToPoint(context, x, [self yInBoundsFromGraphY:_yMin]);
    CGContextStrokePath(context);
    CGContextBeginPath(context);
    CGContextRestoreGState(context);
    //UIGraphicsPopContext();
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
                    [self drawVerticalAsymptoteAtX:(CGFloat)point.x inContext:context];
                    CGContextMoveToPoint(context, point.x, [self yInBoundsFromGraphY:_yMax]);
                } else {//jumped from top to bottom
                    CGContextAddLineToPoint(context, point.x, [self yInBoundsFromGraphY:_yMax]);
                    [self drawVerticalAsymptoteAtX:(CGFloat)point.x inContext:context];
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

- (int)precision {//as high as possible to maintain accuracy
    //if ten, good to nearest .00001
    //double xStep = self.xStep;
    //NSLog(@"X Step %g", xStep);
    return 6;
}

- (void)drawImplicitExact:(RootImplicit)implicit inContext:(CGContextRef)context {
    UIGraphicsPushContext(context);
    CGContextBeginPath(context);
    double pixel = 1/self.contentScaleFactor;
    void(^drawPixel)(double x, double y) = ^(double x, double y) {
        CGContextAddRect(context, CGRectMake([self xInBoundsFromGraphX:x], [self yInBoundsFromGraphY:y], pixel, pixel));
    };
    double xMax = self.xMax;
    double xStep = self.xStep;
    //960 vertical pixels
    double yStep = self.yStep*95;//only need 10 per xStep
    int precision = [self precision];
    double maxY = (_yMax+yStep);//don't want to cut off at top
    double yMin = _yMin;
    for (double x = _xMin; x<=xMax; x+=xStep) {
        for (double guess=yMin; guess<=maxY; guess+=yStep) {
            double y = implicit(x, guess, precision);
            if (y!=NIL_VALUE) {
                drawPixel(x,y);
            }
        }
    }
    CGContextStrokePath(context);
    UIGraphicsPopContext();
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
        if ([equation.functionString relationship]==isEqualTo) {
            [self drawImplicitExact:equation.implicitValues inContext:context];
        } else {
            [self drawImplicit:equation.implicitFunction relationship:[equation.functionString relationship] inContext:context];
        }
    }
}

// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect
{
    CGContextRef context = UIGraphicsGetCurrentContext();
    CGContextSetLineWidth(context, 1/self.contentScaleFactor);
    [[UIColor blackColor] setStroke];
    
    for (Equation *equation in self.equations) {
        [self drawEquation:equation inContext:context];
    }
}


@end