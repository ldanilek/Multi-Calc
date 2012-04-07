//
//  ConicBrain.m
//  Multi-Calc
//
//  Created by Lee Danilek on 4/4/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "ConicBrain.h"

@implementation ConicBrain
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
@synthesize directrix;

@synthesize inputTitles=_inputTitles;
@synthesize outputTitles=_outputTitles;

@synthesize A,B,C,D,E,F;
@synthesize conicType;
@synthesize center;

- (NSArray *)conicEquations {
    NSString * a = [NSString stringWithFormat:@"(%g)", self.C.value];
    NSString * b = [NSString stringWithFormat:@"(%gx+%g)", self.B.value,self.E.value];
    NSString * c = [NSString stringWithFormat:@"(%g*x^2+%g*x+%g)",self.A.value,self.D.value,self.F.value];
    NSString *firstEquationString = [NSString stringWithFormat:@"(-1*%@+sqrt(%@^2-4*%@*%@))/(2*%@)",b,b,a,c,a];
    NSString *secondEquationString = [NSString stringWithFormat:@"(-1*%@-sqrt(%@^2-4*%@*%@))/(2*%@)",b,b,a,c,a];
    Equation *firstEquation = [[Equation alloc] initWithFunction:firstEquationString variable:@"x"];
    Equation *secondEquation = [[Equation alloc] initWithFunction:secondEquationString variable:@"x"];
    firstEquation.color=[UIColor grayColor];
    secondEquation.color=[UIColor grayColor];
    return [NSArray arrayWithObjects:firstEquation,secondEquation, nil];
}

- (NSArray *)extraEquationsToGraph {//directric, asymptote
    NSMutableArray *extraEquations = [[NSMutableArray alloc] init];
    if (self.directrix) {
        [extraEquations addObject:self.directrix];
    }
    return [extraEquations copy];
}

- (NSArray *)equationsForGraphing {
    [self compute];
    NSArray *conicEquations = [self conicEquations];
    NSArray *extraEquations = [self extraEquationsToGraph];
    return [conicEquations arrayByAddingObjectsFromArray:extraEquations];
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
        return;
    }
    Equation *equation;
    if ([equationString hasPrefix:@"X="]||[equationString hasPrefix:@"x="]) {
        equationString=[equationString deleteSubstring:@"X="];
        equationString=[equationString deleteSubstring:@"x="];
        equation=[[Equation alloc] initWithFunction:equationString variable:@"y"];
    } else {
        equationString=[equationString deleteSubstring:@"Y="];
        equationString=[equationString deleteSubstring:@"y="];
        equation=[[Equation alloc] initWithFunction:equationString variable:@"x"];
    }
    self.directrix=equation;
}

- (void)loadInputs {
    self.A = [[self.inputs objectAtIndex:0] analyzeExpression];
    self.B = [[self.inputs objectAtIndex:1] analyzeExpression];
    self.C = [[self.inputs objectAtIndex:2] analyzeExpression];
    self.D = [[self.inputs objectAtIndex:3] analyzeExpression];
    self.E = [[self.inputs objectAtIndex:4] analyzeExpression];
    self.F = [[self.inputs objectAtIndex:5] analyzeExpression];
    self.center = [[self.inputs objectAtIndex:6] analyzePoint];
    self.vertex1=[[self.inputs objectAtIndex:7] analyzePoint];
    self.vertex2=[[self.inputs objectAtIndex:8] analyzePoint];
    self.coVertex1=[[self.inputs objectAtIndex:9] analyzePoint];
    self.coVertex2=[[self.inputs objectAtIndex:10] analyzePoint];
    self.focus1=[[self.inputs objectAtIndex:11] analyzePoint];
    self.focus2=[[self.inputs objectAtIndex:12] analyzePoint];
    [self loadEquationFromInput:(int)13];
    self.distanceToVertex=[[self.inputs objectAtIndex:14] analyzeExpression].value;
    self.distanceToCovertex=[[self.inputs objectAtIndex:15] analyzeExpression].value;
    self.distanceToFocus=[[self.inputs objectAtIndex:16] analyzeExpression].value;
    [self conicTypeForString:[self.inputs objectAtIndex:17]];
    [self orientationForString:[self.inputs objectAtIndex:18]];
}

- (BOOL)inputsGood {
	if (!GoodValue(self.A)||!GoodValue(self.B)||!GoodValue(self.C)||!GoodValue(self.D)||!GoodValue(self.E)||!GoodValue(self.F)) {
        self.outputs=[NSArray arrayWithObjects:@"Invalid", nil];
        return NO;
    }
	return YES;
}

- (void)orientationForString:(NSString *)string {
    if ([string equals:@"Left/Right"]) {
        self.orientation=OrientationLeftRight;
    } else {
        self.orientation=OrientationUpDown;
    }
}

- (void)conicTypeForString:(NSString *)string {
    if ([string equals:@"Hyperbola"]) {
        self.typeGiven=YES;
        self.conicType=ConicHyperbola;
    } else if ([string equals:@"Ellipse"]){
        self.typeGiven=YES;
        self.conicType=ConicEllipse;
    } else if ([string equals:@"Parabola"]) {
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

- (void)calculateEquationFromInputs {
    if (!self.typeGiven)[self calculateTypeFromAttributes];
    
    BOOL givenCenter= nonBlankGoodCoordinate(self.center);
    if (givenCenter&&self.distanceToVertex&&self.distanceToCovertex&&self.conicType==ConicEllipse) {
        self.distanceToFocus=sqrt(self.distanceToVertex*self.distanceToVertex-self.distanceToCovertex*self.distanceToCovertex);
        if (self.orientation==OrientationLeftRight) {
            double aSquared= self.distanceToVertex*self.distanceToVertex;
            double bSquared= self.distanceToCovertex*self.distanceToCovertex;
            self.A=value(1/aSquared);
            self.C=value(1/bSquared);
            self.B=value(0);
            self.D=value((self.center.x.value*-2)/aSquared);
            self.E=value((self.center.y.value*-2)/bSquared);
            self.F=value((self.center.x.value*self.center.x.value)/aSquared+(self.center.y.value*self.center.y.value)/bSquared-1);
        } else {
            double aSquared= self.distanceToVertex*self.distanceToVertex;
            double bSquared= self.distanceToCovertex*self.distanceToCovertex;
            self.A=value(1/bSquared);
            self.B=value(0);
            self.C=value(1/aSquared);
            self.D=value((self.center.x.value*-2)/bSquared);
            self.E=value((self.center.y.value*-2)/aSquared);
            self.F=value((self.center.x.value*self.center.x.value)/bSquared+(self.center.y.value*self.center.y.value)/aSquared-1);
        }
    }
    
    if (!self.typeGiven)[self calculateTypeFromEquation];
}

- (void)calculateAttributesFromEquation {
    [self calculateTypeFromEquation];
    
    //Ax^2+Bxy+Cy^2+Dx+Ey+F=0
    if (self.conicType==ConicEllipse||self.conicType==ConicHyperbola) {
        if (self.B.value) {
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
        if (xSquaredCoefficient>ySquaredCoefficient) {//denominator under y is bigger
            self.orientation=OrientationUpDown;
            self.distanceToVertex=sqrt(1/ySquaredCoefficient);
            self.distanceToCovertex=sqrt(1/xSquaredCoefficient);
        } else {//denominator under x bigger
            self.orientation=OrientationLeftRight;
            self.distanceToCovertex=sqrt(1/ySquaredCoefficient);
            self.distanceToVertex=sqrt(1/xSquaredCoefficient);
        }
        if (self.orientation==OrientationUpDown) {
            self.vertex1=ThreeDCoordinate(self.center.x, value(self.center.y.value+self.distanceToVertex), error(BlankInput));
            self.vertex2=ThreeDCoordinate(self.center.x, value(self.center.y.value-self.distanceToVertex), error(BlankInput));
            self.coVertex1=ThreeDCoordinate(self.center.x, value(self.center.y.value+self.distanceToCovertex), error(BlankInput));
            self.coVertex2=ThreeDCoordinate(self.center.x, value(self.center.y.value-self.distanceToCovertex), error(BlankInput));
        } else {//leftright
            self.vertex1=ThreeDCoordinate(value(self.center.x.value+self.distanceToVertex), self.center.y, error(BlankInput));
            self.vertex2=ThreeDCoordinate(value(self.center.x.value-self.distanceToVertex), self.center.y, error(BlankInput));
            self.coVertex1=ThreeDCoordinate(value(self.center.x.value+self.distanceToCovertex), self.center.y, error(BlankInput));
            self.coVertex2=ThreeDCoordinate(value(self.center.x.value-self.distanceToCovertex), self.center.y, error(BlankInput));
        }
        if (self.conicType==ConicEllipse) {//a^2=b^2+c^2
            self.distanceToFocus=sqrt(self.distanceToVertex*self.distanceToVertex-self.distanceToCovertex*self.distanceToCovertex);
        } else {//hyperbola c^2=a^2+b^2
            self.distanceToFocus=sqrt(self.distanceToVertex*self.distanceToVertex+self.distanceToCovertex*self.distanceToCovertex);
        }
        if (self.orientation==OrientationUpDown) {
            self.focus1=ThreeDCoordinate(self.center.x, value(self.center.y.value+self.distanceToFocus), error(BlankInput));
            self.focus2=ThreeDCoordinate(self.center.x, value(self.center.y.value-self.distanceToFocus), error(BlankInput));
        } else {//leftright
            self.focus1=ThreeDCoordinate(value(self.center.x.value+self.distanceToFocus), self.center.y, error(BlankInput));
            self.focus2=ThreeDCoordinate(value(self.center.x.value-self.distanceToFocus), self.center.y, error(BlankInput));
        }
        otherSideOfEquation=1;
        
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
        
    }
    
    
    
    self.outputs=[NSArray arrayWithObjects:[self displayForConicType], [NSString displayOfCoordinate:self.center], [NSString displayOfCoordinate:self.vertex1], [NSString displayOfCoordinate:self.vertex2], [NSString displayOfCoordinate:self.coVertex1], [NSString displayOfCoordinate:self.coVertex2], [NSString displayOfCoordinate:self.focus1], [NSString displayOfCoordinate:self.focus2], nil];
}


- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [NSArray arrayWithObjects:@"*x²", @"*xy", @"*y²", @"*x", @"*y", @"constant", @"Center:", @"Vertex", @"Vertex", @"Covertex", @"Covertex", @"Focus", @"Focus", @"Directrix", @"a", @"b", @"c", @"Type", @"Orientation", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = [NSArray arrayWithObjects:@"Type", @"Center", @"Vertex", @"Vertex", @"Covertex", @"Covertex", @"Focus", @"Focus", nil];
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
    if (!_formula){
        _formula = @"A conic is a parabola, hyperbola, or ellipse";
    }
    return _formula;
}

@end
