//
//  ConfidenceInterval.m
//  Multi-Calc
//
//  Created by Lee Danilek on 3/1/14.
//  Copyright (c) 2014 Ship Shape. All rights reserved.
//

#import "ConfidenceIntervalBrain.h"

@implementation ConfidenceIntervalBrain
    
@synthesize inputTitles=_inputTitles;
@synthesize outputTitles=_outputTitles;
    
- (void)loadInputs {
    self.x1 = [[self analyzeExpressionInput:0] value];
    self.n1 = [[self analyzeExpressionInput:1] value];
    self.x2 = [[self analyzeExpressionInput:2] value];
    self.n2 = [[self analyzeExpressionInput:3] value];
    self.confidence = [[self analyzeExpressionInput:4] value];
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
        self.zStar = inverseNorm((1-self.confidence)/2);
        //variance = pq/n
        self.variance = self.p1*(1-self.p1)/self.n1;
        if (!self.oneVar) {
            self.p2 = self.x2/(1.*self.n2);
            self.variance += self.p2*(1-self.p2)/self.n2;
        }
        self.sd = sqrt(self.variance);
        self.margin = self.sd*self.zStar;
        double margin0 = self.p1+self.margin;
        double margin1 = self.p1-self.margin;
        if (!self.oneVar) {
            double pDiff = self.p1-self.p2;
            margin0=pDiff+self.margin;
            margin1=pDiff-self.margin;
        }
        self.lowMargin=MIN(margin0,margin1);
        self.highMargin=MAX(margin0,margin1);
        
        [self loadOutputs];
    }
    
- (void)loadOutputs {
    self.outputs=[NSArray arrayWithObjects:[NSString displayOfDouble:self.zStar], [NSString displayOfDouble:self.variance], [NSString displayOfDouble:self.sd], [NSString displayOfDouble:self.margin], [NSString displayOfDouble:self.lowMargin], [NSString displayOfDouble:self.highMargin], nil];
}
    
    
- (NSArray *)inputTitles
    {
        if (!_inputTitles){
            _inputTitles = @[@"x1", @"n1", @"x2", @"n2", @"conf"];
        }
        return _inputTitles;
    }
    
- (NSArray *)outputTitles
    {
        if (!_outputTitles){
            _outputTitles = @[@"z*", @"variance", @"standard deviation", @"margin", @"low margin", @"high margin"];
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
            _name = @"Confidence Interval";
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
