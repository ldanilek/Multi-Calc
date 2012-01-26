//
//  BaseConvert.h
//  Calculator
//
//  Created by Lee Danilek on 9/28/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ProgramBrain.h"

@interface BaseConvert : ProgramBrain

@property (retain, nonatomic) NSMutableArray *inputs;
@property (retain, nonatomic) NSMutableArray *outputs;
@property (retain, nonatomic) NSString *formula;
@property (retain, nonatomic) NSString *name;
- (void)compute;
@property double decimal;
@property (retain) NSString * binary;
@property (retain) NSString * hexadecimal;
@property (retain) NSString * value;
@property int base;
@property int desiredBase;
@property (retain) NSString * finalValue;
@property (readonly, nonatomic) BOOL onlyOneInput;

@end
