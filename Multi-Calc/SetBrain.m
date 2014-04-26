//
//  SetBrain.m
//  Calculator
//
//  Created by Lee Danilek on 12/2/11.
//  Copyright (c) 2011 Hanover High School. All rights reserved.
//



#import "SetBrain.h"

@implementation SetBrain

#define INITIAL_DATA_SET_SIZE 50

- (unsigned int)dataSetSize {
    if (!_dataSetSize) {
        _dataSetSize=50;//don't want to reload because gets glitchy, make this number big
    }
    return _dataSetSize;
}

- (void)compute
{
    mean=0;
    geometricmean=1;
    standardDeviation=0;
    sample=0;
    mode=0;
    NSMutableArray *mutableset = [NSMutableArray array];
    for (NSString *value in self.inputs) {
        if (value.length) {
            double valueDouble = [value analyzeExpression].value;
            if (isnan(valueDouble)) {
                self.outputs=[NSArray arrayWithObjects:@"Invalid", @"Input", @"Try", @"Again", nil];
                return;
            }
            [mutableset addObject:[NSNumber numberWithDouble:valueDouble]];
        }
    }
    NSArray *set = [mutableset sortedArrayUsingSelector:@selector(compare:)];//sort
    double amount = [set count];
    while (amount>=self.dataSetSize) {
        //not enough inputs, must make more
        self.dataSetSize++;
    }
    if (!amount)return;
	
    //add programming stuff
    if ([ProgramBrain isOdd:amount]) {
        int index = floor((amount/2)+1);
        median = [[set objectAtIndex:index-1] doubleValue];
    } else {
        double first = [[set objectAtIndex:floor((amount/2)+1)-1] doubleValue];
        double second = [[set objectAtIndex:floor(amount/2)-1] doubleValue];
        median = (first+second)/2;
    }
    
    range = [[set lastObject] doubleValue]-[[set objectAtIndex:0] doubleValue];
    
    NSMutableArray *zeros = [NSMutableArray arrayWithCapacity:20];
    for (NSNumber *value in set) {
        NSLog(@"value: %@", value);
        [zeros addObject:[NSNumber numberWithInt:0]];
    }
    NSMutableDictionary *occurances = [NSMutableDictionary dictionaryWithObjects:[zeros copy] forKeys:set];
    int oftenness = 0;
    
    for (NSNumber *value in set) {
        double valueDouble = [value doubleValue];
        
        //mode
        int newOftenness = ([[occurances objectForKey:value] doubleValue]+1);
        [occurances setObject:[NSNumber numberWithInt:newOftenness] forKey:value];
        if (newOftenness>oftenness) {mode = valueDouble; oftenness=newOftenness;}
        
        //mean
        mean += valueDouble;
        
        //geometric mean
        geometricmean *= valueDouble;
        
    }
    mean/=amount;
    double exponent = 1/amount;
    geometricmean = pow(geometricmean, exponent);
    
    //standardDeviation
    double sum = 0;
    for (NSNumber *value in set) {
        double valueMinusMeanSquared = [value doubleValue]-mean;
        valueMinusMeanSquared = pow(valueMinusMeanSquared, 2);
        sum+=valueMinusMeanSquared;
    }
    double otherSum = sum;
    sum/=amount;
    standardDeviation=sqrt(sum);
    otherSum/=(amount-1);
    sample=sqrt(otherSum);
    
    self.outputs=[NSArray arrayWithObjects:[NSString displayOfDouble:mean], [NSString displayOfDouble:range], [NSString displayOfDouble:mode], [NSString displayOfDouble:median], [NSString displayOfDouble:geometricmean], [NSString displayOfDouble:standardDeviation], [NSString displayOfDouble:sample], nil];
}

@synthesize outputTitles=_outputTitles;
@synthesize inputs=_inputs;

- (NSMutableArray *)inputTitles
{
    NSMutableArray *inputTitles = [[NSMutableArray alloc] init];
    for (int n=0; n<self.dataSetSize; n++) {
        [inputTitles addObject:@"n"];
    }
    return inputTitles;
}

- (NSArray *)inputs {
    if (!_inputs) {
        _inputs=[[NSMutableArray alloc] initWithArray:@[[NSString string]]];
    }
    while (_inputs.count<self.inputTitles.count) {
        _inputs=[_inputs arrayByAddingObject:@""];
    }
    return _inputs;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = [[NSMutableArray alloc] initWithObjects:@"Mean", @"Range", @"Mode", @"Median", @"GeoMean", @"Pop SD", @"Sample SD", nil];
    }
    return _outputTitles;
}

- (BOOL)onlyOneInput {
    return NO;
}

@synthesize formula, name;

- (NSString *)name
{
    if (!name){
        name = @"Data Set";
    }
    return name;
}

- (NSString *)formula
{
    if (!formula){
        formula = @"<p>Input values in set, output set statistics: mean, range, mode, median, geometric mean, population standard of deviation, and sample standard of deviation.</p><p>Mode calculates to be the lowest value of the highest frequency.</p><p>Calculations:<p><ul><li>Mean = sum/amount</li><li>Range = Highest-Lowest</li><li>Mode is the lowest value which has the highest frequency</li><li>Median is the middle or average of middles</li><li>Geometric Mean is multiplied and taken the (amount) root</li><li>Population standard of deviation is range of normalcy in entire population</li><li>Sample sandard of deviation is range of normalcy in sample of a population</li>";
    }
    return formula;
}

- (BOOL)autoCalculate {
    return YES;
}

@end
