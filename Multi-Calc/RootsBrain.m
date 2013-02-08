//
//  RootsBrain.m
//  Programs
//
//  Created by Lee Danilek on 8/10/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "RootsBrain.h"
#import "Equation.h"
#import "FactorBrain.h"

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
        formula= @"0=ax¹⁰+bx⁹+cx⁸+dx⁷+ex⁶+fx⁵+gx⁴+hx³+ix²+jx+k, not all inputs necessary. Solve for roots of any function degree 10 or less (if you would like it to go higher, just <a href=\"mailto:shipshapemath@me.com\">ask</a>). Outputs should be any roots accessible via rational root theorem, cubic formula, quadratic formula, and linear division and subtraction. For irrational roots, tap Graph button and zoom in on x-axis.";
    }
    return formula;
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
        [factors addObject:[[NumberValue value:possible] display]];//add to factors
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
    
    if ([leadingCoefficientName isEqual:@"f"]) {
        if (self.f) {
            NSLog(@"something went wrong");
            //[factors addObject:[NSString displayOfValue:value(42)]];
        }
    } else if ([leadingCoefficientName isEqual:@"e"]) {//1 degree (division)
        [factors addObject:[[NumberValue value:((-1*constant/self.e))] display]];
        
    } else if ([leadingCoefficientName isEqual: @"d"]) {//2 degree (quadratic formula)
        double realdiscriminant=square(self.e)-4*self.d*constant;
        NumberValue *discriminant = [[NumberValue value:realdiscriminant] squareRoot];
        NumberValue *negativeB = [[NumberValue value:-1] multiplyBy:[NumberValue value:self.e]];
        NumberValue *twoA = [[NumberValue value:2] multiplyBy:[NumberValue value:self.d]];
        NumberValue *first=[[negativeB add:discriminant] divideBy:twoA];
        NumberValue *second=[[negativeB subtract:discriminant] divideBy:twoA];
        [factors addObject:[first display]];
        [factors addObject:[second display]];
        
    } else if (([leadingCoefficientName isEqual: @"c"]) && !(forceRationalRoot)) {//3 degree (cubic formula)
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
        
        NSArray *factorsOfLeadingCoefficient = [FactorBrain factor:(int)leadingCoefficient];//factors of q
        NSArray *factorsOfConstant = [FactorBrain factor:(int)constant];//factors of p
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

@synthesize a, b, c, d, e, f, a0, b0, c0, d0, e0;

- (BOOL)graph {
    return YES;
}

- (NSArray *)equationsForGraphing {
    Equation *equation = [[FunctionEquation alloc] initWithFunction:[NSString stringWithFormat:@"%gx^10+%gx^9+%gx^8+%gx^7+%gx^6+%gx^5+%gx^4+%gx^3+%gx^2+%gx+%g", [self analyzeExpressionInput:10].value, [self analyzeExpressionInput:9].value, [self analyzeExpressionInput:8].value, [self analyzeExpressionInput:7].value, [self analyzeExpressionInput:6].value, [self analyzeExpressionInput:5].value, [self analyzeExpressionInput:4].value, [self analyzeExpressionInput:3].value, [self analyzeExpressionInput:2].value, [self analyzeExpressionInput:1].value, [self analyzeExpressionInput:0].value]];
    equation.color=[UIColor colorWithRed:0 green:.5 blue:.2 alpha:1];
    return @[equation];
}

- (BOOL)autoCalculate {
    return YES;
}

@synthesize roots=_roots;

- (void)compute
{
    searches=0;
    forceRationalRoot=NO;
    self.a = [[self.inputs objectAtIndex:5] analyzeExpression].value;
    self.b = [[self.inputs objectAtIndex:4] analyzeExpression].value;
    self.c = [[self.inputs objectAtIndex:3] analyzeExpression].value;
    self.d = [[self.inputs objectAtIndex:2] analyzeExpression].value;
    self.e = [[self.inputs objectAtIndex:1] analyzeExpression].value;
    self.f = [[self.inputs objectAtIndex:0] analyzeExpression].value;
    self.a0 = [[self.inputs objectAtIndex:10] analyzeExpression].value;
    self.b0 = [[self.inputs objectAtIndex:9] analyzeExpression].value;
    self.c0 = [[self.inputs objectAtIndex:8] analyzeExpression].value;
    self.d0 = [[self.inputs objectAtIndex:7] analyzeExpression].value;
    self.e0 = [[self.inputs objectAtIndex:6] analyzeExpression].value;
    if ((a==NIL_VALUE)||(b==NIL_VALUE)||(c==NIL_VALUE)||(d==NIL_VALUE)||(e==NIL_VALUE)||(f==NIL_VALUE)) {
        self.outputs=[NSArray arrayWithObjects:@"Invalid", @"", @"", @"", @"", @"", @"", @"", @"", @"", nil];
        return;
    }
    NSMutableArray *factors = [[NSMutableArray alloc] init];
    factors = [self computeRationalRootsAndQuadraticAndLinearToArray:factors];///will be full of STRINGS!
    
    self.roots=[NSSet setWithArray:factors];
    self.outputs=[NSArray arrayWithArray:factors];
}

@synthesize inputTitles=_inputTitles;
@synthesize outputs=_outputs;
- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [[NSMutableArray alloc] initWithObjects:@"k", @"j", @"i", @"h", @"g", @"f", @"e", @"d", @"c", @"b", @"a", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputs {
    if (!_outputs) {
        _outputs=[NSArray array];
    }
    return _outputs;
}

- (NSArray *)outputTitles
{
    NSMutableArray *outputTitles=[NSMutableArray arrayWithCapacity:self.outputs.count];
    for (int n=0; n<self.outputs.count; n++) {
        [outputTitles addObject:@"x"];
    }
    return [outputTitles copy];
}

@end
