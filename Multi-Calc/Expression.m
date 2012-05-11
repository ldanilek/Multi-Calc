//
//  Expression.m
//  Multi-Calc
//
//  Created by Lee Danilek on 5/10/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "Expression.h"

@implementation Expression

@synthesize operands=_operands;
@synthesize operation=_operation;
@synthesize variable=_variable;

- (BOOL)isConstant {
    
}

- (NSString *)display {
    
}

- (NSSet *)factors {
    
}

- (id)factorOut:(id)factor {
    
}

+ (Expression *)expressionForString:(NSString *)expressionString {
    
}

@end
