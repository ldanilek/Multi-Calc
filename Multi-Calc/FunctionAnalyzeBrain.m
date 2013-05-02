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


#define INTERVALS 10//intervals to each side of guess interval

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
    
    if (isnan(self.minMaxValue)) {
        self.minMaxValue=self.minMaxFinder(guess+.1, PRECISION);//if exact, won't work, so move by .1
    }
    if (isnan(self.root)) {
        self.root=self.rootFinder(guess+.1, PRECISION);
    }
    if (isnan(self.inflectionPoint)) {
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

- (double *)concavityIntervalEnds {
    if (!_concavityIntervalEnds) {
        _concavityIntervalEnds=malloc((2*INTERVALS+1)*sizeof(double));
    }
    return _concavityIntervalEnds;
}

- (double *)concavityIntervalStarts {
    if (!_concavityIntervalStarts) {
        _concavityIntervalStarts=malloc((2*INTERVALS+1)*sizeof(double));
    }
    return _concavityIntervalStarts;
}

- (double *)directionIntervalEnds {
    if (!_directionIntervalEnds) {
        _directionIntervalEnds=malloc((2*INTERVALS+1)*sizeof(double));
    }
    return _directionIntervalEnds;
}

- (double *)directionIntervalStarts {
    if (!_directionIntervalStarts) {
        _directionIntervalStarts=malloc((2*INTERVALS+1)*sizeof(double));
    }
    return _directionIntervalStarts;
}

- (void)directionInterval:(unsigned int)index from:(double)start to:(double)end {
    double *startPtr = self.directionIntervalStarts+index;//pointer addition
    double *endPtr = self.directionIntervalEnds+index;
    
    *startPtr = start;
    *endPtr = end;
}

- (void)concavityInterval:(unsigned int)index from:(double)start to:(double)end {
    double *startPtr = self.concavityIntervalStarts+index;//pointer addition
    double *endPtr = self.concavityIntervalEnds+index;
    
    *startPtr = start;
    *endPtr = end;
}

#define POSITIVE_INFINITY 1238387
#define NEGATIVE_INFINITY -1238387


static int indexForStorageOfValueAtCreationIndex(int creationIndex) {//created in middle first, then ten going right and ten going left from middle
    if (!creationIndex) {
        return INTERVALS;
    } else if (creationIndex<=INTERVALS) {//from 1 to 10
        return creationIndex+INTERVALS;
    } else {//from 11 to 20, convert to 9 to 0
        //now going backward, gets complicated
        //c-20=-1(i-0)
        return 2*INTERVALS-creationIndex;
    }
}

- (void)setConcaveUp:(BOOL)concaveUp {
    _concaveUp=concaveUp;
    
    self.concavityIntervalOutputTitles=nil;
    self.concavityIntervalOutputs=nil;
    
    //new intervals
    self.concavityIntervalStarts=nil;
    self.concavityIntervalEnds=nil;
    
    Root inflectionFinder = self.inflectionFinder;
    
    double inputGuess = self.guess;
    double guess;
    double firstIntervalStart;
    
    double concavityIntervalStart = 0;
    double concavityIntervalEnd = 0;
    for (int intervalIndex=0; intervalIndex<21; intervalIndex++) {//one time around input guess
        
        //now find interval
        BOOL foundStart=NO;
        BOOL foundEnd=NO;
        
        BOOL shouldCalculate = YES;//will be no if found end
        
        if (intervalIndex&&intervalIndex<INTERVALS+1) {//move forward
            if (concavityIntervalEnd==POSITIVE_INFINITY||isnan(concavityIntervalEnd)) {
                shouldCalculate=NO;
            }
            inputGuess = concavityIntervalEnd+.1;
        } else if (intervalIndex==INTERVALS+1) {//move backward
            if (firstIntervalStart==NEGATIVE_INFINITY||isnan(firstIntervalStart)) {
                shouldCalculate=NO;
            }
            inputGuess = firstIntervalStart-.1;
        } else if (intervalIndex>INTERVALS+1) {
            if (concavityIntervalStart==NEGATIVE_INFINITY||isnan(concavityIntervalStart)) {
                shouldCalculate=NO;
            }
            inputGuess=concavityIntervalStart-.1;
        }
        guess=inputGuess;
        
        if (shouldCalculate) {
            int count=0;
            while (!(foundStart&&foundEnd)||count<TIMES_TO_GET_CLOSE) {//find the interval's beginning and end
                count++;
                double inflectionPoint = inflectionFinder(guess, LESS_PRECISION);
                if (isnan(inflectionPoint)) {
                    inflectionPoint=inflectionFinder(guess+.1, LESS_PRECISION);
                }
                if (!isnan(inflectionPoint)) {
                    if ((inflectionPoint<=inputGuess)) {
                        //start!
                        if (!foundStart) {
                            foundStart=YES;
                            concavityIntervalStart = inflectionPoint;
                        } else {
                            //check if closer to guess than other
                            if (ABS(inflectionPoint-inputGuess)<ABS(concavityIntervalStart-inputGuess)) {
                                concavityIntervalStart=inflectionPoint;
                            }
                        }
                    } else if (inflectionPoint>inputGuess) {
                        //end!
                        if (!foundEnd) {
                            foundEnd=YES;
                            concavityIntervalEnd = inflectionPoint;
                        } else {
                            //check if closer to guess
                            if (ABS(inflectionPoint-inputGuess)<ABS(concavityIntervalEnd-inputGuess)) {
                                concavityIntervalEnd=inflectionPoint;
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
                        concavityIntervalEnd=POSITIVE_INFINITY;
                    }
                    if (!foundStart) {
                        foundStart = YES;
                        concavityIntervalStart=NEGATIVE_INFINITY;
                    }
                    //break out of infinite loop resulting from infinite or negatively infinite concavity
                }
                if (!intervalIndex) {
                    //store start interval
                    firstIntervalStart=concavityIntervalStart;
                }
            }
        } else {
            concavityIntervalStart=nan("interval not started");
            concavityIntervalEnd=nan("interval not ended");
        }
        
        [self concavityInterval:indexForStorageOfValueAtCreationIndex(intervalIndex) from:concavityIntervalStart to:concavityIntervalEnd];
    }
    
}

- (void)setIncreasing:(BOOL)increasing {
    _increasing=increasing;
    
    self.directionIntervalOutputs=nil;
    self.directionIntervalOutputTitles=nil;
    self.directionIntervalEnds=nil;
    self.directionIntervalStarts=nil;
    
    Root criticalFinder = self.minMaxFinder;
    
    double inputGuess = self.guess;
    double guess;
    double firstIntervalStart;
    
    double directionIntervalStart = 0;
    double directionIntervalEnd = 0;
    for (int intervalIndex=0; intervalIndex<21; intervalIndex++) {
        //now find interval
        BOOL foundStart=NO;
        BOOL foundEnd=NO;
        
        BOOL shouldCalculate = YES;//will be no if found end
        
        //first at guess, then indexes 1-10 go forward, then indices 11 to 20 go backward
        if (intervalIndex&&intervalIndex<=INTERVALS) {//move forward
            if (directionIntervalEnd==POSITIVE_INFINITY||isnan(directionIntervalEnd)) {
                shouldCalculate=NO;
            }
            inputGuess = directionIntervalEnd+.1;
            foundStart=YES;
            directionIntervalStart = directionIntervalEnd;
        } else if (intervalIndex==INTERVALS+1) {//move backward at eleven
            if (firstIntervalStart==NEGATIVE_INFINITY||isnan(firstIntervalStart)) {
                shouldCalculate=NO;
            }
            inputGuess = firstIntervalStart-.1;
            foundEnd=YES;
            directionIntervalEnd = firstIntervalStart;
        } else if (intervalIndex>INTERVALS+1) {
            if (directionIntervalStart==NEGATIVE_INFINITY||isnan(directionIntervalStart)) {
                shouldCalculate=NO;
            }
            inputGuess=directionIntervalStart-.1;
            foundEnd=YES;
            directionIntervalEnd = directionIntervalStart;
        }
        guess=inputGuess;
        
        int count=0;
        
        if (shouldCalculate) {
            while (!(foundStart&&foundEnd)||count<TIMES_TO_GET_CLOSE) {//find the interval's beginning and end
                count++;
                double criticalPoint = criticalFinder(guess, LESS_PRECISION);
                if (isnan(criticalPoint)) {
                    criticalPoint=criticalFinder(guess+.1, LESS_PRECISION);
                }
                if (!isnan(criticalPoint)) {
                    if ((criticalPoint<=inputGuess)) {
                        //start!
                        if (!foundStart) {
                            foundStart=YES;
                            directionIntervalStart = criticalPoint;
                        } else {
                            //check if closer to guess than other
                            if (ABS(criticalPoint-inputGuess)<ABS(directionIntervalStart-inputGuess)) {
                                directionIntervalStart=criticalPoint;
                            }
                        }
                    } else if ((criticalPoint>self.guess)) {
                        //end!
                        if (!foundEnd) {
                            foundEnd=YES;
                            directionIntervalEnd = criticalPoint;
                        } else {
                            //check if closer to guess
                            if (ABS(criticalPoint-inputGuess)<ABS(directionIntervalEnd-inputGuess)) {
                                directionIntervalEnd=criticalPoint;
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
                        directionIntervalEnd=POSITIVE_INFINITY;
                    }
                    if (!foundStart) {
                        foundStart = YES;
                        directionIntervalStart=NEGATIVE_INFINITY;
                    }
                    //break out of infinite loop resulting from infinite or negatively infinite interval
                }
                
                if (!intervalIndex) {
                    //store start interval
                    firstIntervalStart=directionIntervalStart;
                }
            }
        } else {
            directionIntervalEnd=nan("interval not ended");
            directionIntervalStart=nan("interval not started");
        }
        [self directionInterval:indexForStorageOfValueAtCreationIndex(intervalIndex) from:directionIntervalStart to:directionIntervalEnd];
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

static NSString *display(double value) {
    NSString *disp;
    if (value==POSITIVE_INFINITY) {
        disp=INFINITY_SYMBOL;
    } else if (value==NEGATIVE_INFINITY) {
        disp = [@"-" stringByAppendingString:INFINITY_SYMBOL];
    } else {
        disp = [NSString displayOfDouble:value];
    }
    return disp;
}

- (NSArray *)concavityIntervalOutputs {
    if (!_concavityIntervalOutputs) {
        NSMutableArray *outputs = [NSMutableArray array];
        
        __block int intervalIndex = 0;
        NSString *(^concavityMaker)(void) = ^ {
            double concavityStart = *(self.concavityIntervalStarts+intervalIndex);
            double concavityEnd = *(self.concavityIntervalEnds+intervalIndex);
            NSString *concavity = [NSString stringWithFormat:@"(%@, %@)", display(concavityStart), display(concavityEnd)];
            intervalIndex++;
            if ([concavity containsString:@"Invalid"]) {
                concavity=nil;
            }
            return concavity;
        };
        
        for (int index=0; index<(2*INTERVALS+1); index++) {
            NSString *string = concavityMaker();
            if (string) {
                [outputs addObject:string];
            }
        }
        _concavityIntervalOutputs = [outputs copy];
    }
    return _concavityIntervalOutputs;
}

- (NSArray *)concavityIntervalOutputTitles {
    if (!self.expression) {
        return @[@"Concave"];
    }
    if (!_concavityIntervalOutputTitles) {
        NSMutableArray *outputTitles= [NSMutableArray array];
        Function secondDeriv = [[self.expression secondDerivativeWithRespectTo:self.variable] functionWithVariable:self.variable];
        int count = [self concavityIntervalOutputs].count;
        int realIndex = 0;
        for (int index=0; index<count; index++) {
            
            double start = *(self.concavityIntervalStarts+realIndex);
            double end = *(self.concavityIntervalEnds+realIndex);
            
            while (isnan(start)) {
                realIndex++;
                start = *(self.concavityIntervalStarts+realIndex);
                end = *(self.concavityIntervalEnds+realIndex);
            }
            while (isnan(end)) {
                realIndex++;
                start = *(self.concavityIntervalStarts+realIndex);
                end = *(self.concavityIntervalEnds+realIndex);
            }
            if (start==NEGATIVE_INFINITY) {
                start = end-2;
            }
            if (end==POSITIVE_INFINITY) {
                end = start+2;
            }
            
            double average = (start+end)/2;
            double concativity = secondDeriv(average);
            BOOL concaveUp = concativity>0;
            
            NSString *concavity = @"Concave↓:";
            if (concaveUp) {
                concavity=@"Concave↑:";
            }
            [outputTitles addObject:concavity];
            realIndex++;
        }
        _concavityIntervalOutputTitles = [outputTitles copy];
    }
    return _concavityIntervalOutputTitles;
}

- (NSArray *)directionIntervalOutputs {
    if (!_directionIntervalOutputs) {
        NSMutableArray *outputs = [NSMutableArray array];
        
        __block int intervalIndex = 0;
        NSString *(^directionMaker)(void) = ^ {
            NSString *startSymbol = @"[";
            NSString *endSymbol = @"]";
            
            NSString *start = display(*(self.directionIntervalStarts+intervalIndex));
            NSString *end = display(*(self.directionIntervalEnds+intervalIndex));
            
            if ([start containsString:INFINITY_SYMBOL]) {
                startSymbol=@"(";
            }
            if ([end containsString:INFINITY_SYMBOL]) {
                endSymbol=@")";
            }
            
            NSString *direction = [NSString stringWithFormat:@"%@%@, %@%@", startSymbol, start, end, endSymbol];
            intervalIndex++;
            if ([direction containsString:@"Invalid"]) {
                direction=nil;
            }
            return direction;
        };
        
        for (int index=0; index<(2*INTERVALS+1); index++) {
            NSString *string = directionMaker();
            if (string) {
                [outputs addObject:string];
            }
        }
        _directionIntervalOutputs = [outputs copy];
    }
    return _directionIntervalOutputs;
}

- (NSArray *)directionIntervalOutputTitles {
    if (!self.expression) {
        return @[@"Increasing"];
    }
    if (!_directionIntervalOutputTitles) {
        NSMutableArray *outputTitles= [NSMutableArray array];
        Function deriv = [[self.expression derivativeWithRespectTo:self.variable] functionWithVariable:self.variable];
        int count = [self directionIntervalOutputs].count;
        int realIndex = 0;
        for (int index=0; index<count; index++) {
            
            double start = *(self.directionIntervalStarts+realIndex);
            double end = *(self.directionIntervalEnds+realIndex);
            
            while (isnan(start)) {
                realIndex++;
                start = *(self.directionIntervalStarts+realIndex);
                end = *(self.directionIntervalEnds+realIndex);
            }
            while (isnan(end)) {
                realIndex++;
                start = *(self.directionIntervalStarts+realIndex);
                end = *(self.directionIntervalEnds+realIndex);
            }
            if (start==NEGATIVE_INFINITY) {
                start = end-2;
            }
            if (end==POSITIVE_INFINITY) {
                end = start+2;
            }
            
            double average = (start+end)/2;
            double slope = deriv(average);
            BOOL slopeUp = slope>0;
            
            NSString *directionString = @"Decreasing↓:";
            if (slopeUp) {
                directionString=@"Increasing↑:";
            }
            [outputTitles addObject:directionString];
            realIndex++;
        }
        _directionIntervalOutputTitles = [outputTitles copy];
    }
    return _directionIntervalOutputTitles;
}

- (void)loadOutputs {
    
    NSString *valueDisplay = [NSString displayOfDouble:self.minMaxValue];
    NSString *yDisplay=[NSString displayOfDouble:self.y];
    NSString *critical = [NSString stringWithFormat:@"(%@, %@)", valueDisplay, yDisplay];
    if (isnan(self.minMaxValue)) {
        critical=@"None";
    }
    NSString *root = [NSString stringWithFormat:@"(%@, 0)",[NSString displayOfDouble:self.root]];
    if (isnan(self.root)) {
        root=@"None";
    }
    NSString *inflection = [NSString stringWithFormat:@"(%@, %@)", [NSString displayOfDouble:self.inflectionPoint], [NSString displayOfDouble:self.inflectionY]];
    if (isnan(self.inflectionPoint)) {
        inflection=@"None";
    }
    
    self.outputs=[NSArray arrayWithObjects:root, critical, inflection, nil];
    
    self.outputs = [self.outputs arrayByAddingObjectsFromArray:[self directionIntervalOutputs]];
    self.outputs = [self.outputs arrayByAddingObjectsFromArray:[self concavityIntervalOutputs]];
    
    self.outputs = [self.outputs arrayByAddingObjectsFromArray:@[[[self.expression derivativeWithRespectTo:self.variable] display], [[self.expression secondDerivativeWithRespectTo:self.variable] display]]];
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
            typeString=@"Critical Inflect:";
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
    NSArray *outputs = @[@"Root:", typeString, @"Inflection:"];
    outputs = [outputs arrayByAddingObjectsFromArray:[self directionIntervalOutputTitles]];
    outputs = [outputs arrayByAddingObjectsFromArray:[self concavityIntervalOutputTitles]];
    outputs = [outputs arrayByAddingObjectsFromArray:@[@"Derivative:", @"2nd Derivative:"]];
    return outputs;
}

@synthesize formula=_formula;
@synthesize name=_name;

- (NSString *)name
{
    if (!_name) {
        _name = @"Function";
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
    if (!self.expression) {
        [self compute];
    }
	
    Equation *expression = [self.expression equationColored:[UIColor blackColor]];
    expression.displayInfo=YES;
    Expression *firstDeriv = [self.expression derivativeWithRespectTo:self.variable];
    Expression *secondDeriv = [self.expression secondDerivativeWithRespectTo:self.variable];
    Equation *first = [firstDeriv equationColored:[UIColor greenColor]];
    Equation *second = [secondDeriv equationColored:[UIColor yellowColor]];
    
    return @[expression, first, second];
}

@end
