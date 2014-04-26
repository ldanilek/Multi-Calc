//
//  HypothesisTestBrain.h
//  Multi-Calc
//
//  Created by Lee Danilek on 3/1/14.
//  Copyright (c) 2014 Ship Shape. All rights reserved.
//

#import "ProgramBrain.h"

//finds area under the normal curve
//if not from right, area is from -inf up to zScore
//if from right, area is from zScore to inf
static double normalcdf(double zScore, BOOL fromRight) {
    double left = (erf(zScore/sqrt(2))+1)/2.;
    if (fromRight) {
        left = 1-left;
    }
    return left;
}

@interface HypothesisTestBrain : ProgramBrain
    
    @property int n1;
    @property int x1;
    @property int n2;
    @property int x2;
    @property BOOL oneVar;
    @property BOOL pGreaterThanp0;
    @property double p0;
    @property double p1;
    @property double p2;
    @property double variance;
    @property double sd;
    @property double alpha;
    @property double zScore;
    @property double pPooled;//only when two var. assume p1=p2=Ppool
    @property double P;//probability of alternative hypothesis (not null hypothesis)
    @property double testSucceed;

@end
