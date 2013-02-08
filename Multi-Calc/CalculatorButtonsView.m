//
//  CalculatorButtonsView.m
//  Calculator
//
//  Created by Lee Danilek on 10/13/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "CalculatorButtonsView.h"

@interface CalculatorButtonsView ()<UIActionSheetDelegate, UIAlertViewDelegate>



@end

#import "VariablePickerTableViewController.h"

@implementation CalculatorButtonsView

- (BOOL)alertViewShouldEnableFirstOtherButton:(UIAlertView *)alertView {
    NSString *input = [alertView textFieldAtIndex:0].text;
    return input.length;
}

- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex  {
    if (buttonIndex!=alertView.cancelButtonIndex) {
        NSString *inputText = [alertView textFieldAtIndex:0].text;
        UIButton *button = [[UIButton alloc] init];
        [button setTitle:inputText forState:UIControlStateNormal];
        [self.calculatorViewController performSelector:@selector(digitPressed:) withObject:button];
    }
}

- (void)actionSheet:(UIActionSheet *)actionSheet clickedButtonAtIndex:(NSInteger)buttonIndex {//trig
    if (buttonIndex!=[actionSheet cancelButtonIndex]) {
        NSString *title = [actionSheet buttonTitleAtIndex:buttonIndex];
        NSString *input = [self inputForTrigButtonTitle:title];
        UIButton *button = [[UIButton alloc] init];
        [button setTitle:input forState:UIControlStateNormal];
        [self.calculatorViewController performSelector:@selector(operationPressed:) withObject:button];
    }
}

@synthesize calculatorViewController=_calculatorViewController;

+ (NSArray *)operationsWithParenthesisValue {
    return [NSArray arrayWithObjects:@"sqrt", @"log", @"ln", @"cos", @"acos", @"tan", @"atan", @"sin", @"asin", @"abs", @"int", @"√", @"csc", @"acsc", @"cot", @"acot", @"sec", @"asec", @"cis", @"cosh", @"acosh", @"sech", @"asech", @"tanh", @"atanh", @"coth", @"acoth", @"sinh", @"asinh", @"csch", @"acsch", nil];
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
#define LANDSCAPE_PLACE 44

- (NSArray *)firstButtonPage {
    if (self.landscape) {
        return [NSArray arrayWithObjects:@"1", @"2", @"3", @"4", @"5", @"*", @"/", @"^", @"6", @"7", @"8", @"9", @"0", @".", @"-", @"+", nil];
    }
    return [NSArray arrayWithObjects:@"7", @"8", @"9", @"*", @"4", @"5", @"6", @"/", @"1", @"2", @"3", @"-", @".", @"0", @"^", @"+", nil];
}

- (NSArray *)secondButtonPage {
    if (self.landscape) {
        return [NSArray arrayWithObjects:@"sqrt", @"sin", @"cos", @"tan", @"π", @"10^", @"e^", @"cis", @"²", @"log", @"ln", @"abs", @"Φ", @"!", @"%", @"°", nil];
    }
    return [NSArray arrayWithObjects:@"sqrt", @"sin", @"cos", @"tan", @"²", @"log", @"ln", @"abs", @"π", @"10^", @"e^", @"cis", @"Φ", @"!", @"%", @"°", nil];
}

- (NSArray *)thirdButtonPage {
    return [NSArray arrayWithObjects:@"ABC", @"X", @"Y", @"Z", @"Vars", @"Ans", @"P", @"C", @"a", @"b", @"c", @"d", @"e", @"x", @"y", @"z", nil];
}

- (NSDictionary *)inputsForTrigButtons {
    return @{@"tangent" : @"tan", @"inverse tangent" : @"atan", @"cotangent" : @"cot", @"inverse cotangent" : @"acot", @"cosine" : @"cos", @"inverse cosine" : @"acos", @"secant" : @"sec", @"inverse secant" : @"asec", @"sine" : @"sin", @"inverse sine" : @"asin", @"cosecant" : @"csc", @"inverse cosecant" : @"acsc", @"hyperbolic sine" : @"sinh", @"hyperbolic cosecant":@"csch", @"inverse hyperbolic sine":@"asinh", @"inverse hyperbolic cosecant":@"acsch", @"hyperbolic cosine":@"cosh", @"inverse hyperbolic cosine":@"acosh", @"hyperbolic secant":@"sech", @"inverse hyperbolic secant":@"asech", @"hyperbolic tangent":@"tanh", @"inverse hyperbolic tangent":@"atanh", @"hyperbolic cotangent":@"coth", @"inverse hyperbolic cotangent":@"acoth"};
}

- (NSString *)inputForTrigButtonTitle:(NSString *)buttonTitle {
    return [self inputsForTrigButtons][buttonTitle];//dict[key]=value
}

- (NSString *)trigButtonForFunction:(NSString *)function {
    return [[[self inputsForTrigButtons] allKeysForObject:function] lastObject];
}

- (void)trigPressed:(UIButton *)sender {
    NSString *function = sender.currentTitle;
    if (!function) {
        function = sender.currentAttributedTitle.string;
    }
    NSString *inverseFunction = [@"a" stringByAppendingString:function];
    NSString *recipocal = @"csc";
    if ([function isEqualToString:@"cos"]) {
        recipocal=@"sec";
    } else if ([function isEqualToString:@"tan"]) {
        recipocal=@"cot";
    }
    NSString *(^button)(NSString *) = ^(NSString *function) {
        return [self trigButtonForFunction:function];
    };
    NSString *hyperbolicFunction = [function stringByAppendingString:@"h"];
    NSString *inverseHyperbolicFunction = [@"a" stringByAppendingString:hyperbolicFunction];
    NSString *hyperbolicReciprocal = [recipocal stringByAppendingString:@"h"];
    NSString *inverseHyperbolicReciprocal = [@"a" stringByAppendingString:hyperbolicReciprocal];
    NSString *reciprocalInverse = [@"a" stringByAppendingString:recipocal];
    UIActionSheet *choices = [[UIActionSheet alloc] initWithTitle:nil delegate:self cancelButtonTitle:@"Cancel" destructiveButtonTitle:button(function) otherButtonTitles:button(inverseFunction), button(recipocal), button(reciprocalInverse), button(hyperbolicFunction), button(inverseHyperbolicFunction), button(hyperbolicReciprocal), button(inverseHyperbolicReciprocal), nil];
    if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM()) {
        [choices showFromRect:sender.frame inView:self animated:YES];
    } else {
        [choices showInView:self];
    }
}

- (NSDictionary *)trigAttributes {
    
    UIColor *color = [UIColor colorWithRed:.8 green:.4 blue:0 alpha:1];
    
    NSShadow *shadow = [[NSShadow alloc] init];
    shadow.shadowBlurRadius=3;
    shadow.shadowColor=color;
    shadow.shadowOffset=CGSizeZero;
    
    
    double fontSize = 30;
    if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM())fontSize*=2;
    UIFont *font = [UIFont fontWithName:@"Marker Felt" size:fontSize];
    NSDictionary *attributes;
    @try {
        attributes = [NSDictionary dictionaryWithObjectsAndKeys:font, NSFontAttributeName, shadow, NSShadowAttributeName, color, NSForegroundColorAttributeName, nil];
    }
    @catch (NSException *exception) {
        
    }
    return attributes;
}

- (UIFont *)defaultFont {
    double fontSize = 36;
    if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM()) {
        fontSize=36*2.5;
    }
    UIFont *buttonFont = [UIFont fontWithName:@"Marker Felt" size:fontSize];
    return buttonFont;
}

- (UIFont *)operationFont {
    double fontSize = 36;
    if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM()) {
        fontSize=36*2.5;
    }
    //NSArray *fontFamilies = [UIFont familyNames];
    //NSLog(@"Fonts %@", fontFamilies);
    UIFont *font = [UIFont fontWithName:@"Helvetica" size:fontSize];
    return font;
}

- (UIFont *)greekFont {
    double fontSize = 36;
    if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM()) {
        fontSize=36*2.5;
    }
    //NSArray *fontFamilies = [UIFont familyNames];
    //NSLog(@"Fonts %@", fontFamilies);
    UIFont *font = [UIFont fontWithName:@"Times New Roman" size:fontSize];
    return font;
}

- (void)textInputButtonPressed {
    UIAlertView *input = [[UIAlertView alloc] initWithTitle:@"Enter custom text:" message:nil delegate:self cancelButtonTitle:@"Cancel" otherButtonTitles:@"Done", nil];
    input.alertViewStyle=UIAlertViewStylePlainTextInput;
    [input show];
}

- (NSDictionary *)digitAttributes {
    UIColor *color = [self randomColor];
    NSShadow *shadow = [[NSShadow alloc] init];
    shadow.shadowBlurRadius=.5;
    shadow.shadowColor=color;
    shadow.shadowOffset=CGSizeZero;
    //UIFont *font = [self defaultFont];
    NSDictionary *attributes;
    @try {
        attributes = @{NSForegroundColorAttributeName : color, NSShadowAttributeName : shadow};
    }
    @catch (NSException *exception) {
        
    }
    return attributes;
}

- (NSDictionary *)operationAttributes {
    UIColor *color = [self randomColor];
    NSShadow *shadow = [[NSShadow alloc] init];
    shadow.shadowBlurRadius=.5;
    shadow.shadowColor=color;
    shadow.shadowOffset=CGSizeZero;
    UIFont *font = [self operationFont];
    NSDictionary *attributes;
    @try {
        attributes = @{ NSForegroundColorAttributeName : color, NSShadowAttributeName : shadow, NSFontAttributeName : font};
    }
    @catch (NSException *exception) {
        
    }
    return attributes;
}

- (NSDictionary *)greekAttributes {
    UIColor *color = [self randomColor];
    NSShadow *shadow = [[NSShadow alloc] init];
    shadow.shadowBlurRadius=.5;
    shadow.shadowColor=color;
    shadow.shadowOffset=CGSizeZero;
    UIFont *font = [self greekFont];
    
    NSDictionary *attributes;
    @try {
        attributes =  @{ NSForegroundColorAttributeName : color, NSShadowAttributeName : shadow, NSFontAttributeName : font};
    }
    @catch (NSException *exception) {
        
    }
    return attributes;
}

- (NSDictionary *)defaultAttributes {
    UIColor *color = [self randomColor];
    NSShadow *shadow = [[NSShadow alloc] init];
    shadow.shadowBlurRadius=.5;
    shadow.shadowColor=color;
    shadow.shadowOffset=CGSizeZero;
    NSDictionary *attributes;
    @try {
        attributes = [NSDictionary dictionaryWithObjectsAndKeys:color, NSForegroundColorAttributeName, shadow, NSShadowAttributeName, nil];
    }
    @catch (NSException *exception) {
        
    }
    return attributes;
}

- (NSDictionary *)customInputAttributes {
    UIColor *color = [UIColor colorWithRed:.9 green:0 blue:0 alpha:1];
    
    NSShadow *shadow = [[NSShadow alloc] init];
    shadow.shadowBlurRadius=2;
    shadow.shadowColor=color;
    shadow.shadowOffset=CGSizeZero;
    
    
    double fontSize = 24;
    if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM())fontSize*=2;
    UIFont *font = [UIFont fontWithName:@"Marker Felt" size:fontSize];
    
    NSDictionary *attributes;
    @try {
        attributes = [NSDictionary dictionaryWithObjectsAndKeys:font, NSFontAttributeName, shadow, NSShadowAttributeName, color, NSForegroundColorAttributeName, nil];
    }
    @catch (NSException *exception) {
        
    }
    return attributes;
}

- (void)pickVariable {
    [self.calculatorViewController performSegueWithIdentifier:@"Pick Variable" sender:self];
}

- (BOOL)iOS6:(UIButton *)button {
    return [button respondsToSelector:@selector(setAttributedTitle:forState:)];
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
    
    UIFont *buttonFont = [self defaultFont];
    UIColor *buttonColor = [self randomColor];
    
    int row = index/4;
    int column = index%4;
    if (self.landscape) {
        row = index/8;
        column = index%8;
    }
    CGPoint buttonPlace=CGPointMake(column*PLACE, row*PLACE);
    if (self.landscape) {
        buttonPlace=CGPointMake(column*LANDSCAPE_PLACE, row*LANDSCAPE_PLACE);
    }
    NSArray *titles=nil;
    switch (buttonPage) {
        case 0:
            titles = [self firstButtonPage];//digits and common operations
            break;
            
        case 1:
            titles = [self secondButtonPage];//operations and functions
            break;
            
        case 2:
            titles = [self thirdButtonPage];//letters
            break;
    }
    NSString *title = [titles objectAtIndex:index];
    
    if (buttonPage==1) toSend=@selector(operationPressed:);//operations on function page
    if (title.length==1&&![title isEqualToString:@"%"]&&![title isEqualToString:@"!"]&&![title isEqualToString:@"²"]) {//digits
        toSend=@selector(digitPressed:);
    }
    if (!buttonPage&&![title doubleValue]&&![title isEqualToString:@"."]&&![title isEqualToString:@"0"]) {//operations on first page
        toSend=@selector(operationPressed:);
    }
    double biggerFontMultiplier = 1;
    if (iPad) {
        biggerFontMultiplier=2;
    }
    CGRect buttonRect = CGRectMake(buttonPlace.x*xMultiplier, buttonPlace.y*yMultiplier, 40*xMultiplier, 40*yMultiplier);
    CalculatorButton *button = [[CalculatorButton alloc] initWithFrame:buttonRect];
    double bigSize = 44;
    if (iPad) {
        bigSize = 41*xMultiplier;
    }
    switch ([title length]) {
        case 2:
            buttonRect.size.width=bigSize;
            break;
            
        case 3:
            buttonRect.size.width=bigSize;
            buttonFont = [UIFont fontWithName:@"Marker Felt" size:28*biggerFontMultiplier];
            break;
            
        case 4:
            buttonRect.size.width=bigSize;
            buttonFont = [UIFont fontWithName:@"Marker Felt" size:23*biggerFontMultiplier];
            break;
    }
    button.frame = buttonRect;
    
    NSDictionary *attributes;
    if ([self iOS6:button]) {
        attributes = [self digitAttributes];
    }
    id target = self.calculatorViewController;
    
    if ([title isEqualToString:@"sin"]||[title isEqualToString:@"cos"]||[title isEqualToString:@"tan"]) {
        target=self;
        if ([self iOS6:button]) {
            
            attributes=[self trigAttributes];
        }
        toSend=@selector(trigPressed:);
    } else if ([title isEqualToString:@"ABC"]) {
        target=self;
        if ([self iOS6:button]) {
            attributes=[self customInputAttributes];
        }
        toSend=@selector(textInputButtonPressed);
    } else if ([title isEqualToString:@"Vars"]) {
        target=self;
        if ([self iOS6:button]) {
            attributes=[self customInputAttributes];
        }
        toSend=@selector(pickVariable);
    } else if ([title isEqualToString:@"P"]||[title isEqualToString:@"C"]) {
        toSend=@selector(operationPressed:);
    } else if ([title isEqualToString:@"+"]||[title isEqualToString:@"-"]||[title isEqualToString:@"/"]||[title isEqualToString:@"*"]||[title isEqualToString:@"^"]||[title isEqualToString:@"°"]) {
        if ([self iOS6:button]) {
            attributes=[self operationAttributes];
        }
    } else if ([title isEqualToString:@"π"]||[title isEqualToString:@"Φ"]||[title isEqualToString:@"!"]||[title isEqualToString:@"%"]||[title isEqualToString:@"²"]) {
        if ([self iOS6:button]) {
            attributes = [self greekAttributes];
        }
    }
    if ([button respondsToSelector:@selector(setAttributedTitle:forState:)]) {

        NSAttributedString *attributedTitle = [[NSAttributedString alloc] initWithString:title attributes:attributes];
        [button setAttributedTitle:attributedTitle forState:UIControlStateNormal];

    } else
    {
        [button setTitle:title forState:UIControlStateNormal];
        
        [button setTitleColor:buttonColor forState:UIControlStateNormal];
    }
    [button.titleLabel setFont:buttonFont];
    
    [button addTarget:target action:toSend forControlEvents:UIControlEventTouchUpInside];
    return button;
}

- (void)setLandscape:(BOOL)landscape {
    _landscape=landscape;
    [self setUpButtonPage:self.page];
}

- (void)setUpButtonPage:(unsigned int)buttonPage
{
    int buttonPageIndex;
    switch (buttonPage) {
        case 0://one on left is extras
            buttonPageIndex=2;
            break;
            
        case 1://one in middle is digits
            buttonPageIndex=0;
            break;
            
        default:
            buttonPageIndex=1;
            break;
    }
    self.page=buttonPage;
    [self.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    for (int n=0; n<16; n++) {
        [self addSubview:[self buttonForPage:buttonPageIndex index:n]];
    }
}

@end
