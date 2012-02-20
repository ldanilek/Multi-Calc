//
//  PressureConvert.h
//  Calculator
//
//  Created by Lee Danilek on 8/29/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ProgramBrain.h"

@interface PressureConvert : ProgramBrain {
	NumberValue poundpersquareinch;
	NumberValue poundpersquarefoot;
	NumberValue atmosphere;
	NumberValue bars;
    NumberValue inchesOfMercury;
    NumberValue centimetersOfMercury;
    NumberValue kilogramspersquaremeter;
    NumberValue pascals;
}

@property (retain, nonatomic) NSMutableArray *inputs;
@property (retain, nonatomic) NSMutableArray *outputs;
@property (retain, nonatomic, readonly) NSString *formula;
@property (retain, nonatomic, readonly) NSString *name;
- (void)compute;
@property (readonly, nonatomic) BOOL onlyOneInput;
- (void)setOutputsToNil;

@end