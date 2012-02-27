//
//  ScientificBrain.m
//  Calculator
//
//  Created by Lee Danilek on 9/9/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "ScientificBrain.h"
#import "NSString+MathematicAnalyzation.h"

@implementation ScientificBrain

@synthesize operand;
@synthesize nestedParenthesis;



- (void)deleteCharacter:(NSString *)character
{
    if ([character isEqualToString:@"("]) {
        nestedParenthesis--;
    } else if ([character isEqualToString:@")"]) {
        nestedParenthesis++;
    }
}

@synthesize computeDelegate;

- (NumberValue)computeExpression:(NSString *)expression
{
    while (nestedParenthesis>0) {
        expression = [expression stringByAppendingString:@")"];
        nestedParenthesis--;
    }
    while (nestedParenthesis<0) {
        expression = [@"(" stringByAppendingString:expression];
        nestedParenthesis++;
    }
    self.operand = [expression analyzeExpressionDelegate:self.computeDelegate];
    
    return operand;
}

- (void)dealloc
{
    
    //[super dealloc];
}

- (id)init
{
    if (self=[super init]) {
        self.nestedParenthesis = 0;
        self.operand=value(0);
    }
    return self;
}


@end
