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
	NumberValue *poundpersquareinch;
	NumberValue *poundpersquarefoot;
	NumberValue *atmosphere;
	NumberValue *bars;
    NumberValue *inchesOfMercury;
    NumberValue *centimetersOfMercury;
    NumberValue *kilogramspersquaremeter;
    NumberValue *pascals;
    NumberValue *milimetersOfMercury;
    NumberValue *kiloPascals;
}
@property (readonly, nonatomic) BOOL onlyOneInput;

@end