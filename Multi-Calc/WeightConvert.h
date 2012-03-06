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

@property (readonly, nonatomic) BOOL onlyOneInput;

@end
