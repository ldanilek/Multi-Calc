//
//  WeightConvert.h
//  Calculator
//
//  Created by Lee Danilek on 12/16/11.
//  Copyright (c) 2011 Hanover High School. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ProgramBrain.h"

@interface WeightConvert : ProgramBrain {
	double pound;
	double kilogram;
	double gram;
	double ton;
    double metricTon;
    double ounce;
}

@property (retain, nonatomic) NSMutableArray *inputs;
@property (retain, nonatomic) NSMutableArray *outputs;
@property (retain, nonatomic, readonly) NSString *formula;
@property (retain, nonatomic, readonly) NSString *name;
- (void)compute;
@property (readonly, nonatomic) BOOL onlyOneInput;
- (void)setOutputsToNil;

@end
