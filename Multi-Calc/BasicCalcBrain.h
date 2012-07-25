//
//  BasicCalcBrain.h
//  Calculator
//
//  Created by Lee Danilek on 8/12/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface BasicCalcBrain : NSObject

@property (strong, nonatomic) NSDecimalNumber * operand;
- (void)performOperation:(NSString *)operation;
@property (strong) NSString *waitingOperation;
@property (strong, nonatomic) NSDecimalNumber * waitingOperand;
- (void)performWaitingOperation;

@property (nonatomic, strong) id rpnBrain;

- (BOOL)rpn;

@end
