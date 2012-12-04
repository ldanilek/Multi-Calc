//
//  FunctionAnalyzeBrain.m
//  Multi-Calc
//
//  Created by Lee Danilek on 12/2/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "FunctionAnalyzeBrain.h"
#import "Expression.h"
#import "Equation.h"

@implementation FunctionAnalyzeBrain


@synthesize inputTitles=_inputTitles;
@synthesize outputTitles=_outputTitles;

- (NSString *)variable {
    if (!_variable.length) {
        return [self.expression independentVariable];
    }
    return _variable;
}

- (void)loadInputs {
    self.variable=[self.inputs objectAtIndex:2];
    self.expression = [Expression expressionForString:[self.inputs objectAtIndex:0]];
    self.guess = [self analyzeExpressionInput:1].value;
}

- (void)setExpression:(id<MathExpressionProtocol>)expression {
    _expression=expression;
    self.function=[expression functionWithVariable:self.variable];
    self.minMaxFinder = [expression maximaAndMinimaWithIndependentVariable:self.variable];
    self.rootFinder = [expression rootWithVariable:self.variable];
    self.inflectionFinder = [expression inflectionPointWithVariable:self.variable];
}

#define PRECISION 100

- (void)setGuess:(double)guess {
    _guess=guess;
    self.minMaxValue=self.minMaxFinder(guess, PRECISION);
    self.inflectionPoint = self.inflectionFinder(guess, PRECISION);
    self.root = self.rootFinder(guess, PRECISION);
    double slope = [self.expression slopeWithRespectTo:self.variable](guess);
    double concavity = [self.expression concavityWithRespectTo:self.variable](guess);
    if (!slope) {
        slope = [self.expression slopeWithRespectTo:self.variable](guess+.1);
    }
    if (!concavity) {
        concavity = [self.expression concavityWithRespectTo:self.variable](guess+.1);
    }
    self.concaveUp=concavity>0;
    self.increasing=slope>0;
    
    if (self.minMaxValue==NIL_VALUE) {
        self.minMaxValue=self.minMaxFinder(guess+.1, PRECISION);//if exact, won't work, so move by .1
    }
    if (self.root==NIL_VALUE) {
        self.root=self.rootFinder(guess+.1, PRECISION);
    }
    if (self.inflectionPoint==NIL_VALUE) {
        self.inflectionPoint=self.inflectionFinder(guess+.1, PRECISION);
    }
    if (self.minMaxValue<pow(10, -10)) {
        if (self.minMaxValue>-1*pow(10, -10)) {
            self.minMaxValue=0;
        }
    }
}

#define INCREMENT_TO_SEARCH 2
#define LESS_PRECISION 15
#define TIMES_TO_GET_CLOSE 10

- (void)setConcaveUp:(BOOL)concaveUp {
    _concaveUp=concaveUp;
    
    //now find interval
    BOOL foundStart=NO;
    BOOL foundEnd=NO;
    
    RootOneVariable inflectionFinder = self.inflectionFinder;
    
    double inputGuess = self.guess;
    double guess=inputGuess;
    int count=0;
    while (!(foundStart&&foundEnd)||count<TIMES_TO_GET_CLOSE) {//find the interval's beginning and end
        count++;
        double inflectionPoint = inflectionFinder(guess, LESS_PRECISION);
        if (inflectionPoint==NIL_VALUE) {
            inflectionPoint=inflectionFinder(guess+.1, LESS_PRECISION);
        }
        if (inflectionPoint!=NIL_VALUE) {
            if ((inflectionPoint<=inputGuess)) {
                //start!
                if (!foundStart) {
                    foundStart=YES;
                    self.concavityIntervalStart = inflectionPoint;
                } else {
                    //check if closer to guess than other
                    if (absolute(inflectionPoint-inputGuess)<absolute(self.concavityIntervalStart-inputGuess)) {
                        self.concavityIntervalStart=inflectionPoint;
                    }
                }
            } else if (inflectionPoint>inputGuess) {
                //end!
                if (!foundEnd) {
                    foundEnd=YES;
                    self.concavityIntervalEnd = inflectionPoint;
                } else {
                    //check if closer to guess
                    if (absolute(inflectionPoint-inputGuess)<absolute(self.concavityIntervalEnd-inputGuess)) {
                        self.concavityIntervalEnd=inflectionPoint;
                    }
                }
                
            }
        }
        if (foundStart) {
            //look for end
            guess+=INCREMENT_TO_SEARCH;
        } else {
            //look for start
            guess-=INCREMENT_TO_SEARCH;
        }
        
#define POSITIVE_INFINITY 1238387
#define NEGATIVE_INFINITY -1238387
        if (count>100) {
            if (!foundEnd) {
                foundEnd=YES;
                self.concavityIntervalEnd=POSITIVE_INFINITY;
            }
            if (!foundStart) {
                foundStart = YES;
                self.concavityIntervalStart=NEGATIVE_INFINITY;
            }
            //break out of infinite loop resulting from infinite or negatively infinite concavity
        }
    }
}

- (void)setIncreasing:(BOOL)increasing {
    _increasing=increasing;
    
    //now find interval
    BOOL foundStart=NO;
    BOOL foundEnd=NO;
    
    double guess=self.guess;
    int count=0;
    while (!(foundStart&&foundEnd)||count<TIMES_TO_GET_CLOSE) {//find the interval's beginning and end
        count++;
        double criticalPoint = self.minMaxFinder(guess, LESS_PRECISION);
        if (criticalPoint==NIL_VALUE) {
            criticalPoint=self.minMaxFinder(guess+.1, LESS_PRECISION);
        }
        if (criticalPoint!=NIL_VALUE) {
            if ((criticalPoint<=self.guess)) {
                //start!
                if (!foundStart) {
                    foundStart=YES;
                    self.directionIntervalStart = criticalPoint;
                } else {
                    //check if closer to guess than other
                    if (absolute(criticalPoint-self.guess)<absolute(self.directionIntervalStart-self.guess)) {
                        self.directionIntervalStart=criticalPoint;
                    }
                }
            } else if ((criticalPoint>self.guess)) {
                //end!
                if (!foundEnd) {
                    foundEnd=YES;
                    self.directionIntervalEnd = criticalPoint;
                } else {
                    //check if closer to guess
                    if (absolute(criticalPoint-self.guess)<absolute(self.directionIntervalEnd-self.guess)) {
                        self.directionIntervalEnd=criticalPoint;
                    }
                }
            }
        }
        
        if (foundStart) {
            //look for end
            guess+=INCREMENT_TO_SEARCH;
        } else {
            //look for start
            guess-=INCREMENT_TO_SEARCH;
        }
        
        if (count>100) {
            if (!foundEnd) {
                foundEnd=YES;
                self.directionIntervalEnd=POSITIVE_INFINITY;
            }
            if (!foundStart) {
                foundStart = YES;
                self.directionIntervalStart=NEGATIVE_INFINITY;
            }
            //break out of infinite loop resulting from infinite or negatively infinite interval
        }
    }
}

- (void)setMinMaxValue:(double)minMaxValue {
    _minMaxValue=minMaxValue;
    self.y = [self.expression functionWithVariable:self.variable](minMaxValue);
    self.minMaxType = [self.expression typeOfPoint:minMaxValue forVariable:self.variable];
}

- (void)setInflectionPoint:(double)inflectionPoint {
    _inflectionPoint=inflectionPoint;
    self.inflectionY=self.function(inflectionPoint);
}

- (BOOL)inputsGood {
	return YES;
}

- (void)compute
{
	[self loadInputs];
    
	if (![self inputsGood]) return;
    //add programming stuff
    
    [self loadOutputs];
}

- (void)loadOutputs {
    
    NSString *valueDisplay = [NSString displayOfDouble:self.minMaxValue];
    NSString *yDisplay=[NSString displayOfDouble:self.y];
    NSString *critical = [NSString stringWithFormat:@"(%@, %@)", valueDisplay, yDisplay];
    if (self.minMaxValue == NIL_VALUE) {
        critical=@"None";
    }
    NSString *root = [NSString stringWithFormat:@"(%@, 0)",[NSString displayOfDouble:self.root]];
    if (self.root==NIL_VALUE) {
        root=@"None";
    }
    NSString *inflection = [NSString stringWithFormat:@"(%@, %@)", [NSString displayOfDouble:self.inflectionPoint], [NSString displayOfDouble:self.inflectionY]];
    if (self.inflectionPoint==NIL_VALUE) {
        inflection=@"None";
    }
    NSString *(^display)(double) = ^(double value) {
        NSString *disp;
        if (value==POSITIVE_INFINITY) {
            disp=INFINITY_SYMBOL;
        } else if (value==NEGATIVE_INFINITY) {
            disp = [@"-" stringByAppendingString:INFINITY_SYMBOL];
        } else {
            disp = [NSString displayOfDouble:value];
        }
        return disp;
    };
    NSString *concavity = [NSString stringWithFormat:@"(%@, %@)", display(self.concavityIntervalStart), display(self.concavityIntervalEnd)];
    NSString *direction = [NSString stringWithFormat:@"[%@, %@]", display(self.directionIntervalStart), display(self.directionIntervalEnd)];
    
    self.outputs=[NSArray arrayWithObjects:root, critical, inflection, direction, concavity, [[self.expression derivativeWithRespectTo:self.variable] display], [[self.expression secondDerivativeWithRespectTo:self.variable] display], nil];
}


- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [NSArray arrayWithObjects:@"Expression", @"Guess", @"variable", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles
{
    NSString *typeString;
    switch (self.minMaxType) {
        case TypeInflection:
            typeString=@"Infl:";
            break;
            
        case TypeMaximum:
            typeString=@"Maximum:";
            break;
            
        case TypeMinumum:
            typeString=@"Minimum:";
            break;
            
        default:
            typeString=@"Critical:";
            break;
    }
    NSString *concavity = @"Concave ↓:";
    if (self.concaveUp) {
        concavity=@"Concave ↑:";
    }
    NSString *direction = @"Decreasing:";
    if (self.increasing) {
        direction=@"Increasing:";
    }
    return [NSArray arrayWithObjects:@"root:", typeString, @"Inflection:", direction, concavity, @"Derivative", @"2nd Derivative", nil];
}

@synthesize formula=_formula;
@synthesize name=_name;

- (NSString *)name
{
    if (!_name){
        _name = @"Analyze Function";
    }
    return _name;
}

- (NSString *)formula
{
    if (!_formula){
        _formula = @"Tap 'Graph' button in bottom left corner to graph function with critical points, roots, and inflection points marked and labeled.";
    }
    return _formula;
}

- (BOOL)autoCalculate {
    return NO;
}

- (BOOL)graph {
    return YES;
}

- (NSArray *)equationsForGraphing {
	
    Equation *expression = [self.expression equationColored:[UIColor blackColor]];
    expression.displayInfo=YES;
    Expression *firstDeriv = [self.expression derivativeWithRespectTo:self.variable];
    Expression *secondDeriv = [self.expression secondDerivativeWithRespectTo:self.variable];
    Equation *first = [firstDeriv equationColored:[UIColor greenColor]];
    Equation *second = [secondDeriv equationColored:[UIColor yellowColor]];
    
    return @[expression, first, second];
}

@end
