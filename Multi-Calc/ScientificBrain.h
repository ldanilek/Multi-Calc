//
//  ScientificBrain.h
//  Calculator
//
//  Created by Lee Danilek on 9/9/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "MultiCalcProtocol.h"
#import "ProgramBrain.h"

@interface ScientificBrain : NSObject

@property (weak) id <ProgramBrainDelegateProtocol> computeDelegate;
@property NumberValue operand;
- (NumberValue)computeExpression:(NSString *)expression;
@property int nestedParenthesis;
- (void)deleteCharacter:(NSString *)character;

@end

