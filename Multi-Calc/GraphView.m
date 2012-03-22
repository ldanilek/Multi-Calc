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
        self.graphOrigin=CGPointMake(self.graphOrigin.x+translation.x, self.graphOrigin.y+translation.y);
        [pan setTranslation:CGPointZero inView:self];
    }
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
        if (tap.numberOfTouches==1) {
            self.scale*=2;
        } else {
            self.scale/=.5;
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

- (id)initWithCoder:(NSCoder *)aDecoder {
    self = [super initWithCoder:aDecoder];
    _scale=.543212345;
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
            if (dividedByTwo>widthInWhich1TickMarkShouldBe) {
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

- (void)drawAxesInContext:(CGContextRef)context
{
    UIFont *font = [UIFont systemFontOfSize:10];
    double tickPixels = 4;
    double xincrement = [self xScale];
    double yincrement = [self yScale];
    double xPrecision = [self xPrecision];
    double yPrecision = [self yPrecision];
    NSNumberFormatter *xrounder = [[NSNumberFormatter alloc] init];
    xrounder.maximumFractionDigits=xPrecision;
    NSNumberFormatter *yrounder = [[NSNumberFormatter alloc] init];
    yrounder.maximumFractionDigits=yPrecision;
    
    UIGraphicsPushContext(context);
    CGContextBeginPath(context);
    
    CGContextMoveToPoint(context, [self xInBoundsFromGraphX:_xMin], [self yInBoundsFromGraphY:0]);
    CGContextAddLineToPoint(context, [self xInBoundsFromGraphX:_xMax], [self yInBoundsFromGraphY:0]);
    CGContextMoveToPoint(context, [self xInBoundsFromGraphX:0], [self yInBoundsFromGraphY:_yMin]);
    CGContextAddLineToPoint(context, [self xInBoundsFromGraphX:0], [self yInBoundsFromGraphY:_yMax]);
    //want xincrement and yincrement to be like .00001, .0005, 5, 1000, or 50000
    
    NSMutableArray *yTicks = [NSMutableArray arrayWithObjects:[NSNumber numberWithDouble:0], nil];
    for (double n=yincrement; n<=self.yMax; n+=yincrement) {
        [yTicks addObject:[NSNumber numberWithDouble:n]];
    }
    for (double n=-1*yincrement; n>=_yMin; n-=yincrement) {
        [yTicks addObject:[NSNumber numberWithDouble:n]];
    }
    for (NSNumber *number in yTicks) {
        double y=[number doubleValue];
        double yinbounds = [self yInBoundsFromGraphY:y];
        double xinbounds = [self xInBoundsFromGraphX:0];
        CGContextMoveToPoint(context, xinbounds-tickPixels, yinbounds);
        CGContextAddLineToPoint(context, xinbounds+tickPixels, yinbounds);
        CGPoint pointForTickTitle = CGPointMake(xinbounds-tickPixels-8*yPrecision, yinbounds-7);
        [[yrounder stringFromNumber:number] drawAtPoint:pointForTickTitle withFont:font];
    }
    
    
    NSMutableArray *xTicks = [NSMutableArray arrayWithObjects:[NSNumber numberWithDouble:0], nil];
    for (double n=xincrement; n<=self.xMax; n+=xincrement) {
        [xTicks addObject:[NSNumber numberWithDouble:n]];
    }
    for (double n=-1*xincrement; n>=self.xMin; n-=xincrement) {
        [xTicks addObject:[NSNumber numberWithDouble:n]];
    }
    for (NSNumber *number in xTicks) {
        double x = [number doubleValue];
        double xinbounds = [self xInBoundsFromGraphX:x];
        double yinbounds = [self yInBoundsFromGraphY:0];
        CGContextMoveToPoint(context, xinbounds, yinbounds-tickPixels);
        CGContextAddLineToPoint(context, xinbounds, yinbounds+tickPixels);
        CGPoint pointForTickTitle = CGPointMake(xinbounds-2*xPrecision, yinbounds+tickPixels);
        [[xrounder stringFromNumber:number] drawAtPoint:pointForTickTitle withFont:font];
    }
    
    CGContextStrokePath(context);
    UIGraphicsPopContext();
}

- (void)drawPolar:(Function)polar inContext:(CGContextRef)context {
    UIGraphicsPushContext(context);
    CGContextBeginPath(context);
    
    double previousR = polar(_thetaMin);
    Polar initialPolarCoordinate;
    initialPolarCoordinate.r=previousR;
    initialPolarCoordinate.theta=_thetaMin;
    Cartesian initialCartesian = [_brain cartesianCoordinateFromPolarCoordinate:initialPolarCoordinate];
    CGContextMoveToPoint(context, [self xInBoundsFromGraphX:initialCartesian.x], [self yInBoundsFromGraphY:initialCartesian.y]);
    for (double theta=_thetaMin; theta<=_thetaMax; theta+=_thetaStep) {
        double r=polar(theta);
        Polar polarCoordinate;
        polarCoordinate.r=r;
        polarCoordinate.theta=theta;
        Cartesian cartesian = [_brain cartesianCoordinateFromPolarCoordinate:polarCoordinate];
        BOOL badRadius = (r==NIL_VALUE)||(previousR==NIL_VALUE);
        if (badRadius) {
            CGContextMoveToPoint(context, [self xInBoundsFromGraphX:cartesian.x], [self yInBoundsFromGraphY:cartesian.y]);
        } else {
            CGContextAddLineToPoint(context, [self xInBoundsFromGraphX:cartesian.x], [self yInBoundsFromGraphY:cartesian.y]);
        }
        previousR=r;
    }
    
    CGContextStrokePath(context);
    UIGraphicsPopContext();
}

- (void)drawFunction:(Function)function inContext:(CGContextRef)context {
    UIGraphicsPushContext(context);
    CGContextBeginPath(context);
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
    double previousY = function(_xMin);
    CGContextMoveToPoint(context, [self xInBoundsFromGraphX:_xMin], [self yInBoundsFromGraphY:previousY]);
    for (double x=_xMin; x<=_xMax; x+=_xStep) {
        double y=function(x);
        BOOL badValue = previousY==NIL_VALUE||y==NIL_VALUE;
        BOOL tooFarToDraw = tooFarAway(y, previousY);
        if (badValue||tooFarToDraw) {
            CGContextMoveToPoint(context, [self xInBoundsFromGraphX:x], [self yInBoundsFromGraphY:y]);
        } else {
            CGContextAddLineToPoint(context, [self xInBoundsFromGraphX:x], [self yInBoundsFromGraphY:y]);
        }
        previousY=y;
    }
    
    CGContextStrokePath(context);
    UIGraphicsPopContext();
}

- (void)drawParametricX:(Function)xFunction Y:(Function)yFunction inContext:(CGContextRef)context {
    UIGraphicsPushContext(context);
    CGContextBeginPath(context);
    
    double previousX = xFunction(_tMin);
    double previousY = yFunction(_tMin);
    CGContextMoveToPoint(context, [self xInBoundsFromGraphX:previousX], [self yInBoundsFromGraphY:previousY]);
    for (double t=_tMin; t<=_tMax; t+=_tStep) {
        double x=xFunction(t);
        double y=yFunction(t);
        BOOL badPoint=(x==NIL_VALUE)||(previousX==NIL_VALUE)||(y==NIL_VALUE)||(previousY==NIL_VALUE);
        if (badPoint) {
            CGContextMoveToPoint(context, [self xInBoundsFromGraphX:x], [self yInBoundsFromGraphY:y]);
        } else {
            CGContextAddLineToPoint(context, [self xInBoundsFromGraphX:x], [self yInBoundsFromGraphY:y]);
        }
        previousX=x;
        previousY=y;
    }
    
    CGContextStrokePath(context);
    UIGraphicsPopContext();
}

- (void)drawEquation:(Equation *)equation inContext:(CGContextRef)context//only called for polar and function
{
    [equation.color setStroke];
    if (equation.type==EquationTypeFunction) {
        [self drawFunction:(Function)equation.function inContext:context];
    } else if (equation.type==EquationTypeParametric) {
        [self drawParametricX:equation.function Y:equation.functionY inContext:context];
    } else if (equation.type==EquationTypePolar) {
        [self drawPolar:equation.function inContext:context];
    }
}

// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect
{
    if (_scale==.543212345||!_scale) {
        _scale=[self.brain.delegate valueForSettingTitle:@"Scale"];
        [self recalcDrawingValues];
    }
    CGContextRef context = UIGraphicsGetCurrentContext();
    CGContextSetLineWidth(context, 1/self.contentScaleFactor);
    [[UIColor blackColor] setStroke];
    [self drawAxesInContext:context];
    
    for (Equation *equation in self.equations) {
        [self drawEquation:equation inContext:context];
    }
}


@end