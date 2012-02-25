//
//  CalculatorButtonsView.m
//  Calculator
//
//  Created by Lee Danilek on 10/13/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "CalculatorButtonsView.h"

@implementation CalculatorButtonsView

@synthesize calculatorViewController;

- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        
        // Initialization code
    }
    return self;
}

+ (NSArray *)operationsWithParenthesisValue {
    return [NSArray arrayWithObjects:@"sqrt", @"log", @"ln", @"cos", @"acos", @"tan", @"atan", @"sin", @"asin", @"abs", @"int", @"√", @"csc", @"acsc", @"cot", @"acot", @"sec", @"asec", nil];
}

- (CGFloat)randFraction {
    CGFloat random = (rand()%11);
    return (random/20)+0.5;
}

- (UIColor *)randomColor {
    CGFloat red = [self randFraction];
    CGFloat green = [self randFraction];
    CGFloat blue = [self randFraction];
    return [UIColor colorWithRed:red green:green blue:blue alpha:1];
}

@synthesize second;

#define FIRST_COLUMN 0
#define SECOND_COLUMN 48
#define THIRD_COLUMN 96
#define FOURTH_COLUMN 144

#define FIRST_ROW 0
#define SECOND_ROW 48
#define THIRD_ROW 96
#define FOURTH_ROW 144

- (UIButton *)buttonForPage:(unsigned int)buttonPage index:(unsigned int)index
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
    int fontMultiplier = 1;
    if (iPad) {
        fontMultiplier=3;
    }
    UIFont *buttonFont = [UIFont fontWithName:@"Marker Felt" size:36*fontMultiplier];
    UIColor *buttonColor = [self randomColor];
    UIButton *button = [UIButton buttonWithType:UIButtonTypeRoundedRect];
    CGPoint buttonPlace;
    NSArray *titles=nil;
    switch (index) {
        case 0:
            buttonPlace = CGPointMake(FIRST_COLUMN, FIRST_ROW);
            if (self.second) {
                titles = [NSArray arrayWithObjects:@"7", @"²", @"A", @"Q", nil];
            } else {
                titles = [NSArray arrayWithObjects:@"7", @"sqrt", @"a", @"q", nil];
            }
            break;
            
        case 1:
            buttonPlace = CGPointMake(SECOND_COLUMN, FIRST_ROW);
            if (self.second) {
                titles = [NSArray arrayWithObjects:@"8", @"asin", @"B", @"R", nil];
            } else {
                titles = [NSArray arrayWithObjects:@"8", @"sin", @"b", @"r", nil];
            }
            break;
            
        case 2:
            buttonPlace = CGPointMake(THIRD_COLUMN, FIRST_ROW);
            if (self.second) {
                titles = [NSArray arrayWithObjects:@"9", @"acos", @"C", @"S", nil];
            } else {
                titles = [NSArray arrayWithObjects:@"9", @"cos", @"c", @"s", nil];
            }
            break;
            
        case 3:
            buttonPlace = CGPointMake(FOURTH_COLUMN, FIRST_ROW);
            if (self.second) {
                titles = [NSArray arrayWithObjects:@"*", @"atan", @"D", @"T", nil];
            } else {
                titles = [NSArray arrayWithObjects:@"*", @"tan", @"d", @"t", nil];
            }
            break;
            
        case 4:
            buttonPlace = CGPointMake(FIRST_COLUMN, SECOND_ROW);
            if (self.second) {
                titles = [NSArray arrayWithObjects:@"4", @"sqrt", @"E", @"U", nil];
            } else {
                titles = [NSArray arrayWithObjects:@"4", @"²", @"e", @"u", nil];
            }
            break;
            
        case 5:
            buttonPlace = CGPointMake(SECOND_COLUMN, SECOND_ROW);
            if (self.second) {
                titles = [NSArray arrayWithObjects:@"5", @"acsc", @"F", @"V", nil];
            } else {
                titles = [NSArray arrayWithObjects:@"5", @"csc", @"f", @"v", nil];
            }
            break;
            
        case 6:
            buttonPlace = CGPointMake(THIRD_COLUMN, SECOND_ROW);
            if (self.second) {
                titles = [NSArray arrayWithObjects:@"6", @"asec", @"G", @"W", nil];
            } else {
                titles = [NSArray arrayWithObjects:@"6", @"sec", @"g", @"w", nil];
            }
            break;
            
        case 7:
            buttonPlace = CGPointMake(FOURTH_COLUMN, SECOND_ROW);
            if (self.second) {
                titles = [NSArray arrayWithObjects:@"/", @"acot", @"H", @"X", nil];
            } else {
                titles = [NSArray arrayWithObjects:@"/", @"cot", @"h", @"x", nil];
            }
            break;
            
        case 8:
            buttonPlace = CGPointMake(FIRST_COLUMN, THIRD_ROW);
            if (self.second) {
                titles = [NSArray arrayWithObjects:@"1", @"int", @"I", @"Y", nil];
            } else {
                titles = [NSArray arrayWithObjects:@"1", @"abs", @"i", @"y", nil];
            }
            break;
            
        case 9:
            buttonPlace = CGPointMake(SECOND_COLUMN, THIRD_ROW);
            if (self.second) {
                titles = [NSArray arrayWithObjects:@"2", @"%", @"J", @"Z", nil];
            } else {
                titles = [NSArray arrayWithObjects:@"2", @"!", @"j", @"z", nil];
            }
            break;
            
        case 10:
            buttonPlace = CGPointMake(THIRD_COLUMN, THIRD_ROW);
            if (self.second) {
                titles = [NSArray arrayWithObjects:@"3", @"10^", @"K", @"Φ", nil];
            } else {
                titles = [NSArray arrayWithObjects:@"3", @"log", @"k", @"π", nil];
            }
            break;
            
        case 11:
            buttonPlace = CGPointMake(FOURTH_COLUMN, THIRD_ROW);
            if (self.second) {
                titles = [NSArray arrayWithObjects:@"-", @"e^", @"L", @"μ", nil];
            } else {
                titles = [NSArray arrayWithObjects:@"-", @"ln", @"l", @"θ", nil];
            }
            break;
            
        case 12:
            buttonPlace = CGPointMake(FIRST_COLUMN, FOURTH_ROW);
            if (self.second) {
                titles = [NSArray arrayWithObjects:@".", @" ", @"M", @"a", nil];
            } else {
                titles = [NSArray arrayWithObjects:@".", @"X", @"m", @"A", nil];
            }
            break;
            
        case 13:
            buttonPlace = CGPointMake(SECOND_COLUMN, FOURTH_ROW);
            if (self.second) {
                titles = [NSArray arrayWithObjects:@"0", @"!", @"N", @"b", nil];
            } else {
                titles = [NSArray arrayWithObjects:@"0", @"%", @"n", @"B", nil];
            }
            break;
            
        case 14:
            buttonPlace = CGPointMake(THIRD_COLUMN, FOURTH_ROW);
            if (self.second) {
                titles = [NSArray arrayWithObjects:@"^", @"log", @"O", @"x", nil];
            } else {
                titles = [NSArray arrayWithObjects:@"^", @"10^", @"o", @"X", nil];
            }
            break;
            
        case 15:
            buttonPlace = CGPointMake(FOURTH_COLUMN, FOURTH_ROW);
            if (self.second) {
                titles = [NSArray arrayWithObjects:@"+", @"ln", @"P", @"y", nil];
            } else {
                titles = [NSArray arrayWithObjects:@"+", @"e^", @"p", @"Y", nil];
            }
            break;
            
        default:
            buttonPlace = CGPointMake(FIRST_COLUMN, FIRST_ROW);
            if (self.second) {
                titles = [NSArray arrayWithObjects:@"7", @"^", @"A", @"Q", nil];
            } else {
                titles = [NSArray arrayWithObjects:@"7", @"^", @"a", @"q", nil];
            }
            break;
    }
    NSString *title = [titles objectAtIndex:buttonPage];
    
    if (buttonPage==1) toSend=@selector(operationPressed:);
    if (!buttonPage&&![title doubleValue]) toSend=@selector(operationPressed:);
    double biggerFontMultiplier = 1;
    if (iPad) {
        biggerFontMultiplier=2;
    }
    CGRect buttonRect = CGRectMake(buttonPlace.x*xMultiplier, buttonPlace.y*yMultiplier, 40*xMultiplier, 40*yMultiplier);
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
            
        default:
            break;
    }
    if ([title isEqualToString:@"²"]) {
        buttonRect.size.width=45;
        if (iPad) {
            buttonRect.size.width=45*xMultiplier;
        }
    }
    
    button.frame = buttonRect;
    if (iPad) {
        [button setTitleColor:buttonColor forState:UIControlStateNormal];
    }
    [button setTitle:title forState:UIControlStateNormal];
    button.titleLabel.font=buttonFont;
    [button addTarget:self.calculatorViewController action:toSend forControlEvents:UIControlEventTouchUpInside];
    //[buttonFont release];
    return button;
}

- (void)setUpButtonPage:(unsigned int)buttonPage 
{
    for (int n=0; n<16; n++) {
        [self addSubview:[self buttonForPage:buttonPage index:n]];
    }
}

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect
{
    // Drawing code
}
*/

@end
