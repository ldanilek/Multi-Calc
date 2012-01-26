//
//  LengthConvert.h
//  Calculator
//
//  Created by Lee Danilek on 8/27/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ProgramBrain.h"

@interface LengthConvert : ProgramBrain 

@property (retain, nonatomic) NSMutableArray *inputs;
@property (retain, nonatomic) NSMutableArray *outputs;
@property (retain, nonatomic, readonly) NSString *formula;
@property (retain, nonatomic, readonly) NSString *name;
- (void)compute;
@property double inch;
@property double foot;
@property double mile;
@property double nauticalMile;
@property double yard;
@property double meter;
@property double kilometer;
@property double centimeter;
@property (readonly, nonatomic) BOOL onlyOneInput;


@end
