//
//  HypothesisTestBrain.m
//  Multi-Calc
//
//  Created by Lee Danilek on 3/1/14.
//  Copyright (c) 2014 Ship Shape. All rights reserved.
//

#import "HypothesisTestBrain.h"
#import "ConfidenceIntervalBrain.h" //need invnorm

@implementation HypothesisTestBrain
    
    @synthesize inputTitles=_inputTitles;
    @synthesize outputTitles=_outputTitles;
    
- (void)loadInputs {
    self.x1 = [[self analyzeExpressionInput:0] value];
    self.n1 = [[self analyzeExpressionInput:1] value];
    self.p0 = [[self analyzeExpressionInput:2] value];
    self.x2 = [[self analyzeExpressionInput:3] value];
    self.n2 = [[self analyzeExpressionInput:4] value];
    self.alpha = [[self analyzeExpressionInput:5] value];
    self.pGreaterThanp0 = ![[[self analyzeExpressionInput:6] error] isEqualToString:ERROR_BLANKINPUT];
}
    
- (BOOL)inputsGood {
	/*if (![self.<#input#> good]||![self.<#input#> good]) {
     self.outputs=@[<#ErrorMessage#>];
     return NO;
     }*/
	return YES;
}
    
- (void)compute
    {
        [self loadInputs];
        
        self.oneVar = self.n2==0;
        self.p1 = self.x1/(1.0*self.n1);
        //variance = pq/n
        if (self.oneVar) {
            self.variance = self.p0*(1-self.p0)/self.n1;
        } else {
            self.p2 = self.x2/(1.*self.n2);
            self.pPooled = (self.x1+self.x2)/((double)(self.n1+self.n2));
            self.variance = self.pPooled*(1-self.pPooled)/self.n1 + self.pPooled*(1-self.pPooled)/self.n2;
        }
        self.sd = sqrt(self.variance);
        if (self.oneVar) {
            //mean = p0
            //value = p1
            self.zScore = (self.p1-self.p0)/self.sd;
        } else {
            self.zScore = (self.p1-self.p2)/self.sd;
        }
        self.P = normalcdf(self.zScore, self.pGreaterThanp0);
        self.testSucceed = self.P>self.alpha;//maybe some other operation here
        
        [self loadOutputs];
    }
    
- (void)loadOutputs {
    NSString *success = self.testSucceed?@"Null":@"Alternate";
    if (self.oneVar) {
        self.outputs=[NSArray arrayWithObjects:[NSString displayOfDouble:self.variance], [NSString displayOfDouble:self.sd], [NSString displayOfDouble:self.zScore], [NSString displayOfDouble:self.P], success, nil];
    } else {
        self.outputs=[NSArray arrayWithObjects:[NSString displayOfDouble:self.pPooled],[NSString displayOfDouble:self.variance], [NSString displayOfDouble:self.sd], [NSString displayOfDouble:self.zScore], [NSString displayOfDouble:self.P], success, nil];
    }
}
    
    
- (NSArray *)inputTitles
    {
        if (!_inputTitles){
            _inputTitles = @[@"x1", @"n1", @"p0", @"x2", @"n2", @"alpha", @"p1>p0?"];
        }
        return _inputTitles;
    }
    
- (NSArray *)outputTitles
    {
        if (self.oneVar){
            _outputTitles = @[@"variance", @"standard deviation", @"z-score", @"P", @"Test"];
        } else {
            _outputTitles = @[@"Ppooled", @"variance", @"standard deviation", @"z-score", @"P", @"Test"];
        }
        return _outputTitles;
    }
    /*//uncomment to be like a conversion
     - (BOOL)onlyOneInput {
     return YES;
     }*/
    
    @synthesize formula=_formula;
    @synthesize name=_name;
    
- (NSString *)name
    {
        if (!_name){
            _name = @"Hypothesis Test";
        }
        return _name;
    }
    
- (NSString *)formula
    {
        if (!_formula){
            _formula = @"";
        }
        return _formula;
    }
    
- (BOOL)graph {
    return YES;
}
    
- (BOOL)autoCalculate {
    return YES;
}
    
- (NSArray *)equationsForGraphing {
    return nil;
}

@end
