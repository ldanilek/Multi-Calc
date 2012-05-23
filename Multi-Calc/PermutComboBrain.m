//
//  PermutComboBrain.m
//  Calculator
//
//  Created by Lee Danilek on 11/10/11.
//  Copyright (c) 2011 Hanover High School. All rights reserved.
//

#import "PermutComboBrain.h"

@implementation PermutComboBrain

@synthesize comboAnswer=_comboAnswer, r=_r, n=_n, toFactorial=_toFactorial, factorialed=_factorialed, permutAnswer=_permutAnswer, permutN=_permutN, permutR=_permutR;

static unsigned long long factorialFunction(int tofactorial) {
    if (tofactorial<=1) return (unsigned long long)1;
    return tofactorial*factorialFunction(tofactorial-1);
};

- (void)compute
{
    self.n = [[self.inputs objectAtIndex:0] analyzeExpression];
    self.r = [[self.inputs objectAtIndex:1] analyzeExpression];
    self.toFactorial=[[self.inputs objectAtIndex:4] intValue];
    self.permutN=[self analyzeExpressionInput:2];
    self.permutR=[self analyzeExpressionInput:3];
    if ((![self.n goodNumber])||(![self.r goodNumber])||![self.permutN goodNumber]||![self.permutR goodNumber]) {
        self.outputs=[NSArray arrayWithObject:@"0"];
        return;
    }
    int n=self.n.value;
    int r=self.r.value;
    int nMinusR = n-r;
	
    self.factorialed = factorialFunction(self.toFactorial);
    //add programming stuff
    if (nMinusR>r) {
        int number=1;
        for (int num=nMinusR+1; num<=n; num++) {
            number*=num;
        }
        long long rFactorial = factorialFunction(r);
        self.comboAnswer=number/rFactorial;
    } else if (n==r) {
        self.comboAnswer=1;
    } else {
        long long number=1;
        for (long long num=r+1; num<=n; num++) {
            number*=num;
        }
        long long kFactorial = factorialFunction(nMinusR);
        self.comboAnswer=number/kFactorial;
    }
    
    self.permutAnswer=1;
    //k=n-r
    //P = n!/(n-r)!
    n=self.permutN.value;
    r=self.permutR.value;
    nMinusR = n-r;
    for (int num=nMinusR+1; num<=n; num++) {
        self.permutAnswer*=num;
    }
    
    NSString *(^longLongDisplay)(unsigned long long) = ^(unsigned long long longLong) {
        NSString *display = [NSString stringWithFormat:@"%lld", longLong];
        return display;
    };
    NSString *permutString = longLongDisplay(self.permutAnswer);
    NSString *factorialedString = longLongDisplay(self.factorialed);
    NSString *comboString = longLongDisplay(self.comboAnswer);
    
    self.outputs=[NSArray arrayWithObjects:comboString, permutString, factorialedString, nil];
}

@synthesize inputTitles=_inputTitles;
@synthesize outputTitles=_outputTitles;
@synthesize outputs=_outputs;

- (NSArray *)outputs {
    if (!_outputs) {
        _outputs=[NSArray arrayWithObjects:@"0", @"0", @"0", nil];
    }
    return _outputs;
}

- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [[NSMutableArray alloc] initWithObjects:@"n", @"r", @"n", @"r", @"!", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = [[NSMutableArray alloc] initWithObjects:@"=", @"=", @"=", @"C",  @"P", nil];
    }
    return _outputTitles;
}

- (CGRect)frameForType:(ProgramViewType)type index:(unsigned int)index iPad:(BOOL)iPad orientationPortrait:(BOOL)portrait {
    CGRect frame=[super frameForType:type index:index iPad:iPad orientationPortrait:portrait];
    if (type==ProgramViewTypeInput) {
        //custom
        frame=[super frameForType:type index:index/2 iPad:iPad orientationPortrait:portrait];
        if (index%2) {
            frame.origin.x+=frame.size.width+40;
        }
    } else {
        if (type==ProgramViewTypeOutputTitle) {
            if (index>=3) {//P or C
                int indexOfInput = 1;
                if (index==4) {
                    indexOfInput=3;
                }
                frame.origin=[self frameForType:ProgramViewTypeInput index:indexOfInput iPad:iPad orientationPortrait:portrait].origin;
                //frame.origin.y-=5;
                frame.origin.x-=85;
                frame.origin.y-=10;
            } else {
                //CGRect frameOfInput=[self frameForType:ProgramViewTypeInput index:0 iPad:iPad orientationPortrait:portrait];
                //frame.origin.x=frameOfInput.origin.x+frameOfInput.size.width;
                frame.origin.x*=1.5;
            }
        } else {
            frame.origin.x*=1.4;
        }
    }
    return frame;
}

@synthesize onlyOneInput;

- (BOOL)onlyOneInput {
    return NO;
}

@synthesize formula, name=_name;

- (NSString *)name
{
    if (!_name){
        if (UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad) {
            _name=@"Permutations and Combinations";
        } else {
            _name = @"Combinatorics";
        }
    }
    return _name;
}

- (NSString *)formula
{
    if (!formula){
        formula = @"n is total objects that can be in permutation or combination. r is slots that you care about. The output is the total permutations or combinations. The ! takes the factorial of that number. Example: There are 10 people in your office, and elections for high positions are coming up. You want to know what is the probability you become president and your friend is vice president. That is a permutation with n=10 and r=2. The chance is 1/90. If you want to know the probability that you and your friend get the top two positions but you don't care who gets what, it's a combination. The probability is 1/45. I apologize for the lack of answers when factorials get too high, because iOS devices have trouble working with numbers in that range.";
    }
    return formula;
}

- (NSArray *)quikComputingValues {
    NSString *(^longLongDisplay)(unsigned long long) = ^(unsigned long long longLong) {
        NSString *display = [NSString stringWithFormat:@"%lld", longLong];
        return display;
    };
    NSString *(^displayOutput)(NSString *name, unsigned long long) = ^(NSString *name, unsigned long long value) {
        NSString *display = [NSString stringWithFormat:@"%@: %@", name, longLongDisplay(value)];
        return display;
    };
    NSString *(^displayInput)(NSString *, NumberValue *) = ^(NSString *name, NumberValue *value) {
        NSString *display = [NSString stringWithFormat:@"%@: %@", name, [value display]];
        return display;
    };
    return [NSArray arrayWithObjects:displayOutput(@"C", self.comboAnswer), displayOutput(@"P", self.permutAnswer), displayInput(@"Cn", self.n), displayInput(@"Cr", self.r), displayInput(@"Pn", self.permutN), displayInput(@"Pr", self.permutR), displayOutput(@"x!", self.factorialed), displayInput(@"x", [NumberValue value:self.toFactorial]), nil];
}

@end
