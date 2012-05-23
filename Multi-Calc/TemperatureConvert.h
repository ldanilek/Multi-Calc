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
    NumberValue *rankine;
}

@property NumberValue *fahrenheit;
@property NumberValue *celsius;
@property NumberValue *kelvin;
@property (readonly, nonatomic) BOOL onlyOneInput;

@end