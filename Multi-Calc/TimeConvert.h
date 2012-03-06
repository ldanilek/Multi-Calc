//
//  TimeConvert.h
//  Calculator
//
//  Created by Lee Danilek on 8/27/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ProgramBrain.h"

@interface TimeConvert : ProgramBrain

@property double second;
@property double minute;
@property double hour;
@property double day;
@property double week;
@property double month;
@property double year;
@property (readonly, nonatomic) BOOL onlyOneInput;
//@property (weak) id <ProgramBrainDelegateProtocol, DurationConvertDelegateProtocol> delegate;

@end