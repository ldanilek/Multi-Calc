//
//  CosinesBrain.m
//  Programs
//
//  Created by Lee Danilek on 8/2/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "CosinesBrain.h"
#import "Equation.h"
#import "NSArray+Convenience.h"

typedef struct {
    double x;
    double y;
}Cartesian;

typedef struct {
    double r;
    double theta;
}Polar;

@implementation CosinesBrain

- (Cartesian)vertexA {
    double x = 0;
    double y = 0;
    Cartesian vertexA;
    vertexA.x=x;
    vertexA.y=y;
    return vertexA;
}

- (Cartesian)vertexB {
    double y = 0;
    double x = self.c;
    Cartesian vertexB;
    vertexB.x=x;
    vertexB.y=y;
    return vertexB;
}

+ (Cartesian)cartesianCoordinateFromPolarCoordinate:(Polar)polarCoordinate {
    Cartesian cartesian;
    cartesian.x=cos(polarCoordinate.theta)*polarCoordinate.r;
    cartesian.y=sin(polarCoordinate.theta)*polarCoordinate.r;
    return cartesian;
}

- (BOOL)autoCalculate {
    return YES;
}

- (Cartesian)vertexC {
    Polar polarCoordinate;
    polarCoordinate.r=self.b;
    polarCoordinate.theta=self.angleA;
    if (![Setting valueForSettingTitle:@"Radians"]) {//is in degrees, convert back to radians
        polarCoordinate.theta*=M_PI;
        polarCoordinate.theta/=180;
    }
    Cartesian cartesianCoordinate = [self.class cartesianCoordinateFromPolarCoordinate:polarCoordinate];
    return cartesianCoordinate;
}

- (BOOL)graph {
    return YES;
}

- (NSArray *)equationsForGraphing {
    NumberCoordinate *(^coordinateFromCartesian)(Cartesian) = ^(Cartesian point) {
        return [[NumberCoordinate alloc] initWithX:[NumberValue value:point.x] y:[NumberValue value:point.y] z:[NumberValue error:ERROR_BLANKINPUT]];
    };
    NumberCoordinate *vertexA = coordinateFromCartesian([self vertexA]);
    NumberCoordinate *vertexB = coordinateFromCartesian([self vertexB]);
    NumberCoordinate *vertexC = coordinateFromCartesian([self vertexC]);
    Equation *lineA = [Equation lineFromPointA:vertexC toPointB:vertexB];
    Equation *lineB = [Equation lineFromPointA:vertexA toPointB:vertexC];
    Equation *lineC = [Equation lineFromPointA:vertexA toPointB:vertexB];
    NSArray *lines = [NSArray arrayWithObjects:lineA, lineB, lineC, nil];
    [lines performOnObjects:^(Equation *line) {
        line.domainIncrement=.05;
        line.color=[UIColor blueColor];
    }];
    return lines;
}

@synthesize formula, name;

- (NSString *)name
{
    if (!name){
        name= @"Triangle Solver";
    }
    return name;
}

- (NSString *)formula//a²=b²+c²-2bc*cos(A), sin(A)/a=sin(B)/b=sin(C)/c
{
    if (!formula){
        formula= @"<p>To change output and input between degrees and radians, change radian setting in units menu. Scroll for area. In graph, vertex A is at the origin and vertex B is on the x-axis.</p><p>Law of Sines: sin(A)/a=sin(B)/b=sin(C)/c</p></p>Law of Cosines:a²=b²+c²-2bc*cos(A)</p><p>Heron's formula: Area=√(s(s-a)(s-b)(s-c)). s is semiperimeter.</p>";
    }
    return formula;
}

@synthesize a, b, c, angleA, angleB, angleC, area;

- (void)SSS//sss if all sides given, solve for angles (law of cosines)
{
    if (a&&b&&c) {
        self.angleA=acos(((a*a)-(b*b)-(c*c)) / (-2*b*c));
        self.angleB=acos(((b*b)-(a*a)-(c*c)) / (-2*a*c));
        self.angleC=acos(((c*c)-(a*a)-(b*b)) / (-2*a*b));
        double s = (a+b+c)/2;//semiperimeter
        self.area=sqrt((s)*(s-a)*(s-b)*(s-c));
    }
}

- (void)AA {//3rd angle subtraction
    if (angleA && angleC && !angleB) {//solve for angleB (subtraction)
        self.angleB = (M_PI - angleA - angleC);
    }
    if (angleB && angleC && !angleA) {//solve for angleA (subtraction)
        self.angleA = (M_PI - angleC - angleB);
    }
    if (angleA && angleB && !angleC) {//solve for angleC (subtraction)
        self.angleC = (M_PI - angleA - angleB);
    }
}

- (void)AA2 {//3rd angle subtraction
    if (angleA2 && angleC2 && !angleB2) {//solve for angleB (subtraction)
        angleB2 = (M_PI - angleA2 - angleC2);
    }
    if (angleB2 && angleC2 && !angleA2) {//solve for angleA (subtraction)
        angleA2 = (M_PI - angleC2 - angleB2);
    }
    if (angleA && angleB && !angleC) {//solve for angleC (subtraction)
        angleC2 = (M_PI - angleA2 - angleB2);
    }
}

- (void)SAS {//sas solve for side cosines
    if (b && c && angleA && !a) {//sas solve for side cosines
        a=sqrt((b*b)+(c*c)-(2*b*c*cos(angleA)));
        [self SSS];
    } 
    if (a && c && angleB && !b) {//sas solve for side cosines
        b=sqrt((a*a)+(c*c)-(2*a*c*cos(angleB)));
        [self SSS];
    }
    if (a && b && angleC && !c) {//sas solve for side cosines
        c=sqrt((a*a)+(b*b)-(2*a*b*cos(angleC)));
        [self SSS];
    }
}

- (void)AAS {//solve for side law of sines
    [self AA];
    for (int n=0; n<5; n++) {
        if (a && angleA && angleB && !b) {//aas solve for side
            double constant = a/sin(angleA);
            self.b = sin(angleB) * constant;
        }
        if (b && angleB && angleC && !c) {//aas solve for side
            double constant = b/sin(angleB);
            self.c = sin(angleC) * constant;
        }
        if (c && angleC && angleA && !a) {//aas solve for side
            double constant = c/sin(angleC);
            self.a = sin(angleA) * constant;
        }
    }
    
}

- (void)AAS2 {//solve for side law of sines
    [self AA2];
    for (int n=0; n<5; n++) {
        if (a2 && angleA2 && angleB2 && !b2) {//aas solve for side
            double constant = a2/sin(angleA2);
            b2 = sin(angleB2) * constant;
        }
        if (b2 && angleB2 && angleC2 && !c2) {//aas solve for side
            double constant = b2/sin(angleB2);
            c2 = sin(angleC2) * constant;
        }
        if (c2 && angleC2 && angleA2 && !a2) {//aas solve for side
            double constant = c2/sin(angleC2);
            a2 = sin(angleA2) * constant;
        }
    }
    
}

- (void)ratio {//maybe make ratio a=1
    [self AA];
    if (!a && !b && !c && angleA && angleB) {//no sides, ratio
        a=1;
        [self AAS];
    }
}

- (void)compute
{
    anumber = [[self.inputs objectAtIndex:0] analyzeExpression];
    bnumber = [[self.inputs objectAtIndex:1] analyzeExpression];
    cnumber = [[self.inputs objectAtIndex:2] analyzeExpression];
    angleAnumber = [[self.inputs objectAtIndex:3] analyzeAngle];//default input degrees
    angleBnumber = [[self.inputs objectAtIndex:4] analyzeAngle];//output radians
    angleCnumber = [[self.inputs objectAtIndex:5] analyzeAngle];
    
    if ((![anumber goodNumber])||(![bnumber goodNumber])||(![cnumber goodNumber])||(![angleAnumber good])||(![angleBnumber good])||(![angleCnumber good])) {
        self.outputs=[NSArray arrayWithObjects:@"Bad", @"Input", @"", @"", @"", @"", @"", nil];
        return;
    }
    self.a=anumber.value;
    self.b=bnumber.value;
    self.c=cnumber.value;
    self.angleA=angleAnumber.radianValue;
    self.angleB=angleBnumber.radianValue;
    self.angleC=angleCnumber.radianValue;
    
    while (angleA>M_PI) {
        angleA=2*M_PI-angleA;
    }
    while (angleB>M_PI) {
        angleB=2*M_PI-angleB;
    }
    while (angleC>M_PI) {
        angleC=2*M_PI-angleC;
    }
    BOOL ambiguous = NO;
    BOOL impossible = NO;
    int n=0;
    while ((!(a && b && c && angleA && angleB && angleC)) && n<20 && !impossible) {
        n++;
        
        [self ratio];
        
        [self AA];//if can, gets all angles
        
        [self SSS];//if can, gets all sides and angles
        
        [self SAS];//if can, gets all sides and angles
        
        [self AAS];//if can, gets all sides and angles
        
        
        if (a && c && angleA && !angleC) {//ass solve for angle
            double height = c*sin(angleA);
            if (a<height) {
                impossible=YES;
            } else if (a==height) {//right angle
                angleC=M_PI/2;
            } else if (a<c) {
                ambiguous=YES;
                double constant = sin(angleA)/a;
                angleC = asin(constant * c);
                angleC2 = M_PI-angleC;
                a2=a;
                c2=c;
                angleA2=angleA;
                [self AAS2];
            } else if (a>=c) {
                double constant = sin(angleA)/a;
                angleC = asin(constant * c);
            }
            
        } else if (b && c && angleB && !angleC) {//ass solve for angle
            double height = c*sin(angleB);
            if (b<height) {
                impossible=YES;
            } else if (b==height) {//right angle
                angleC=M_PI/2;
            } else if (b<c) {
                ambiguous=YES;
                double constant = sin(angleB)/b;
                angleC = asin(constant * c);
                angleC2 = M_PI-angleC;
                b2=b;
                c2=c;
                angleB2=angleB;
                [self AAS2];
            } else if (b>=c) {
                double constant = sin(angleB)/b;
                angleC = asin(constant * c);
            }
            
        } else if (a && b && angleA && !angleB) {//ass solve for angle
            double height = b*sin(angleA);
            if (a<height) {
                impossible=YES;
            } else if (a==height) {//right angle
                angleB=M_PI/2;
            } else if (a<b) {
                ambiguous=YES;
                double constant = sin(angleA)/a;
                angleB = asin(constant * b);
                angleB2 = M_PI-angleB;
                a2=a;
                b2=b;
                angleA2=angleA;
                [self AAS2];
            } else if (a>=b) {
                double constant = sin(angleA)/a;
                angleB = asin(constant * b);
            }
        } else if (a && b && angleB && !angleA) {//ass solve for angle
            double height = a*sin(angleB);
            if (b<height) {
                impossible=YES;
            } else if (b==height) {//right angle
                angleA=M_PI/2;
            } else if (b<a) {
                ambiguous=YES;
                double constant = sin(angleB)/b;
                angleA = asin(constant * a);
                angleA2 = M_PI-angleA;
                b2=b;
                a2=a;
                angleB2=angleB;
                [self AAS2];
            } else if (b>=a) {
                double constant = sin(angleB)/b;
                angleA = asin(constant * a);
            }
        } else if (b && c && angleC && !angleB) {//ass solve for angle
            double height = b*sin(angleC);
            if (c<height) {
                impossible=YES;
            } else if (c==height) {//right angle
                angleB=M_PI/2;
            } else if (c<b) {
                ambiguous=YES;
                double constant = sin(angleC)/c;
                angleB = asin(constant * b);
                angleB2 = M_PI-angleB;
                c2=c;
                b2=b;
                angleC2=angleC;
                [self AAS2];
            } else if (c>=b) {
                double constant = sin(angleC)/c;
                angleB = asin(constant * b);
            }
        } else if (c && a && angleC && !angleA) {//ass solve for angle
            double height = a*sin(angleC);
            if (c<height) {
                impossible=YES;
            } else if (c==height) {//right angle
                angleA=M_PI/2;
            } else if (c<a) {
                ambiguous=YES;
                double constant = sin(angleC)/c;
                angleA = asin(constant * a);
                angleA2 = M_PI-angleA;
                c2=c;
                a2=a;
                angleC2=angleC;
                [self AAS2];
            } else if (c>=a) {
                double constant = sin(angleC)/c;
                angleA = asin(constant * a);
            }
        }
    }
    if (impossible) {
        self.outputs = [NSMutableArray arrayWithObjects:@"No", @"Possible", @"Triangle,", @"SSA Side", @"Length", @"Incompatable", @"Thank You", nil];
        return;
    }
    
    
    if (!self.area) area=(b*sin(angleC)*a/2);
    
    //convert to degrees
    if (![Setting valueForSettingTitle:@"Radians"]) {//convert to degrees
        angleA *= 180;
        angleA /= M_PI;
        angleB *= 180;
        angleB /= M_PI;
        angleC *= 180;
        angleC /= M_PI;
        if (ambiguous) {
            angleA2 *= 180;
            angleA2 /= M_PI;
            angleB2 *= 180;
            angleB2 /= M_PI;
            angleC2 *= 180;
            angleC2 /= M_PI;
        }
    }
    BOOL inequality = (a+b>c && a+c>b && b+c>a);//sides are realistic
    double sumOfAngles = angleA+angleB+angleC;
    BOOL angleLimits = (0<angleA&&angleA<180 && 0<angleB&&angleB<180 && 0<angleC&&angleC<180 && 170<sumOfAngles&&sumOfAngles<190);//angles are individually within limits and add up to (roughly) 180
    
    if (ambiguous) {
        a=[ProgramBrain round:a toDecimals:1];
        b=[ProgramBrain round:b toDecimals:1];
        c=[ProgramBrain round:c toDecimals:1];
        angleA=[ProgramBrain round:angleA toDecimals:1];
        angleB=[ProgramBrain round:angleB toDecimals:1];
        angleC=[ProgramBrain round:angleC toDecimals:1];
        a2=[ProgramBrain round:a2 toDecimals:1];
        b2=[ProgramBrain round:b2 toDecimals:1];
        c2=[ProgramBrain round:c2 toDecimals:1];
        angleA2=[ProgramBrain round:angleA2 toDecimals:1];
        angleB2=[ProgramBrain round:angleB2 toDecimals:1];
        angleC2=[ProgramBrain round:angleC2 toDecimals:1];
    }
    
    NSString *degreeString = @"°";
    if ([Setting valueForSettingTitle:@"Radians"]) {
        degreeString=@"";
    }
    
    NSString *output1 = [NSString displayOfDouble:self.a];
    NSString *output2 = [NSString displayOfDouble:self.b];
    NSString *output3 = [NSString displayOfDouble:self.c];
    NSString *output4 = [NSString stringWithFormat:@"%g%@", self.angleA, degreeString];
    NSString *output5 = [NSString stringWithFormat:@"%g%@", self.angleB, degreeString];
    NSString *output6 = [NSString stringWithFormat:@"%g%@", self.angleC, degreeString];
    
  
    
    if (ambiguous) {
        output1 = [output1 stringByAppendingFormat:@" or %g", a2];
        output2 = [output2 stringByAppendingFormat:@" or %g", b2];
        output3 = [output3 stringByAppendingFormat:@" or %g", c2];
        output4 = [output4 stringByAppendingFormat:@" or %g%@", angleA2, degreeString];
        output5 = [output5 stringByAppendingFormat:@" or %g%@", angleB2, degreeString];
        output6 = [output6 stringByAppendingFormat:@" or %g%@", angleC2, degreeString];
    }
    
    if (inequality && angleLimits) {
        self.outputs=[NSArray arrayWithObjects:output1, output2, output3, output4, output5, output6, [NSString displayOfDouble:self.area], nil];
    } else {
        self.outputs=[NSArray arrayWithObjects:@"Not", @"Viable", @"Triangle", @"Check Side", @"Inequality", @"And Angle", @"Sum", nil];
    }
}

- (NSString *)description {
    return [NSString stringWithFormat:@"Program %@ with Inputs:%@ Ouputs:%@ UserInfo:%@", self.name, self.inputs, self.outputs, self.formula];
}

@synthesize inputTitles=_inputTitles, outputTitles=_outputTitles;

- (NSArray *)inputTitles {
    if (!_inputTitles) {
        _inputTitles=[NSArray arrayWithObjects:@"a", @"b", @"c", @"A", @"B", @"C", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = [NSArray arrayWithObjects:@"a", @"b", @"c", @"A", @"B", @"C", @"Area", nil];
    }
    return _outputTitles;
}

@end
