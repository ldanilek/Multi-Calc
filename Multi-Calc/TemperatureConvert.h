//
//  TemperatureConvert.h
//  Calculator
//
//  Created by Lee Danilek on 8/26/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ProgramBrain.h"

@interface TemperatureConvert : ProgramBrain {
    NumberValue rankine;
}

@property (retain, nonatomic) NSMutableArray *inputs;
@property (retain, nonatomic) NSMutableArray *outputs;
@property (retain, nonatomic, readonly) NSString *formula;
@property (retain, nonatomic, readonly) NSString *name;
- (void)compute;
@property NumberValue fahrenheit;
@property NumberValue celsius;
@property NumberValue kelvin;
@property (readonly, nonatomic) BOOL onlyOneInput;

@end