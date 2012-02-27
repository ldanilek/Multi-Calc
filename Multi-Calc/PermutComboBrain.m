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
    long long(^factorial)(int) = ^(int tofactorial) {
        if (tofactorial<=1) return (long long)1;
        return tofactorial*factorial(tofactorial-1);
    };
    combo = [[self.inputs objectAtIndex:2] hasPrefix:@"c"];
    n = [[self.inputs objectAtIndex:0] analyzeExpressionDelegate:self.delegate];
    r = [[self.inputs objectAtIndex:1] analyzeExpressionDelegate:self.delegate];
    NumberValue k = Subtract(n,r);
	if ((!GoodValue(n))||(!GoodValue(r))) {
        [self setOutputsToNil];
        return;
    }
    //add programming stuff
    if (combo) {
        if (k.value>r.value) {
            int number=1;
            for (int num=k.value+1; num<=n.value; num++) {
                number*=num;
            }
            long long rFactorial = factorial(r.value);
            answer.value=number/rFactorial;
        } else {
            if (n.value==r.value) {
                answer=value(1);
            } else {
                long long number=1;
                for (long long num=r.value+1; num<=n.value; num++) {
                    number*=num;
                }
                long long kFactorial = factorial(k.value);
                answer.value=number/kFactorial;
            }
        }
    } else {
        answer=value(1);
        for (int num=k.value+1; num<=n.value; num++) {
            answer.value*=num;
        }
    }
    
    [self.outputs replaceObjectAtIndex:0 withObject:[NSString displayOfValue:answer delegate:self.delegate]];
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
    for (int s=0; s<self.outputs.count; s++) {
        [self.outputs replaceObjectAtIndex:s withObject:[NSNumber numberWithDouble:NIL_VALUE]];
    }
}

- (NSString *)name
{
    if (!name){
        if (UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad) {
            name=@"Permutations and Combinations";
        } else {
            name = @"Permut/Combo";
        }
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

@end
