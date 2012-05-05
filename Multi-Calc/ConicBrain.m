//
//  ConicBrain.m
//  Multi-Calc
//
//  Created by Lee Danilek on 4/4/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "ConicBrain.h"

@implementation ConicBrain
@synthesize asymptote1, asymptote2;
@synthesize typeGiven;

@synthesize distanceToVertex;
@synthesize distanceToFocus;
@synthesize distanceToCovertex;
@synthesize orientation;

@synthesize vertex1;
@synthesize vertex2;
@synthesize coVertex1;
@synthesize coVertex2;
@synthesize focus1;
@synthesize focus2;
@synthesize directrix=_directrix;

@synthesize inputTitles=_inputTitles;
@synthesize outputTitles=_outputTitles;

@synthesize A,B,C,D,E,F;
@synthesize conicType;
@synthesize center;

- (ConicBrain *)rotatedAngle:(double)angleInRadians {
    double newA = self.A.value*cos(angleInRadians)*cos(angleInRadians) + self.B.value*cos(angleInRadians)*sin(angleInRadians) + self.C.value*sin(angleInRadians)*sin(angleInRadians);
    double newB = self.B.value*cos(2*angleInRadians) + (self.C.value-self.A.value)*sin(2*angleInRadians);
    double newC = self.C.value*cos(angleInRadians)*cos(angleInRadians) - self.B.value*cos(angleInRadians)*sin(angleInRadians) + self.A.value*sin(angleInRadians)*sin(angleInRadians);
    double newD = self.D.value*cos(angleInRadians) + self.E.value*sin(angleInRadians);
    double newE = self.E.value*cos(angleInRadians) - self.D.value*sin(angleInRadians);
    double newF = self.F.value;
    NSString *aString = [NSString stringWithFormat:@"%g", newA];
    NSString *bString = [NSString stringWithFormat:@"%g", newB];
    NSString *cString = [NSString stringWithFormat:@"%g", newC];
    NSString *dString = [NSString stringWithFormat:@"%g", newD];
    NSString *eString = [NSString stringWithFormat:@"%g", newE];
    NSString *fString = [NSString stringWithFormat:@"%g", newF];
    NSArray *newInputs = [NSArray arrayWithObjects:aString, bString, cString, dString, eString, fString, @"", @"", @"", @"", @"", @"", @"", @"", @"", @"", @"", @"", @"", @"", @"", nil];
    ConicBrain *rotated = [[ConicBrain alloc] init];
    rotated.inputs=newInputs;
    [rotated compute];
    return rotated;
}

- (double)angleToRotateOntoAxis {
    if (self.B.value) {
        double cot2a=(self.A.value-self.C.value)/self.B.value;
        double tan2a=1/cot2a;
        double aTimes2=atan(tan2a);
        double angle = aTimes2/2;
        return angle;
    }
    return 0;
}

- (ConicBrain *)conicRotatedToGetBToEqualZero {//will return nil if B==0 already otherwise return calculated brain
    if (self.B.value) {//cot(2a)=(A-C)/B
        double angle = [self angleToRotateOntoAxis];
        return [self rotatedAngle:angle];
    } else {
        return nil;
    }
}

- (NSArray *)stringEquationsOfConic {
    if (self.C.value) {
        NSString * a = [NSString stringWithFormat:@"(%g)", self.C.value];
        NSString * b = [NSString stringWithFormat:@"(%gx+%g)", self.B.value,self.E.value];
        NSString * c = [NSString stringWithFormat:@"(%g*x^2+%g*x+%g)",self.A.value,self.D.value,self.F.value];
        NSString *firstEquationString = [NSString stringWithFormat:@"(-1*%@+sqrt(%@^2-4*%@*%@))/(2*%@)",b,b,a,c,a];
        NSString *secondEquationString = [NSString stringWithFormat:@"(-1*%@-sqrt(%@^2-4*%@*%@))/(2*%@)",b,b,a,c,a];
        return [NSArray arrayWithObjects:firstEquationString, secondEquationString, nil];
    } else {
        NSString *numerator = [NSString stringWithFormat:@"%gx^2+%gx+%g", -1*self.A.value, -1*self.D.value, -1*self.F.value];//negative because subtracting over
        NSString *denominator = [NSString stringWithFormat:@"%gx+%g", self.B.value, self.E.value];//positive because dividing over
        NSString *equationString = [NSString stringWithFormat:@"(%@)/(%@)", numerator, denominator];
        return [NSArray arrayWithObject:equationString];
    }
}

- (NSArray *)conicEquations {
    UIColor *conicColor= [UIColor colorWithRed:0 green:.3 blue:1 alpha:1];
    NSMutableArray *conics = [NSMutableArray array];
    for (NSString *equationString in [self stringEquationsOfConic]) {
        Equation *equation = [[Equation alloc] initWithFunction:equationString variable:@"x"];
        equation.color=conicColor;
        equation.domainIncrement=1.0/3.0;//one graph point every 1/3 pixel
        [conics addObject:equation];
    }
    NSString *implicitEquationString = [NSString stringWithFormat:@"%gx^2+%gxy+%gy^2+%gx+%gy+%g=0", self.A.value, self.B.value, self.C.value, self.D.value, self.E.value, self.F.value];
    Equation *equation = [[Equation alloc] initWithFunction:implicitEquationString variable:@"y"];
    equation.type=EquationTypeImplicit;
    equation.color=conicColor;
    [conics addObject:equation];
    return [conics copy];
}

@synthesize slope=_slope;

- (NSArray *)extraEquationsToGraph {//directric, asymptote
    NSMutableArray *extraEquations = [[NSMutableArray alloc] init];
    if (self.directrix) {
        [extraEquations addObject:self.directrix];
    }
    if (self.conicType==ConicHyperbola) {
        if (self.asymptote1) {
            [extraEquations addObject:self.asymptote1];
        }
        if (self.asymptote2) {
            [extraEquations addObject:self.asymptote2];
        }
    }
    if (nonBlankGoodCoordinate(self.focus1)) {
        Equation *focusEquation = [[Equation alloc] initWithFunction:[NSString stringWithFormat:@"%g", self.focus1.x.value] variable:@"t"];
        focusEquation.type=EquationTypeParametric;
        focusEquation.functionYString=[NSString stringWithFormat:@"%g", self.focus1.y.value];
        focusEquation.color=[UIColor redColor];
        [extraEquations addObject:focusEquation];//doesn't work
    }
    return [extraEquations copy];
}

- (NSArray *)equationsForGraphing {
    [self compute];
    NSArray *conicEquations = [self conicEquations];
    NSArray *extraEquations = [self extraEquationsToGraph];
    return [conicEquations arrayByAddingObjectsFromArray:extraEquations];
}

- (NSString *)expandedForm {
    NSMutableString *expanded = [NSMutableString string];
    if (self.A.value) {
        [expanded appendFormat:@"%gx²+", self.A.value];
    }
    if (self.B.value) {
        [expanded appendFormat:@"%gxy+", self.B.value];
    }
    if (self.C.value) {
        [expanded appendFormat:@"%gy²+", self.C.value];
    }
    if (self.D.value) {
        [expanded appendFormat:@"%gx+", self.D.value];
    }
    if (self.E.value) {
        [expanded appendFormat:@"%gy+", self.E.value];
    }
    if (self.F.value) {
        [expanded appendFormat:@"%g+", self.F.value];
    }
    while ([expanded containsString:@"+-"]) {
        [expanded replaceCharactersInRange:[expanded rangeOfString:@"+-"] withString:@"-"];
    }
    
    return [[[expanded deleteLastCharacter] stringByReplacingOccurrencesOfString:@"+1x" withString:@"+x"] stringByAppendingString:@"=0"];
}

- (NSString *)standardForm {
    NSString *standardForm = @"";
    if (self.orientation==OrientationSkew) {
        return @"Rotated Equation";
    }
    switch (self.conicType) {
        case ConicEllipse:
            if (self.orientation==OrientationLeftRight) {
                standardForm= [NSString stringWithFormat:@"(x-%g)²/%g + (y-%g)²/%g = 1", self.center.x.value, self.distanceToVertex*self.distanceToVertex, self.center.y.value, self.distanceToCovertex*self.distanceToCovertex];
            } else {
                standardForm= [NSString stringWithFormat:@"(y-%g)²/%g + (x-%g)²/%g = 1", self.center.y.value, self.distanceToVertex*self.distanceToVertex, self.center.x.value, self.distanceToCovertex*self.distanceToCovertex];
            }
            break;
            
        case ConicHyperbola:
            if (self.orientation==OrientationLeftRight) {
                standardForm= [NSString stringWithFormat:@"(x-%g)²/%g - (y-%g)²/%g = 1", self.center.x.value, self.distanceToVertex*self.distanceToVertex, self.center.y.value, self.distanceToCovertex*self.distanceToCovertex];
            } else {
                standardForm= [NSString stringWithFormat:@"(y-%g)²/%g - (x-%g)²/%g = 1", self.center.y.value, self.distanceToVertex*self.distanceToVertex, self.center.x.value, self.distanceToCovertex*self.distanceToCovertex];
            }
            break;
            
        case ConicParabola:
            if (self.orientation==OrientationLeftRight) {
                standardForm=[NSString stringWithFormat:@"(y-%g)²=4*%g(x-%g)", self.center.y.value, self.distanceToFocus, self.center.x.value];
            } else {
                standardForm=[NSString stringWithFormat:@"(x-%g)²=4*%g(y-%g)", self.center.x.value, self.distanceToFocus, self.center.y.value];
            }
            break;
            
        default:
            standardForm=@"";
            break;
    }
    standardForm=[standardForm stringByReplacingOccurrencesOfString:@"--" withString:@"+"];
    standardForm=[standardForm stringByReplacingOccurrencesOfString:@"+-" withString:@"-"];
    standardForm=[standardForm stringByReplacingOccurrencesOfString:@"*1y" withString:@"y"];
    standardForm=[standardForm stringByReplacingOccurrencesOfString:@"*1x" withString:@"x"];
    standardForm=[standardForm stringByReplacingOccurrencesOfString:@"(x-0)" withString:@"x"];
    standardForm=[standardForm stringByReplacingOccurrencesOfString:@"(x+0)" withString:@"x"];
    standardForm=[standardForm stringByReplacingOccurrencesOfString:@"(y-0)" withString:@"y"];
    standardForm=[standardForm stringByReplacingOccurrencesOfString:@"(y+0)" withString:@"y"];
    return standardForm;
}

- (BOOL)directrixIsHorizontalOrVertical {
    if (!self.directrix) {
        return NO;
    }
    return self.directrix.function(2)==self.directrix.function(-300);
}

- (void)loadEquationFromInput:(int)inputIndex {
    NSString *equationString = [self.inputs objectAtIndex:inputIndex];
    if (!equationString.length) {
        self.directrix=nil;
        return;
    }
    Equation *equation;
    if ([[equationString lowercaseString] hasPrefix:@"x="]) {
        equationString=[[equationString lowercaseString] deleteSubstring:@"x="];
        equation=[[Equation alloc] initWithFunction:equationString variable:@"t"];
        equation.functionYString=@"t";
        equation.type=EquationTypeParametric;//should be by default anyway, but just to make sure
    } else {
        equationString=[[equationString lowercaseString] deleteSubstring:@"y="];
        equation=[[Equation alloc] initWithFunction:equationString variable:@"x"];
    }
    self.directrix=equation;
}

- (void)loadInputs {
    self.A = [self analyzeExpressionInput:0];
    self.B = [self analyzeExpressionInput:1];
    self.C = [self analyzeExpressionInput:2];
    self.D = [self analyzeExpressionInput:3];
    self.E = [self analyzeExpressionInput:4];
    self.F = [self analyzeExpressionInput:5];
    self.center = [self analyzeCoordinateInput:6];
    self.vertex1=[self analyzeCoordinateInput:7];
    self.vertex2=[self analyzeCoordinateInput:8];
    self.coVertex1=[self analyzeCoordinateInput:9];
    self.coVertex2=[self analyzeCoordinateInput:10];
    self.focus1=[self analyzeCoordinateInput:11];
    self.focus2=[self analyzeCoordinateInput:12];
    [self loadEquationFromInput:(int)13];
    self.distanceToVertex=[self analyzeExpressionInput:14].value;
    self.distanceToCovertex=[self analyzeExpressionInput:15].value;
    self.distanceToFocus=[[self.inputs objectAtIndex:16] analyzeExpression].value;
    [self conicTypeForString:[self.inputs objectAtIndex:17]];
    [self orientationForString:[self.inputs objectAtIndex:18]];
    self.eccentricity=[[self.inputs objectAtIndex:19] analyzeExpression].value;
    self.slope=[[self.inputs objectAtIndex:20] analyzeExpression].value;
    if (self.slope<0) {
        self.slope*=-1;
    }
}

- (BOOL)inputsGood {
	if (!GoodValue(self.A)||!GoodValue(self.B)||!GoodValue(self.C)||!GoodValue(self.D)||!GoodValue(self.E)||!GoodValue(self.F)) {
        self.outputs=[NSArray arrayWithObjects:@"Invalid", nil];
        return NO;
    }
	return YES;
}

- (void)orientationForString:(NSString *)string {
    string=[string lowercaseString];
    if ([string containsString:@"left"]||[string containsString:@"right"]||[string containsString:@"side"]||[string containsString:@"horiz"]) {
        self.orientation=OrientationLeftRight;
    } else {
        self.orientation=OrientationUpDown;
    }
}

- (void)conicTypeForString:(NSString *)string {
    string = [string lowercaseString];
    if ([string containsString:@"hy"]) {
        self.typeGiven=YES;
        self.conicType=ConicHyperbola;
    } else if ([string containsString:@"el"]){
        self.typeGiven=YES;
        self.conicType=ConicEllipse;
    } else if ([string containsString:@"pa"]) {
        self.typeGiven=YES;
        self.conicType=ConicParabola;
    } else {
        self.typeGiven=NO;
        self.conicType=ConicPoint;
    }
}

- (NSString *)displayForConicType {
    switch (self.conicType) {
        case ConicHyperbola:
            return @"Hyperbola";
            break;
            
        case ConicEllipse:
            return @"Ellipse";
            break;
            
        case ConicParabola:
            return @"Parabola";
            break;
            
        case ConicLine:
            return @"Line";
            break;
            
        case ConicPoint:
            return @"Point";
            break;
            
        default:
            return @"Unknown";
            break;
    }
}

- (void)calculateTypeFromEquation {
    double discriminant = self.B.value*self.B.value-4*self.A.value*self.C.value;
    if (discriminant>0) {
        self.conicType=ConicHyperbola;
    } else if (discriminant<0) {
        self.conicType=ConicEllipse;
    } else {
        if (!self.B.value&&!self.C.value&&!self.A.value) {
            if (self.D.value||self.E.value) {
                self.conicType=ConicLine;
            } else {
                self.conicType=ConicPoint;
            }
        } else {
            self.conicType=ConicParabola;
        }
    } 
}

static double distanceBetweenPoints(ThreeD point1, ThreeD point2) {
    return SquareRoot(Add(Power(Subtract(point1.x,point2.x), value(2)), Power(Subtract(point1.y, point2.y), value(2)))).value;
}

- (BOOL)shouldCalculateEquation {
    BOOL givenEquation = (nonBlankGoodValue(self.A)||nonBlankGoodValue(self.B)||nonBlankGoodValue(self.C)||nonBlankGoodValue(self.D)||nonBlankGoodValue(self.E)||nonBlankGoodValue(self.F));
    return !givenEquation;
}

- (void)calculateTypeFromAttributes {
    if (nonBlankGoodCoordinate(self.vertex2)||nonBlankGoodCoordinate(self.coVertex1)||nonBlankGoodCoordinate(self.coVertex2)||nonBlankGoodCoordinate(self.focus2)||self.distanceToVertex||self.distanceToCovertex) {
        if (nonBlankGoodCoordinate(self.center)&&nonBlankGoodCoordinate(self.vertex1)) {
            self.distanceToVertex = distanceBetweenPoints(self.center, self.vertex1);
        } else if (nonBlankGoodCoordinate(self.center)&&nonBlankGoodCoordinate(self.vertex2)) {
            self.distanceToVertex   = distanceBetweenPoints(self.center, self.vertex2);
        }
        if (distanceToVertex&&distanceToCovertex) {
            if (self.distanceToVertex>self.distanceToCovertex) {
                
            }
        }
        
    } else if (nonBlankGoodCoordinate(self.vertex1)||nonBlankGoodCoordinate(self.focus1)||self.directrix.functionString.length) {
        self.conicType=ConicParabola;
    }
}

static ThreeD Midpoint(ThreeD first, ThreeD second) {
    NumberValue(^average)(NumberValue, NumberValue) = ^(NumberValue value1, NumberValue value2) {
        return Divide(Add(value1, value2), value(2));
    };
    return ThreeDCoordinate(average(first.x,second.x), average(first.y,second.y), average(first.z,second.z));
}

static ThreeD ReflectPointOverPoint(ThreeD first, ThreeD second) {
    NumberValue(^valueCommaAverage)(NumberValue, NumberValue) = ^(NumberValue value, NumberValue average) {
        NumberValue difference = Subtract(value, average);
        return Subtract(average, difference);
    };
    return ThreeDCoordinate(valueCommaAverage(first.x, second.x), valueCommaAverage(first.y, second.y), valueCommaAverage(first.z, second.z));
}

- (void)calculateEquationFromInputs {
    if (!self.typeGiven)[self calculateTypeFromAttributes];
    
    for (int n=0; n<20; n++) {
        if (self.distanceToVertex&&self.distanceToCovertex&&self.conicType==ConicHyperbola&&nonBlankGoodCoordinate(self.center)) {//calculate asymptotes
            if (self.orientation==OrientationUpDown) {
                self.slope=self.distanceToVertex/self.distanceToCovertex;
            } else {
                self.slope=self.distanceToCovertex/self.distanceToVertex;
            }
            double h=self.center.x.value;
            double k = self.center.y.value;//y-k=slope(x-h)
            NSString *equation = [NSString stringWithFormat:@"%g(x-%g)+%g", self.slope, h, k];
            Equation *oneAsymptote = [[Equation alloc] initWithFunction:equation variable:@"x"];
            self.slope*=-1;
            equation = [NSString stringWithFormat:@"%g(x-%g)+%g", self.slope, h, k];
            Equation *twoAsymptote = [[Equation alloc] initWithFunction:equation variable:@"x"];
            UIColor *asymptoteColor = [UIColor colorWithRed:.6 green:.6 blue:.6 alpha:.5];
            oneAsymptote.color=asymptoteColor;
            twoAsymptote.color=asymptoteColor;
            self.asymptote1=oneAsymptote;
            self.asymptote2=twoAsymptote;
        }
        if (nonBlankGoodCoordinate(self.vertex1)&&nonBlankGoodCoordinate(self.focus1)&&self.conicType==ConicParabola) {
            if (self.vertex1.x.value==self.focus1.x.value) {
                self.orientation=OrientationUpDown;
                double p = self.focus1.y.value-self.vertex1.y.value;
                self.distanceToFocus=p;
                double k = self.vertex1.y.value;
                [self setHorizontalDirectrix:k-p];
            } else {
                self.orientation=OrientationLeftRight;
                double p = self.focus1.x.value-self.vertex1.x.value;
                self.distanceToFocus=p;
                double h = self.vertex1.x.value;
                [self setVerticalDirectrix:h-p];
            }
        }
        if (self.conicType==ConicParabola&&nonBlankGoodCoordinate(self.vertex1)&&self.directrix) {
            if (self.directrix.type==EquationTypeParametric) {//vertical directrix Left Right
                self.orientation=OrientationLeftRight;
                double directrixValue = self.directrix.function(2);
                double h = self.vertex1.x.value;//h-p=directrixValue
                double p = h-directrixValue;
                self.distanceToFocus=p;
                self.focus1=ThreeDCoordinate(value(h+p), value(self.vertex1.y.value), error(BlankInput));
            } else {
                self.orientation=OrientationUpDown;
                double directrixValue = self.directrix.function(2);
                double k = self.vertex1.y.value;//k-p=directrixvalue
                double p = k-directrixValue;
                self.distanceToFocus=p;
                self.focus1=ThreeDCoordinate(value(self.vertex1.x.value), value(k+p), error(BlankInput));
            }
        }
        if (self.conicType==ConicParabola&&nonBlankGoodCoordinate(self.focus1)&&self.directrix) {
            double directrixValue = self.directrix.function(2);
            if (self.directrix.type==EquationTypeParametric) {//left or right parabola
                self.orientation=OrientationLeftRight;
                ThreeD pointOnDirectrix= ThreeDCoordinate(value(directrixValue), value(self.focus1.y.value), error(BlankInput));
                self.vertex1=Midpoint(pointOnDirectrix, self.focus1);
                self.distanceToFocus=distanceBetweenPoints(self.focus1, self.vertex1);
            } else {
                self.orientation=OrientationUpDown;
                double directrixValue = self.directrix.function(2);
                ThreeD pointOnDirectrix = ThreeDCoordinate(value(self.focus1.x.value), value(directrixValue), error(BlankInput));
                self.vertex1=Midpoint(pointOnDirectrix, self.focus1);
                self.distanceToFocus=distanceBetweenPoints(self.vertex1, self.focus1);
            }
        }
        if (self.distanceToVertex&&self.distanceToCovertex&&self.conicType==ConicHyperbola) {
            if (self.orientation==OrientationUpDown) {
                self.slope=self.distanceToVertex/self.distanceToCovertex;
            } else {
                self.slope=self.distanceToCovertex/self.distanceToVertex;
            }
        }
        
        if (self.slope) {
            self.conicType=ConicHyperbola;
            if (self.orientation==OrientationUpDown) {//m=a/b
                if (self.distanceToVertex) {
                    self.distanceToCovertex=self.distanceToVertex/self.slope;
                }
                if (self.distanceToCovertex) {//m=a/b
                    self.distanceToVertex=self.distanceToCovertex*self.slope;
                }
            } else {//m=b/a
                if (self.distanceToVertex) {
                    self.distanceToCovertex=self.distanceToVertex*self.slope;
                }
                if (self.distanceToCovertex) {//m=b/a
                    self.distanceToVertex=self.distanceToCovertex/self.slope;
                }
            }
        }
        if (nonBlankGoodCoordinate(focus1)&&nonBlankGoodCoordinate(focus2)) {
            self.center = Midpoint(self.focus1, self.focus2);
            if (self.center.x.value==self.focus1.x.value) {
                self.orientation=OrientationUpDown;
            } else {
                self.orientation=OrientationLeftRight;
            }
            self.distanceToFocus=distanceBetweenPoints(self.center, self.focus1);
        }
        BOOL given1Vertex = nonBlankGoodCoordinate(self.vertex1);
        BOOL given2Vertex = nonBlankGoodCoordinate(self.vertex2);
        if (given1Vertex&&given2Vertex) {
            self.center=Midpoint(self.vertex1, self.vertex2);
            if (self.center.x.value==self.vertex1.x.value) {
                self.orientation=OrientationUpDown;
            } else {
                self.orientation=OrientationLeftRight;
            }
            self.distanceToVertex=distanceBetweenPoints(self.center, self.vertex1);
        }
        if (nonBlankGoodCoordinate(self.coVertex1)&&nonBlankGoodCoordinate(self.coVertex2)) {
            self.center=Midpoint(self.coVertex1, self.coVertex2);
            if (self.center.y.value==self.coVertex1.y.value) {
                self.orientation=OrientationUpDown;
            } else {
                self.orientation=OrientationLeftRight;
            }
            self.distanceToCovertex=distanceBetweenPoints(self.center, self.coVertex1);
        }
        if (self.eccentricity&&self.distanceToVertex) {//find c given e and a e=c/a
            self.distanceToFocus=self.eccentricity*self.distanceToVertex;
        }
        if (self.eccentricity&&self.distanceToFocus) {
            self.distanceToVertex=self.distanceToFocus/self.eccentricity;
        }
        if (self.distanceToVertex&&self.distanceToFocus) {
            if (self.distanceToVertex>self.distanceToFocus) {
                self.conicType=ConicEllipse;
            } else {
                self.conicType=ConicHyperbola;
            }
        }
        if (self.distanceToVertex&&self.distanceToCovertex&&self.conicType==ConicEllipse) {
            self.distanceToFocus=sqrt(self.distanceToVertex*self.distanceToVertex-self.distanceToCovertex*self.distanceToCovertex);
        }
        if (self.distanceToVertex&&self.distanceToCovertex&&self.conicType==ConicHyperbola) {
            self.distanceToFocus=sqrt(self.distanceToVertex*self.distanceToVertex+self.distanceToCovertex*self.distanceToCovertex);
        }
        if (self.distanceToFocus&&self.distanceToVertex&&self.conicType==ConicEllipse) {
            self.distanceToCovertex=sqrt(self.distanceToVertex*self.distanceToVertex-self.distanceToFocus*self.distanceToFocus);
        }
        if (self.distanceToFocus&&self.distanceToVertex&&self.conicType==ConicHyperbola) {
            self.distanceToCovertex=sqrt(self.distanceToFocus*self.distanceToFocus-self.distanceToVertex*self.distanceToVertex);
        }
        if (self.distanceToCovertex&&self.distanceToFocus&&self.conicType==ConicEllipse) {
            self.distanceToVertex=sqrt(self.distanceToCovertex*self.distanceToCovertex+self.distanceToFocus*self.distanceToFocus);
        }
        if (self.distanceToCovertex&&self.distanceToFocus&&self.conicType==ConicHyperbola) {
            self.distanceToVertex=sqrt(self.distanceToFocus*self.distanceToFocus-self.distanceToCovertex*self.distanceToCovertex);
        }
        if (self.distanceToFocus&&self.distanceToVertex&&(self.conicType==ConicEllipse||self.conicType==ConicHyperbola)) {
            self.eccentricity=self.distanceToFocus/self.distanceToVertex;//e=c/a
        }
        if (nonBlankGoodCoordinate(self.vertex1)&&nonBlankGoodCoordinate(self.center)) {
            self.vertex2=ReflectPointOverPoint(self.vertex1, self.center);
        }
        if (nonBlankGoodCoordinate(self.vertex2)&&nonBlankGoodCoordinate(self.center)) {
            self.vertex1=ReflectPointOverPoint(self.vertex2, self.center);
        }
        if (nonBlankGoodCoordinate(self.focus1)&&nonBlankGoodCoordinate(self.center)) {
            self.focus2=ReflectPointOverPoint(self.focus1, self.center);
        }
        if (nonBlankGoodCoordinate(self.focus2)&&nonBlankGoodCoordinate(self.center)) {
            self.focus1=ReflectPointOverPoint(self.focus2, self.center);
        }
        if (nonBlankGoodCoordinate(self.coVertex1)&&nonBlankGoodCoordinate(self.center)) {
            self.coVertex2=ReflectPointOverPoint(self.coVertex1, self.center);
        }
        if (nonBlankGoodCoordinate(self.coVertex2)&&nonBlankGoodCoordinate(self.center)) {
            self.coVertex1=ReflectPointOverPoint(self.coVertex2, self.center);
        }
        
        if (nonBlankGoodCoordinate(self.center)&&self.distanceToVertex&&self.distanceToCovertex&&self.distanceToFocus) {
            double aSquared= self.distanceToVertex*self.distanceToVertex;
            double bSquared= self.distanceToCovertex*self.distanceToCovertex;
            if (self.conicType==ConicHyperbola) {
                bSquared*=-1;
            }
            if (self.orientation==OrientationLeftRight) {
                self.A=value(1/aSquared);
                self.C=value(1/bSquared);
                self.B=value(0);
                self.D=value((self.center.x.value*-2)/aSquared);
                self.E=value((self.center.y.value*-2)/bSquared);
                self.F=value((self.center.x.value*self.center.x.value)/aSquared+(self.center.y.value*self.center.y.value)/bSquared-1);
            } else {
                self.A=value(1/bSquared);
                self.B=value(0);
                self.C=value(1/aSquared);
                self.D=value((self.center.x.value*-2)/bSquared);
                self.E=value((self.center.y.value*-2)/aSquared);
                self.F=value((self.center.x.value*self.center.x.value)/bSquared+(self.center.y.value*self.center.y.value)/aSquared-1);
            }
        }
        if (self.conicType==ConicParabola&&nonBlankGoodCoordinate(self.vertex1)&&nonBlankGoodCoordinate(self.focus1)) {
            double h = self.vertex1.x.value;
            double k = self.vertex1.y.value;
            if (self.orientation==OrientationLeftRight) {
                double p = self.focus1.x.value-self.vertex1.x.value;
                self.distanceToFocus=p;
                self.A=value(0);
                self.B=value(0);
                self.C=value(1);
                self.D=value(-4*p);
                self.E=value(-2*k);
                self.F=value(4*p*h+(k*k));
            } else {
                double p = self.focus1.y.value-self.vertex1.y.value;
                self.distanceToFocus=p;
                self.A=value(1);
                self.B=value(0);
                self.C=value(0);
                self.D=value(-2*h);
                self.E=value(-4*p);
                self.F=value(4*p*k+(h*h));
            }
        }
        if (self.directrix&&self.eccentricity&&nonBlankGoodCoordinate(self.focus1)&&[self directrixIsHorizontalOrVertical]) {//e=PF/PD PDe=PF
            double Xf = self.focus1.x.value;
            double Yf = self.focus1.y.value;
            double e = self.eccentricity;
            if (self.directrix.type==EquationTypeFunction) {
                double Yd = self.directrix.function(100);
                //e*sqrt((x-x)^2 + (y-Yd)^2)=sqrt((x-Xf)^2+(y-Yf)^2)
                //e^2(y-Yd)^2 = (x-Xf)^2 + (y-Yf)^2
                //e^2*y^2-2e^2Yd*y+e^2*Yd^2 = x^2-2Xf*x+Xf^2 + y^2-2Yf*y+Yf^2
                //-x^2 + (e^2-1)y^2 + 2Xf*x + (2Yf-2Yde^2)y + Yd^2*e^2 - Xf^2 - Yf^2 = 0
                self.A=value(-1);
                self.B=value(0);
                self.C=value(e*e-1);
                self.D=value(2*Xf);
                self.E=value(2*Yf-2*e*e*Yd);
                self.F=value(Yd*Yd*e*e - Xf*Xf - Yf*Yf);
            } else {//vertical directrix
                double Xd = self.directrix.function(100);
                //e*sqrt((x-Xd)^2 + (y-y)^2) = sqrt((x-Xf)^2+(y-Yf)^2)
                //e^2(x-Xd)^2 = (x-Xf)^2+(y-Yf)^2
                //e^2*x^2-2e^2Xd*x+e^2Xd^2 = x^2-2Xf*x+Xf^2 + y^2-2Yf*y+Yf^2
                //(e^2-1)x^2 - y^2 + (2Xf-2Xde^2)x + 2Yf*y + Xd^2*e^2 - Xf^2 - Yf^2 = 0
                self.A=value(e*e-1);
                self.B=value(0);
                self.C=value(-1);
                self.D=value(2*Xf-2*e*e*Xd);
                self.E=value(2*Yf);
                self.F=value(Xd*Xd*e*e - Xf*Xf - Yf*Yf);
            }
            [self calculateTypeFromEquation];
        }
    }
    
    
    if (!self.typeGiven)[self calculateTypeFromEquation];
}

+ (ThreeD)rotate:(ThreeD)coordinate radians:(double)radians {//rotate around orgin counterclockwise
    return ThreeDCoordinate(value(coordinate.x.value*cos(radians) + coordinate.y.value*sin(radians)), value(coordinate.y.value*cos(radians) - coordinate.x.value*sin(radians)), error(BlankInput));
}

- (void)setDirectrix:(Equation *)directrix {
    directrix.color=[UIColor colorWithRed:.6 green:.6 blue:.6 alpha:.8];
    _directrix=directrix;
}

- (void)setVerticalDirectrix:(double)translationRight {
    Equation *directrixEquation = [[Equation alloc] initWithFunction:[NSString stringWithFormat:@"%g", translationRight] variable:@"t"];
    directrixEquation.type=EquationTypeParametric;
    directrixEquation.functionYString=@"t";
    self.directrix=directrixEquation;
}

- (void)setHorizontalDirectrix:(double)translationUp {
    Equation *directrixEquation = [[Equation alloc] initWithFunction:[NSString stringWithFormat:@"%g", translationUp] variable:@"x"];
    self.directrix=directrixEquation;
}

@synthesize eccentricity;

- (void)calculateAttributesFromEquation {
    [self calculateTypeFromEquation];
    
    //Ax^2+Bxy+Cy^2+Dx+Ey+F=0
    if (self.conicType==ConicEllipse||self.conicType==ConicHyperbola) {
        if (self.B.value) {
            ConicBrain *bIsZero = [self conicRotatedToGetBToEqualZero];
            double verySmallNumber = pow(5, -10);
            double verySmallNegativeNumber = -1*verySmallNumber;
            BOOL BLessThanSmall = bIsZero.B.value<verySmallNumber;
            BOOL BGreaterThanSmallNegative = bIsZero.B.value>verySmallNegativeNumber;
            BOOL BZero = BLessThanSmall&&BGreaterThanSmallNegative;
            if (!BZero) {
                NSLog(@"Should have rotated so B==0, unfortunately B==%g", bIsZero.B.value);
                abort();//didn't work
            }
            ThreeD rotatedCenter = bIsZero.center;
            ThreeD rotatedFocus1 = bIsZero.focus1;
            ThreeD rotatedFocus2 = bIsZero.focus2;
            ThreeD rotatedVertex1 = bIsZero.vertex1;
            ThreeD rotatedVertex2 = bIsZero.vertex2;
            ThreeD rotatedCovertex1 = bIsZero.coVertex1;
            ThreeD rotatedCovertex2 = bIsZero.coVertex2;
            
            double angleToRotateBack = -1*[self angleToRotateOntoAxis];
            ThreeD unRotatedCenter = [self.class rotate:rotatedCenter radians:angleToRotateBack];
            ThreeD unRotatedFocus1 = [self.class rotate:rotatedFocus1 radians:angleToRotateBack];
            ThreeD unRotatedFocus2 = [self.class rotate:rotatedFocus2 radians:angleToRotateBack];
            ThreeD unRotatedVertex1 = [self.class rotate:rotatedVertex1 radians:angleToRotateBack];
            ThreeD unRotatedVertex2 = [self.class rotate:rotatedVertex2 radians:angleToRotateBack];
            ThreeD unRotatedCoVertex1 = [self.class rotate:rotatedCovertex1 radians:angleToRotateBack];
            ThreeD unRotatedCoVertex2 = [self.class rotate:rotatedCovertex2 radians:angleToRotateBack];
            
            self.center=unRotatedCenter;
            self.focus1=unRotatedFocus1;
            self.focus2=unRotatedFocus2;
            self.vertex1=unRotatedVertex1;
            self.vertex2=unRotatedVertex2;
            self.coVertex2=unRotatedCoVertex2;
            self.coVertex1=unRotatedCoVertex1;
            
            //self.conicType=bIsZero.conicType;
            self.distanceToFocus=bIsZero.distanceToFocus;
            self.distanceToVertex=bIsZero.distanceToVertex;
            self.distanceToCovertex=bIsZero.distanceToCovertex;
            self.eccentricity=bIsZero.eccentricity;
            
            self.orientation=OrientationSkew;
            return;
            //do something important here
        }
        double xSquaredCoefficient = self.A.value;
        double ySquaredCoefficient = self.C.value;
        double xConstant = self.D.value/xSquaredCoefficient;
        double yConstant = self.E.value/ySquaredCoefficient;
        self.center=ThreeDCoordinate(value(xConstant/-2), value(yConstant/-2), error(BlankInput));
        double otherSideOfEquation = -1*self.F.value;
        double xCompleteSquare = pow(xConstant/2, 2);
        otherSideOfEquation+=xCompleteSquare*xSquaredCoefficient;
        double yCompleteSquare = pow(yConstant/2, 2);
        otherSideOfEquation+=yCompleteSquare*ySquaredCoefficient;
        xSquaredCoefficient/=otherSideOfEquation;
        ySquaredCoefficient/=otherSideOfEquation;
        if (xSquaredCoefficient<0&&ySquaredCoefficient<0) {//not sure if this is right
            self.conicType=ConicNone;
            return;
        }
        BOOL yShouldGoFirst;
        if (self.conicType==ConicEllipse) {
            yShouldGoFirst=xSquaredCoefficient>ySquaredCoefficient;//denominator under y is bigger
        } else {
            yShouldGoFirst=ySquaredCoefficient>0;//y is positive
        }
        double multiplyer = 1;//to account for hyperbola subtraction -1 if hyperbola
        if (self.conicType==ConicHyperbola) {
            multiplyer=-1;
        }
        if (yShouldGoFirst) {
            self.orientation=OrientationUpDown;
            self.distanceToVertex=sqrt(1/ySquaredCoefficient);
            self.distanceToCovertex=sqrt(multiplyer/xSquaredCoefficient);
        } else {
            self.orientation=OrientationLeftRight;
            self.distanceToCovertex=sqrt(multiplyer/ySquaredCoefficient);
            self.distanceToVertex=sqrt(1/xSquaredCoefficient);
        }
        
        if (self.orientation==OrientationUpDown) {
            self.vertex1=ThreeDCoordinate(self.center.x, value(self.center.y.value+self.distanceToVertex), error(BlankInput));
            self.vertex2=ThreeDCoordinate(self.center.x, value(self.center.y.value-self.distanceToVertex), error(BlankInput));
            self.coVertex1=ThreeDCoordinate(value(self.center.x.value+self.distanceToCovertex), self.center.y, error(BlankInput));
            self.coVertex2=ThreeDCoordinate(value(self.center.x.value-self.distanceToCovertex), self.center.y, error(BlankInput));
        } else {//leftright
            self.vertex1=ThreeDCoordinate(value(self.center.x.value+self.distanceToVertex), self.center.y, error(BlankInput));
            self.vertex2=ThreeDCoordinate(value(self.center.x.value-self.distanceToVertex), self.center.y, error(BlankInput));
            self.coVertex1=ThreeDCoordinate(self.center.x, value(self.center.y.value+self.distanceToCovertex), error(BlankInput));
            self.coVertex2=ThreeDCoordinate(self.center.x, value(self.center.y.value-self.distanceToCovertex), error(BlankInput));
        }
        if (self.conicType==ConicEllipse) {//a^2=b^2+c^2
            self.distanceToFocus=sqrt(self.distanceToVertex*self.distanceToVertex-self.distanceToCovertex*self.distanceToCovertex);
            self.eccentricity=self.distanceToFocus/self.distanceToVertex;
        } else {//hyperbola c^2=a^2+b^2
            self.distanceToFocus=sqrt(self.distanceToVertex*self.distanceToVertex+self.distanceToCovertex*self.distanceToCovertex);
            self.eccentricity=self.distanceToFocus/self.distanceToVertex;
        }
        if (self.orientation==OrientationUpDown) {
            self.focus1=ThreeDCoordinate(self.center.x, value(self.center.y.value+self.distanceToFocus), error(BlankInput));
            self.focus2=ThreeDCoordinate(self.center.x, value(self.center.y.value-self.distanceToFocus), error(BlankInput));
        } else {//leftright
            self.focus1=ThreeDCoordinate(value(self.center.x.value+self.distanceToFocus), self.center.y, error(BlankInput));
            self.focus2=ThreeDCoordinate(value(self.center.x.value-self.distanceToFocus), self.center.y, error(BlankInput));
        }
        //otherSideOfEquation=1;
        
    } else if (self.conicType==ConicParabola) {
        self.eccentricity=1;
        if (self.A.value) {
            self.orientation=OrientationUpDown;
            double xSquaredCoefficent = self.A.value;
            double xConstant = self.D.value/xSquaredCoefficent;
            double h=xConstant/-2;
            double xCompleteSquare = pow(h, 2);
            double otherSideOfEquation = -1*self.F.value;
            otherSideOfEquation+=xCompleteSquare*xSquaredCoefficent;
            double yCoefficient = -1*self.E.value;
            double k = -1*otherSideOfEquation/yCoefficient;//xSquaredCoefficient(x-h)^2=yCoefficent(y-k)
            self.vertex1=ThreeDCoordinate(value(h), value(k), error(BlankInput));
            double dividedOver=yCoefficient/xSquaredCoefficent;
            //xSquaredCoefficent=1;
            double p=dividedOver/4;
            self.focus1=ThreeDCoordinate(value(h), value(k+p), error(BlankInput));
            [self setHorizontalDirectrix:k-p];
        } else if (self.C.value) {
            self.orientation=OrientationLeftRight;
            double ySquaredCoefficient = self.C.value;
            double yConstant = self.E.value/ySquaredCoefficient;
            double k = yConstant/-2;
            double yCompleteSquare = pow(k, 2);
            double otherSideOfEquation = -1*self.F.value;
            otherSideOfEquation+=yCompleteSquare*ySquaredCoefficient;
            double xCoefficient = -1*self.D.value;
            double h = -1*otherSideOfEquation/xCoefficient;//ySquaredCoefficient(y-k)^2=xCoefficient(x-h)
            self.vertex1=ThreeDCoordinate(value(h), value(k), error(BlankInput));
            double dividedOver = xCoefficient/ySquaredCoefficient;
            //ySquaredCoefficient=1;
            double p = dividedOver/4;
            self.focus1=ThreeDCoordinate(value(h+p), value(k), error(BlankInput));
            [self setVerticalDirectrix:h-p];
        } else {
            self.conicType=ConicLine;
        }
    }
    
}

- (void)compute
{
	[self loadInputs];
    
	if (![self inputsGood]) return;
    //add programming stuff
    if ([self shouldCalculateEquation]) {
        [self calculateEquationFromInputs];
        [self calculateAttributesFromEquation];
    } else {
        [self calculateAttributesFromEquation];
        if (self.orientation!=OrientationSkew) {
            [self calculateEquationFromInputs];
        }
    }
    
    
    
    self.outputs=[NSArray arrayWithObjects:[self displayForConicType], [NSString displayOfCoordinate:self.center], [NSString displayOfCoordinate:self.vertex1], [NSString displayOfCoordinate:self.vertex2], [NSString displayOfCoordinate:self.coVertex1], [NSString displayOfCoordinate:self.coVertex2], [NSString displayOfCoordinate:self.focus1], [NSString displayOfCoordinate:self.focus2], [NSString stringWithFormat:@"%g", self.distanceToVertex], [NSString stringWithFormat:@"%g", self.distanceToCovertex], [NSString stringWithFormat:@"%g", self.distanceToFocus], [NSString stringWithFormat:@"%g", self.eccentricity], nil];
}


- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [NSArray arrayWithObjects:@"*x²", @"*xy", @"*y²", @"*x", @"*y", @"constant", @"Center", @"Vertex", @"Vertex", @"Covertex", @"Covertex", @"Focus", @"Focus", @"Directrix", @"a", @"b", @"c", @"Type", @"Orientation", @"e", @"slope asy", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = [NSArray arrayWithObjects:@"Type", @"Center", @"Vertex", @"Vertex", @"Covertex", @"Covertex", @"Focus", @"Focus", @"a", @"b", @"c", @"e", nil];
    }
    return _outputTitles;
}

- (BOOL)onlyOneInput {
    return NO;//may change in future
}

@synthesize formula=_formula;
@synthesize name=_name;

- (NSString *)name
{
    if (!_name){
        _name = @"Conics";
    }
    return _name;
}

- (NSString *)formula
{
    _formula = [NSString stringWithFormat:@"Standard Form:%@<br />Expanded Form:%@<br />A conic is a parabola, hyperbola, or ellipse.<br /><br />Equations graphed:%@",[self standardForm], [self expandedForm], [self stringEquationsOfConic]];
    return _formula;
}

@end
