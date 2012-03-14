//
//  SetBrain.m
//  Calculator
//
//  Created by Lee Danilek on 12/2/11.
//  Copyright (c) 2011 Hanover High School. All rights reserved.
//



#import "SetBrain.h"

@implementation SetBrain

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
            double valueDouble = [value analyzeExpressionDelegate:self.delegate].value;
            if (valueDouble==NIL_VALUE) {
                self.outputs=[NSArray arrayWithObjects:@"Invalid", @"Input", @"Try", @"Again", nil];
                return;
            }
            [mutableset addObject:[NSNumber numberWithDouble:valueDouble]];
        }
    }
    NSArray *set = [mutableset sortedArrayUsingSelector:@selector(compare:)];//sort
    double amount = [set count];
    if (amount<2) return;
	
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
    
    self.outputs=[NSArray arrayWithObjects:[NSString stringWithFormat:@"%g", mean], [NSString stringWithFormat:@"%g", range], [NSString stringWithFormat:@"%g", mode], [NSString stringWithFormat:@"%g", median], [NSString stringWithFormat:@"%g", geometricmean], [NSString stringWithFormat:@"%g", standardDeviation], [NSString stringWithFormat:@"%g", sample], nil];
}

@synthesize inputTitles=_inputTitles, outputTitles=_outputTitles;

- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [[NSMutableArray alloc] initWithObjects:@"n", @"n", @"n", @"n", @"n", @"n", @"n", @"n", @"n", @"n", @"n", @"n", @"n", @"n", @"n", @"n", @"n", @"n", @"n", @"n", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = [[NSMutableArray alloc] initWithObjects:@"Mean", @"Range", @"Mode", @"Med", @"GeoMean", @"PSD", @"SSD", nil];
    }
    return _outputTitles;
}

@synthesize onlyOneInput;

- (BOOL)onlyOneInput {
    return NO;
}

@synthesize formula, name;

- (NSString *)name
{
    if (!name){
        name = @"Set";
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

@end
