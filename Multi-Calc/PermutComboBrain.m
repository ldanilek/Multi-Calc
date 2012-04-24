//
//  PermutComboBrain.m
//  Calculator
//
//  Created by Lee Danilek on 11/10/11.
//  Copyright (c) 2011 Hanover High School. All rights reserved.
//

#import "PermutComboBrain.h"

@implementation PermutComboBrain

static long long factorialFunction(int tofactorial) {
    if (tofactorial<=1) return (long long)1;
    return tofactorial*factorialFunction(tofactorial-1);
};

- (void)compute
{
    combo = [[[self.inputs objectAtIndex:2] lowercaseString] hasPrefix:@"c"];
    n = [[self.inputs objectAtIndex:0] analyzeExpression];
    r = [[self.inputs objectAtIndex:1] analyzeExpression];
    NumberValue k = Subtract(n,r);
	if ((!GoodValue(n))||(!GoodValue(r))) {
        self.outputs=[NSArray arrayWithObject:@"0"];
        return;
    }
    //add programming stuff
    if (combo) {
        if (k.value>r.value) {
            int number=1;
            for (int num=k.value+1; num<=n.value; num++) {
                number*=num;
            }
            long long rFactorial = factorialFunction(r.value);
            answer=value(number/rFactorial);
        } else {
            if (n.value==r.value) {
                answer=value(1);
            } else {
                long long number=1;
                for (long long num=r.value+1; num<=n.value; num++) {
                    number*=num;
                }
                long long kFactorial = factorialFunction(k.value);
                answer=value(number/kFactorial);
            }
        }
    } else {
        answer=value(1);
        for (int num=k.value+1; num<=n.value; num++) {
            answer.value*=num;
        }
    }
    
    self.outputs=[NSArray arrayWithObject:[NSString displayOfValue:answer]];
}

@synthesize inputTitles=_inputTitles;
@synthesize outputTitles=_outputTitles;

- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [[NSMutableArray alloc] initWithObjects:@"n", @"r", @"P", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = [[NSMutableArray alloc] initWithObjects:@"=", nil];
    }
    return _outputTitles;
}

- (CGRect)frameForType:(ProgramViewType)type index:(unsigned int)index iPad:(BOOL)iPad orientationPortrait:(BOOL)portrait convert:(BOOL)convert {
    CGRect frame=CGRectZero;
    if (type==ProgramViewTypeInput) {
        //custom
        frame=[super frameForType:ProgramViewTypeInput index:1 iPad:iPad orientationPortrait:portrait convert:convert];
        if (index==1) {
            frame.origin.x+=140;
            frame.size.width/=2;
        } else if (index==2) {
            frame.origin.x+=100;
            frame.origin.y-=10;
            frame.size.width/=2.7;
        } else {
            frame.size.width/=2;
            frame.origin.x+=50;
        }
    } else {
        frame=[super frameForType:type index:index iPad:iPad orientationPortrait:portrait convert:convert];
        frame.origin.y+=30;
    }
    return frame;
}

@synthesize onlyOneInput;

- (BOOL)onlyOneInput {
    return NO;
}

@synthesize formula, name;

- (NSString *)name
{
    if (!name){
        if (UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad) {
            name=@"Permutations and Combinations";
        } else {
            name = @"Combinatoric";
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
