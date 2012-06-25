//
//  CalculatorButtonsView.m
//  Calculator
//
//  Created by Lee Danilek on 10/13/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "CalculatorButtonsView.h"

@interface CalculatorButtonsView ()<UIActionSheetDelegate>



@end

@implementation CalculatorButtonsView

- (void)actionSheet:(UIActionSheet *)actionSheet clickedButtonAtIndex:(NSInteger)buttonIndex {
    if (buttonIndex!=[actionSheet cancelButtonIndex]) {
        NSString *title = [actionSheet buttonTitleAtIndex:buttonIndex];
        UIButton *button = [[UIButton alloc] init];
        [button setTitle:title forState:UIControlStateNormal];
        [self.calculatorViewController performSelector:@selector(operationPressed:) withObject:button];
    }
}

@synthesize calculatorViewController;

+ (NSArray *)operationsWithParenthesisValue {
    return [NSArray arrayWithObjects:@"sqrt", @"log", @"ln", @"cos", @"acos", @"tan", @"atan", @"sin", @"asin", @"abs", @"int", @"√", @"csc", @"acsc", @"cot", @"acot", @"sec", @"asec", nil];
}

- (CGFloat)randFraction {
    CGFloat random = (rand()%11);
    return (random/20);
}

- (UIColor *)randomColor {
    CGFloat red = [self randFraction];
    CGFloat green = [self randFraction];
    CGFloat blue = [self randFraction];
    return [UIColor colorWithRed:red green:green blue:blue alpha:1];
}

#define PLACE 48

+ (NSArray *)firstButtonPage {
    return [NSArray arrayWithObjects:@"7", @"8", @"9", @"*", @"4", @"5", @"6", @"/", @"1", @"2", @"3", @"-", @".", @"0", @"^", @"+", nil];
}

+ (NSArray *)secondButtonPage {
    return [NSArray arrayWithObjects:@"sqrt", @"sin", @"cos", @"tan", @"²", @"log", @"ln", @"abs", @"π", @"10^", @"e^", @"int", @"Φ", @"!", @"%", @"°", nil];
}

+ (NSArray *)thirdButtonPage {
    return [NSArray arrayWithObjects:@"a", @"b", @"c", @"d", @"e", @"f", @"g", @"h", @"i", @"j", @"k", @"l", @"m", @"n", @"o", @"p", nil];
}

+ (NSArray *)fourthButtonPage {
    return [NSArray arrayWithObjects:@"q", @"r", @"s", @"t", @"u", @"v", @"w", @"x", @"y", @"z", @"A", @"B", @"C", @"D", @"E", @"F", nil];
}

+ (NSArray *)fifthButtonPage {
    return [NSArray arrayWithObjects:@"G", @"H", @"I", @"J", @"K", @"L", @"M", @"N", @"O", @"P", @"Q", @"R", @"S", @"T", @"U", @"V", nil];
}

+ (NSArray *)sixthButtonPage {
    return [NSArray arrayWithObjects: @"W", @"X", @"Y", @"Z", @"", @"", @"", @"", @"", @"", @"", @"", @"", @"", @"", @"", @"", @"", @"", @"", nil];
}

- (void)trigPressed:(UIButton *)sender {
    NSString *function = sender.currentTitle;
    NSString *inverseFunction = [@"a" stringByAppendingString:function];
    NSString *recipocal = @"csc";
    if ([function isEqualToString:@"cos"]) {
        recipocal=@"sec";
    } else if ([function isEqualToString:@"tan"]) {
        recipocal=@"cot";
    }
    //add tanh when I figure out what it means
    NSString *reciprocalInverse = [@"a" stringByAppendingString:recipocal];
    UIActionSheet *choices = [[UIActionSheet alloc] initWithTitle:nil delegate:self cancelButtonTitle:@"Cancel" destructiveButtonTitle:function otherButtonTitles:inverseFunction, recipocal, reciprocalInverse, nil];
    [choices showInView:self];
}

- (CalculatorButton *)buttonForPage:(unsigned int)buttonPage index:(unsigned int)index
{
    SEL toSend = @selector(digitPressed:);
    double xMultiplier = 1;
    BOOL iPad = UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad;
    if (iPad) {
        xMultiplier=2.3;
    }
    double yMultiplier = 1;
    if (iPad) {
        yMultiplier=xMultiplier+.1;
    }
    double fontMultiplier = 1;
    if (iPad) {
        fontMultiplier=2.5;
    }
    UIFont *buttonFont = [UIFont fontWithName:@"Marker Felt" size:36*fontMultiplier];
    UIColor *buttonColor = [self randomColor];
    
    int row = index/4;
    int column = index%4;
    CGPoint buttonPlace=CGPointMake(column*PLACE, row*PLACE);
    NSArray *titles=nil;
    switch (buttonPage) {
        case 0:
            titles = [self.class firstButtonPage];
            break;
            
        case 1:
            titles = [self.class secondButtonPage];
            break;
            
        case 2:
            titles = [self.class thirdButtonPage];
            break;
            
        case 3:
            titles = [self.class fourthButtonPage];
            break;
            
        case 4:
            titles = [self.class fifthButtonPage];
            break;
            
        case 5:
            titles = [self.class sixthButtonPage];
            break;
    }
    NSString *title = [titles objectAtIndex:index];
    
    if (buttonPage==1||buttonPage==2||buttonPage==3||buttonPage==5) toSend=@selector(operationPressed:);
    if (title.length==1&&![title isEqualToString:@"%"]&&![title isEqualToString:@"!"]) {
        toSend=@selector(digitPressed:);
    }
    if (!buttonPage&&![title doubleValue]&&![title isEqualToString:@"."]&&![title isEqualToString:@"0"]) {
        toSend=@selector(operationPressed:);
    }
    double biggerFontMultiplier = 1;
    if (iPad) {
        biggerFontMultiplier=2;
    }
    CGRect buttonRect = CGRectMake(buttonPlace.x*xMultiplier, buttonPlace.y*yMultiplier, 40*xMultiplier, 40*yMultiplier);
    CalculatorButton *button = [[CalculatorButton alloc] initWithFrame:buttonRect];
    double bigSize = 45;
    if (iPad) {
        bigSize = 41*xMultiplier;
    }
    switch ([title length]) {
        case 2:
            buttonRect.size.width=bigSize;
            break;
            
        case 3:
            buttonRect.size.width=bigSize;
            buttonFont = [UIFont fontWithName:@"Marker Felt" size:30*biggerFontMultiplier];
            break;
            
        case 4:
            buttonRect.size.width=bigSize;
            buttonFont = [UIFont fontWithName:@"Marker Felt" size:23*biggerFontMultiplier];
            break;
    }
    
    button.frame = buttonRect;[button setTitleColor:buttonColor forState:UIControlStateNormal];
    [button setTitle:title forState:UIControlStateNormal];
    button.titleLabel.font=buttonFont;
    id target = self.calculatorViewController;
    if ([title isEqualToString:@"sin"]||[title isEqualToString:@"cos"]||[title isEqualToString:@"tan"]) {
        target=self;
        toSend=@selector(trigPressed:);
    }
    [button addTarget:target action:toSend forControlEvents:UIControlEventTouchUpInside];
    return button;
}

- (void)setUpButtonPage:(unsigned int)buttonPage 
{
    [self.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    for (int n=0; n<16; n++) {
        [self addSubview:[self buttonForPage:buttonPage index:n]];
    }
}

@end
