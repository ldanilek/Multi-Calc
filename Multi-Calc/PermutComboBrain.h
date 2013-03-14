//
//  PermutComboBrain.h
//  Calculator
//
//  Created by Lee Danilek on 11/10/11.
//  Copyright (c) 2011 Hanover High School. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ProgramBrain.h"

static double factorial(double n) {
    if (isnan(n)) {
        return n;
    }
    if (n<=1) {
        return 1;
    } else {
        return factorial(n-1)*n;
    }
}

static double permutation(double n, double r) {
    double permutAnswer=1;
    //k=n-r
    //P = n!/(n-r)!
    double nMinusR = n-r;
    for (int num=nMinusR+1; num<=n; num++) {
        permutAnswer*=num;
    }
    return permutAnswer;
}

static double combination(double n, double r) {
    int nMinusR = n-r;
	double comboAnswer;
    if (nMinusR>r) {
        int number=1;
        for (int num=nMinusR+1; num<=n; num++) {
            number*=num;
        }
        long long rFactorial = factorial(r);
        comboAnswer=number/rFactorial;
    } else if (n==r) {
        comboAnswer=1;
    } else {
        long long number=1;
        for (long long num=r+1; num<=n; num++) {
            number*=num;
        }
        long long kFactorial = factorial(nMinusR);
        comboAnswer=number/kFactorial;
    }
    return comboAnswer;
}

@interface PermutComboBrain : ProgramBrain

@property (nonatomic) NumberValue *n;
@property (nonatomic) NumberValue *r;
@property (nonatomic) NumberValue *permutN;
@property (nonatomic) NumberValue *permutR;
@property (nonatomic) int toFactorial;
@property (nonatomic) unsigned long long factorialed;
@property (nonatomic) unsigned long long comboAnswer;
@property (nonatomic) unsigned long long permutAnswer;

@property (readonly, nonatomic) BOOL onlyOneInput;

@end

@interface NumberValue (PermutationCombination)

- (NumberValue *)permutation:(NumberValue *)second;
- (NumberValue *)combination:(NumberValue *)second;
- (NumberValue *)factorial;

@end