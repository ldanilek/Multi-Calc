//
//  CodeBrain.h
//  Calculator
//
//  Created by Lee Danilek on 12/10/11.
//  Copyright (c) 2011 Hanover High School. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ProgramBrain.h"

@interface CodeBrain : ProgramBrain {
	int variance;
	int type;
	NSString *clearText;
	NSString *hazyText;
}

@property (retain, nonatomic) NSMutableArray *inputs;
@property (retain, nonatomic) NSMutableArray *outputs;
@property (retain, nonatomic) NSString *formula;
@property (retain, nonatomic, readonly) NSString *name;
- (void)compute;
@property (readonly, nonatomic) BOOL onlyOneInput;
- (void)setOutputsToNil;

@end