//
//  CosinesBrain.m
//  Programs
//
//  Created by Lee Danilek on 8/2/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "CosinesBrain.h"

@implementation CosinesBrain

@synthesize formula, name;


- (NSString *)name
{
    if (!name){
        name= @"Triangle Solver";
    }
    return name;
}

- (UIView *)customView {
    return nil;
}



- (NSString *)formula//a²=b²+c²-2bc*cos(A), sin(A)/a=sin(B)/b=sin(C)/c
{
    if (!formula){
        formula= @"Scroll for Area. To change output and input between degrees and radians, change radian setting in units menu. Law of Sines:sin(A)/a=sin(B)/b=sin(C)/c, Law of Cosines:a²=b²+c²-2bc*cos(A), Heron's formula: Area=√(s(s-a)(s-b)(s-c)). s is semiperimeter.";
    }
    return formula;
}

- (void)setOutputsToNil
{
    for (int n=0; n<self.outputs.count; n++) {
        [self.outputs replaceObjectAtIndex:n withObject:[NSNumber numberWithDouble:NIL_VALUE]];
    }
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
        self.a=1;
        [self AAS];
    }
}

- (void)compute
{
    self.a = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:0] delegate:self.delegate];
    self.b = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:1] delegate:self.delegate];
    self.c = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:2] delegate:self.delegate];
    self.angleA = [ProgramBrain analyzeAngle:[self.inputs objectAtIndex:3] outputDefault:NO delegate:self.delegate];//default input degrees
    self.angleB = [ProgramBrain analyzeAngle:[self.inputs objectAtIndex:4] outputDefault:NO delegate:self.delegate];//output radians
    self.angleC = [ProgramBrain analyzeAngle:[self.inputs objectAtIndex:5] outputDefault:NO delegate:self.delegate];
    
    if ((a==NIL_VALUE)||(b==NIL_VALUE)||(c==NIL_VALUE)||(angleA==NIL_VALUE)||(angleB==NIL_VALUE)||(angleC==NIL_VALUE)) {
        [self setOutputsToNil];
        return;
    }
    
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
                self.angleC = asin(constant * c);
                angleC2 = M_PI-angleC;
                a2=a;
                c2=c;
                angleA2=angleA;
                [self AAS2];
            } else if (a>=c) {
                double constant = sin(angleA)/a;
                self.angleC = asin(constant * c);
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
                self.angleC = asin(constant * c);
                angleC2 = M_PI-angleC;
                b2=b;
                c2=c;
                angleB2=angleB;
                [self AAS2];
            } else if (b>=c) {
                double constant = sin(angleB)/b;
                self.angleC = asin(constant * c);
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
                self.angleB = asin(constant * b);
                angleB2 = M_PI-angleB;
                a2=a;
                b2=b;
                angleA2=angleA;
                [self AAS2];
            } else if (a>=b) {
                double constant = sin(angleA)/a;
                self.angleB = asin(constant * b);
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
                self.angleA = asin(constant * a);
                angleA2 = M_PI-angleA;
                b2=b;
                a2=a;
                angleB2=angleB;
                [self AAS2];
            } else if (b>=a) {
                double constant = sin(angleB)/b;
                self.angleA = asin(constant * a);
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
                self.angleB = asin(constant * b);
                angleB2 = M_PI-angleB;
                c2=c;
                b2=b;
                angleC2=angleC;
                [self AAS2];
            } else if (c>=b) {
                double constant = sin(angleC)/c;
                self.angleB = asin(constant * b);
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
                self.angleA = asin(constant * a);
                angleA2 = M_PI-angleA;
                c2=c;
                a2=a;
                angleC2=angleC;
                [self AAS2];
            } else if (c>=a) {
                double constant = sin(angleC)/c;
                self.angleA = asin(constant * a);
            }
        }
    }
    if (impossible) {
        [self.outputs replaceObjectAtIndex:0 withObject:@"No"];
        [self.outputs replaceObjectAtIndex:1 withObject:@"Possible"];
        [self.outputs replaceObjectAtIndex:2 withObject:@"Triangle,"];
        [self.outputs replaceObjectAtIndex:3 withObject:@"SSA Side"];
        [self.outputs replaceObjectAtIndex:4 withObject:@"Length"];
        [self.outputs replaceObjectAtIndex:5 withObject:@"Incompatable"];
        [self.outputs replaceObjectAtIndex:6 withObject:@"Thank you"];
        return;
    }
    
    
    if (!self.area) self.area=(b*sin(angleC)*a/2);
    
    //convert to degrees
    if (![self.delegate valueForSettingTitle:@"Radians"]) {//convert to degrees
        self.angleA *= 180;
        self.angleA /= M_PI;
        self.angleB *= 180;
        self.angleB /= M_PI;
        self.angleC *= 180;
        self.angleC /= M_PI;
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
    BOOL angleLimits = (0<angleA<180 && 0<angleB<180 && 0<angleC<180 && 170<sumOfAngles<190);//angles are individually within limits and add up to (roughly) 180
    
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
    if ([self.delegate valueForSettingTitle:@"Radians"]) {
        degreeString=@"";
    }
    
    NSString *output1 = [NSString stringWithFormat:@"%g", self.a];
    NSString *output2 = [NSString stringWithFormat:@"%g", self.b];
    NSString *output3 = [NSString stringWithFormat:@"%g", self.c];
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
        [self.outputs replaceObjectAtIndex:0 withObject:output1];
        [self.outputs replaceObjectAtIndex:1 withObject:output2];
        [self.outputs replaceObjectAtIndex:2 withObject:output3];
        [self.outputs replaceObjectAtIndex:3 withObject:output4];
        [self.outputs replaceObjectAtIndex:4 withObject:output5];
        [self.outputs replaceObjectAtIndex:5 withObject:output6];
        [self.outputs replaceObjectAtIndex:6 withObject:[NSString stringWithFormat:@"%g", self.area]];
    } else {
        [self.outputs replaceObjectAtIndex:0 withObject:@"Not"];
        [self.outputs replaceObjectAtIndex:1 withObject:@"Viable"];
        [self.outputs replaceObjectAtIndex:2 withObject:@"Triangle,"];
        [self.outputs replaceObjectAtIndex:3 withObject:@"Check Side"];
        [self.outputs replaceObjectAtIndex:4 withObject:@"Inequality"];
        [self.outputs replaceObjectAtIndex:5 withObject:@"And Angle"];
        [self.outputs replaceObjectAtIndex:6 withObject:@"Sum"];
        
        //formula = [@" Not Possible. Input different values and try again.  " stringByAppendingString:self.formula];
    }
    
}

- (NSString *)description {
    return [NSString stringWithFormat:@"Program %@ with Inputs:%@ Ouputs:%@ UserInfo:%@", self.name, self.inputs, self.outputs, self.formula];
}

@synthesize inputs, outputs;

- (NSArray *)inputs
{
    if (!inputs){
        inputs = [[NSMutableArray alloc] initWithObjects:@"a", @"b", @"c", @"A", @"B", @"C", nil];
    }
    return inputs;
}

- (NSArray *)outputs
{
    if (!outputs){
        outputs = [[NSMutableArray alloc] initWithObjects:@"a", @"b", @"c", @"A", @"B", @"C", @"Area", nil];
    }
    return outputs;
}

- (id)init
{
    self = [super init];
    if (self) {
        // Initialization code here.
    }
    
    return self;
}

- (void)dealloc
{/*
    [name release];
    [formula release];
    [inputs release];
    [outputs release];
    [super dealloc];*/
}

@synthesize customView;

@synthesize input1, input2, input3, input4, input5, input6;
@synthesize inputTitle1, inputTitle2, inputTitle3, inputTitle4, inputTitle5, inputTitle6;

@synthesize output1, output2, output3, output4, output5, output6, output7;
@synthesize outputTitle1, outputTitle2, outputTitle3, outputTitle4, outputTitle5, outputTitle6, outputTitle7;

@end
