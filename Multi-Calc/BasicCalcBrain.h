//
//  BasicCalcBrain.h
//  Calculator
//
//  Created by Lee Danilek on 8/12/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface BasicCalcBrain : NSObject



@property double operand;
- (void)performOperation:(NSString *)operation;
@property (retain) NSString *waitingOperation;
@property double waitingOperand;
- (void)performWaitingOperation;


@end
