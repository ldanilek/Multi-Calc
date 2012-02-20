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
    range=0;
    standardDeviation=0;
    sample=0;
    mode=0;
    median=0;
    NSMutableArray *mutableset = [NSMutableArray array];
    for (NSString *value in self.inputs) {
        if (value.length) {
            double valueDouble = [ProgramBrain maybeAnalyzeInput:value delegate:self.delegate].value;
            if (valueDouble==NIL_VALUE) {
                [self setOutputsToNil];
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
    
    
    [self.outputs replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%g", mean]];
    [self.outputs replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%g", range]];
    [self.outputs replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%g", mode]];
    [self.outputs replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"%g", median]];
    [self.outputs replaceObjectAtIndex:4 withObject:[NSString stringWithFormat:@"%g", geometricmean]];
    [self.outputs replaceObjectAtIndex:5 withObject:[NSString stringWithFormat:@"%g", standardDeviation]];
    [self.outputs replaceObjectAtIndex:6 withObject:[NSString stringWithFormat:@"%g", sample]];
}

@synthesize inputs, outputs;

- (NSArray *)inputs
{
    if (!inputs){
        inputs = [[NSMutableArray alloc] initWithObjects:@"n", @"n", @"n", @"n", @"n", @"n", @"n", @"n", @"n", @"n", @"n", @"n", @"n", @"n", @"n", @"n", @"n", @"n", @"n", @"n", nil];
    }
    return inputs;
}

- (NSArray *)outputs
{
    if (!outputs){
        outputs = [[NSMutableArray alloc] initWithObjects:@"Mean", @"Range", @"Mode", @"Med", @"GeoMean", @"PSD", @"SSD", nil];
    }
    return outputs;
}

@synthesize onlyOneInput;

- (BOOL)onlyOneInput {
    return NO;
}

@synthesize formula, name;

- (void)setOutputsToNil
{
    for (int n=0; n<self.outputs.count; n++) {
        [self.outputs replaceObjectAtIndex:n withObject:[NSNumber numberWithDouble:NIL_VALUE]];
    }
}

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
        formula = @"Input values in set, output set statistics: mean, range, mode, median, geometric mean, population standard of deviation, and sample standard of deviation. Mode calculates to be the lowest value of the highest frequency.\nCalculations:\nMean = sum/amount\nRange = Highest-Lowest\nMode is most common\nMedian is the middle or average of middles\nGeometric Mean is multiplied and taken the (amount) root\nPop standard of deviation is range of normalcy in entire population\nSample sandard of deviation is range of normalcy in sample of a population.";
    }
    return formula;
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
