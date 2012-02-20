//
//  RootsBrain.m
//  Programs
//
//  Created by Lee Danilek on 8/10/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "RootsBrain.h"

@implementation RootsBrain

@synthesize formula, name;


- (NSString *)name
{
    if (!name){
        name= @"Find Roots";
    }
    return name;
}

- (NSString *)formula
{
    if (!formula){
        formula= @"0=ax¹⁰+bx⁹+cx⁸+dx⁷+ex⁶+fx⁵+gx⁴+hx³+ix²+jx+k, not all inputs necessary. It can be any function of degree 10 or less. Outputs will be any roots accessible via rational root theorem, cubic formula, quadratic formula, and linear division and subtraction.";
    }
    return formula;
}

- (void)setOutputsToNil
{
    for (int n=0; n<self.outputs.count; n++) {
        [self.outputs replaceObjectAtIndex:n withObject:[NSNumber numberWithDouble:NIL_VALUE]];
    }
}

- (NSMutableArray *)syntheticDivisionPossibleRoot:(double)possible toList:(NSMutableArray *)factors
{
    double (^square)(double) = ^(double toSquare) {//my first block!
        return pow(toSquare, 2);
    };
    double (^cube)(double) = ^(double toCube) {//my second block!
        return pow(toCube, 3);
    };
    
    double calculatedExpression = self.a0*pow(possible, 10) + self.b0*pow(possible, 9) + self.c0*pow(possible, 8) + self.d0*pow(possible, 7) + self.e0*pow(possible, 6) + self.a*pow(possible, 5) + self.b*pow(possible, 4) + self.c*cube(possible) + self.d*square(possible) + self.e*possible + self.f;//finds y value with possible
    if (!calculatedExpression) {//if possible is a root (no remainder)
        [factors addObject:[NSNumber numberWithDouble:possible]];//add to factors
        //synthetic division
        double root = possible;
        double h = self.a0;
        double g = (root*h+self.b0);
        double j = (root*g+self.c0);
        double i = (root*j+self.d0);
        double k = (root*i+self.e0);
        double l = (root*k+self.a);
        double m = (root*l+self.b);
        double r = (root*m+self.c);
        double t = (root*r+self.d);
        double w = (root*t+self.e);
        //double remainder = (x1*k+f);
        self.a0=0;
        self.b0=h;
        self.c0=g;
        self.d0=j;
        self.e0=i;
        self.a=k;
        self.b=l;
        self.c=m;
        self.d=r;
        self.e=t;
        self.f=w;
    }
    
    return factors;
}

//a0, b0, c0, d0, e0, a, b, c, d, e, f

- (NSMutableArray *)computeRationalRootsAndQuadraticAndLinearToArray:(NSMutableArray *)factors
{
    //rational roots theorem
    searches++;
    //find leading coefficient (and label)
    NSString *leadingCoefficientName = nil;
    double leadingCoefficient = self.a0;
    leadingCoefficientName = @"a0";
    if (!leadingCoefficient) {
        leadingCoefficient = self.b0;
        leadingCoefficientName = @"b0";
        if (!leadingCoefficient) {
            leadingCoefficient = self.d0;
            leadingCoefficientName = @"b0";
            if (!leadingCoefficient) {
                leadingCoefficient = self.e0;
                leadingCoefficientName = @"e0";
                if (!leadingCoefficient) {
                    leadingCoefficient = self.a;
                    leadingCoefficientName = @"a";
                    if (!leadingCoefficient) {
                        leadingCoefficientName = @"b";
                        leadingCoefficient = self.b;
                        if (!leadingCoefficient) {
                            leadingCoefficient = self.c;
                            leadingCoefficientName = @"c";
                            if (!leadingCoefficient) {
                                leadingCoefficient = self.d;
                                leadingCoefficientName = @"d";
                                if (!leadingCoefficient) {
                                    leadingCoefficient = self.e;
                                    leadingCoefficientName = @"e";
                                    if (!leadingCoefficient) {
                                        leadingCoefficient = self.f;
                                        leadingCoefficientName = @"f";
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    double(^square)(double) = ^(double sqrt) {
        return sqrt*sqrt;
    };
    
    double constant = self.f;
    
    if (leadingCoefficientName==@"f") {
        if (self.f!=1) {
            [factors addObject:[NSNumber numberWithDouble:42]];
        }
    } else if (leadingCoefficientName==@"e") {//1 degree (division)
        [factors addObject:[NSNumber numberWithDouble:(-1*constant/self.e)]];
        
    } else if (leadingCoefficientName == @"d") {//2 degree (quadratic formula)
        double discriminant = sqrt(square(self.e)-4*self.d*constant);
        double negativeB = (-1*self.e);
        double twoA = (2*self.d);
        [factors addObject:[NSNumber numberWithDouble:((negativeB+discriminant)/twoA)]];
        [factors addObject:[NSNumber numberWithDouble:((negativeB-discriminant)/twoA)]];
        
    } else if ((leadingCoefficientName == @"c") && !(forceRationalRoot)) {//3 degree (cubic formula)
        double(^cbrt)(double) = ^(double cubed) {
            return pow(cubed, 1/3);
        };
        /*double(^square)(double) = ^(double toSquare) {
            return toSquare*toSquare;
        };*/
        double(^cube)(double) = ^(double toCube) {
            return pow(toCube, 3);
        };
        /*
        double aa = self.c;
        double bb = self.d;
        double cc = self.e;
        double dd = constant;
        double p = -bb/(3*aa);
        double n = -1*square(bb) + 3*aa*cc;
        double h = -2*cube(bb) + 9*aa*bb*cc - 27*square(aa)*dd;
        double r = sqrt(4*cube(n) + square(h));
        double k = 3*cbrt(2)*aa;
        
        double x = p + cbrt(h + r)/(k) + cbrt(h - r)/(k);
        */
        double p=(-1*self.d)/(3*self.c);
        double pcubed = cube(p);
        double bcMinus3ad = self.d*self.e-3*self.c*constant;
        double sixASquared = (6*self.c*self.c);
        double q = pcubed + bcMinus3ad/sixASquared;
        double r = self.e/(3*self.c);
        double h = cube(r-(p*p));
        double n = sqrt(q*q + h);
        double firstPart = cbrt(q+n);
        double secondPart = cbrt(q-n);
        double x = firstPart + secondPart + p;
         
        //[factors addObject:[NSNumber numberWithDouble:x]];
        factors = [self syntheticDivisionPossibleRoot:x toList:factors];
        if (!factors.count) {
            forceRationalRoot=YES;
            factors = [self computeRationalRootsAndQuadraticAndLinearToArray:factors];
        } else {
            factors = [self computeRationalRootsAndQuadraticAndLinearToArray:factors];
        }
        
    } else {//4-10 degree (rational roots)
        
        NSArray *factorsOfLeadingCoefficient = [ProgramBrain factor:(int)leadingCoefficient];//factors of q
        NSArray *factorsOfConstant = [ProgramBrain factor:(int)constant];//factors of p
        NSMutableArray *possibleRationalRoots = [[NSMutableArray alloc] init];
        
        for (int n=0; n<(factorsOfLeadingCoefficient.count); n++) {//enumerate objects in factorsOfLeadingCoefficient
            for (int s=0; s<(factorsOfConstant.count); s++) {//enumerate objects in factorsOfLeadingCoefficient
                double p = [[factorsOfConstant objectAtIndex:s] doubleValue];
                double q = [[factorsOfLeadingCoefficient objectAtIndex:n] doubleValue];
                [possibleRationalRoots addObject:[NSNumber numberWithDouble:(p/q)]];
                [possibleRationalRoots addObject:[NSNumber numberWithDouble:(-1*p/q)]];//add +/- p/q to possibleRationalRoots
            }
        }
        
        for (int n=0; n<(possibleRationalRoots.count); n++) {//enumerate through possible rational roots
            double possible = [[possibleRationalRoots objectAtIndex:n] doubleValue];//to check
            factors = [self syntheticDivisionPossibleRoot:possible toList:factors];//check and add to factors and do synthetic division
        }//all rational factors have been found
        
        if ((factors.count>=1)&&(searches<10)) {//otherwise no way to find factors
            factors = [self computeRationalRootsAndQuadraticAndLinearToArray:factors];
        }
    }
    return factors;
}

@synthesize a, b, c, d, e, f, a0, b0, c0, d0, e0, x1, x2, x3, x4, x5, x6, x7, x8, x9, x10;

- (void)compute
{
    searches=0;
    forceRationalRoot=NO;
    self.a = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:5] delegate:self.delegate].value;
    self.b = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:4] delegate:self.delegate].value;
    self.c = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:3] delegate:self.delegate].value;
    self.d = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:2] delegate:self.delegate].value;
    self.e = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:1] delegate:self.delegate].value;
    self.f = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:0] delegate:self.delegate].value;
    self.a0 = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:10] delegate:self.delegate].value;
    self.b0 = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:9] delegate:self.delegate].value;
    self.c0 = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:8] delegate:self.delegate].value;
    self.d0 = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:7] delegate:self.delegate].value;
    self.e0 = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:6] delegate:self.delegate].value;
    if ((a==NIL_VALUE)||(b==NIL_VALUE)||(c==NIL_VALUE)||(d==NIL_VALUE)||(e==NIL_VALUE)||(f==NIL_VALUE)) {
        [self setOutputsToNil];
        return;
    }
    self.x1 = NIL_VALUE;
    self.x2 = NIL_VALUE;
    self.x3 = NIL_VALUE;
    self.x4 = NIL_VALUE;
    self.x5 = NIL_VALUE;
    self.x6 = NIL_VALUE;
    self.x7 = NIL_VALUE;
    self.x8 = NIL_VALUE;
    self.x9 = NIL_VALUE;
    self.x10 = NIL_VALUE;
    NSMutableArray *factors = [[NSMutableArray alloc] init];
    factors = [self computeRationalRootsAndQuadraticAndLinearToArray:factors];
    
    
    if (factors.count>=1) {
        self.x1 = [[factors objectAtIndex:0] doubleValue];
        if (factors.count>=2) {
            self.x2 = [[factors objectAtIndex:1] doubleValue];
            if (factors.count>=3) {
                self.x3 = [[factors objectAtIndex:2] doubleValue];
                if (factors.count>=4) {
                    self.x4 = [[factors objectAtIndex:3] doubleValue];
                    if (factors.count>=5) {
                        self.x5 = [[factors objectAtIndex:4] doubleValue];
                        if (factors.count>=6) {
                            self.x6 = [[factors objectAtIndex:5] doubleValue];
                            if (factors.count>=7) {
                                self.x7 = [[factors objectAtIndex:6] doubleValue];
                                if (factors.count>=8) {
                                    self.x8 = [[factors objectAtIndex:7] doubleValue];
                                    if (factors.count>=9) {
                                        self.x9 = [[factors objectAtIndex:8] doubleValue];
                                        if (factors.count>=10) {
                                            self.x10 = [[factors objectAtIndex:9] doubleValue];
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    //[factors release];
    
    
    
    //[factors release];
    [self.outputs replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%g", self.x1]];
    [self.outputs replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%g", self.x2]];
    [self.outputs replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%g", self.x3]];
    [self.outputs replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"%g", self.x4]];
    [self.outputs replaceObjectAtIndex:4 withObject:[NSString stringWithFormat:@"%g", self.x5]];
    [self.outputs replaceObjectAtIndex:5 withObject:[NSString stringWithFormat:@"%g", self.x6]];
    [self.outputs replaceObjectAtIndex:6 withObject:[NSString stringWithFormat:@"%g", self.x7]];
    [self.outputs replaceObjectAtIndex:7 withObject:[NSString stringWithFormat:@"%g", self.x8]];
    [self.outputs replaceObjectAtIndex:8 withObject:[NSString stringWithFormat:@"%g", self.x9]];
    [self.outputs replaceObjectAtIndex:9 withObject:[NSString stringWithFormat:@"%g", self.x10]];
}

@synthesize inputs, outputs;

- (NSArray *)inputs
{
    if (!inputs){
        inputs = [[NSMutableArray alloc] initWithObjects:@"k", @"j", @"i", @"h", @"g", @"f", @"e", @"d", @"c", @"b", @"a", nil];
    }
    return inputs;
}

- (NSArray *)outputs
{
    if (!outputs){
        outputs = [[NSMutableArray alloc] initWithObjects:@"x", @"x", @"x", @"x", @"x", @"x", @"x", @"x", @"x", @"x", nil];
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


@end
