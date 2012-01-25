//
//  CalculatorButtonsView.h
//  Calculator
//
//  Created by Lee Danilek on 10/13/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface CalculatorButtonsView : UIView

+ (NSArray *)operationsWithParenthesisValue;
- (void)setUpButtonPage:(unsigned int)buttonPage;
@property BOOL second;
@property (assign) id calculatorViewController;

@end
