//
//  PermutComboBrain.m
//  Calculator
//
//  Created by Lee Danilek on 11/10/11.
//  Copyright (c) 2011 Hanover High School. All rights reserved.
//



#import "PermutComboBrain.h"

@implementation PermutComboBrain


- (void)compute
{
    combo = [[self.inputs objectAtIndex:2] hasPrefix:@"c"];
    n = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:0] delegate:self.delegate];
    r = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:1] delegate:self.delegate];
    int k = n-r;
	if ((n==NIL_VALUE)||(r==NIL_VALUE)) {
        [self setOutputsToNil];
        return;
    }
    //add programming stuff
    if (combo) {
        if (k>r) {
            int number=1;
            for (int num=k+1; num<=n; num++) {
                number*=num;
            }
            int rFactorial = [ProgramBrain factorial:r];
            answer=number/rFactorial;
        } else {
            if (n==r) {
                answer=1;
            } else {
                int number=1;
                for (int num=r+1; num<=n; num++) {
                    number*=num;
                }
                int kFactorial = [ProgramBrain factorial:k];
                answer=number/kFactorial;
            }
        }
    } else {
        answer=1;
        for (int num=k+1; num<=n; num++) {
            answer*=num;
        }
    }
    
    [self.outputs replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%g", answer]];
}

@synthesize inputs, outputs;

- (NSArray *)inputs
{
    if (!inputs){
        inputs = [[NSMutableArray alloc] initWithObjects:@"n", @"r", @"p/c", nil];
    }
    return inputs;
}

- (NSArray *)outputs
{
    if (!outputs){
        outputs = [[NSMutableArray alloc] initWithObjects:@"total", nil];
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
    for (int s=0; n<self.outputs.count; n++) {
        [self.outputs replaceObjectAtIndex:s withObject:[NSNumber numberWithDouble:NIL_VALUE]];
    }
}

- (NSString *)name
{
    if (!name){
        name = @"Permut/Combo";
    }
    return name;
}

- (NSString *)formula
{
    if (!formula){
        formula = @"n is total objects that can be in permutation or combination. r is slots that you care about. In p/c, type in combo or c for combination, or type p or nothing at all for permutation. The output is the total permutations or combinations. Example: There are 10 people in your office, and elections for high positions are coming up. You want to know what is the probability you become president and your friend is vice president. That is a permutation with n=10 and r=2. The chance is 1/90. If you want to know the probability that you and your friend get the top two positions but you don't care who gets what, it's a combination. The probability is 1/45. I apologize for the lack of answers when factorials get too high, because iOS devices have trouble working with numbers in that range.";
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
