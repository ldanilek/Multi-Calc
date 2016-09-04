//
//  CalculatorButton.m
//  Multi-Calc
//
//  Created by Lee Danilek on 6/24/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "CalculatorButton.h"

@interface CalculatorButton ()

@property (strong) NSMutableDictionary *attributes;

@end

@implementation CalculatorButton

- (void)setupTapping {
    [self addTarget:self action:@selector(pressDown) forControlEvents:UIControlEventTouchDown];
    [self addTarget:self action:@selector(touchUp) forControlEvents:UIControlEventTouchCancel];
    [self addTarget:self action:@selector(touchUp) forControlEvents:UIControlEventTouchUpInside];
    [self addTarget:self action:@selector(touchUp) forControlEvents:UIControlEventTouchUpOutside];
    [self addTarget:self action:@selector(touchUp) forControlEvents:UIControlEventTouchDragOutside];
    [self addTarget:self action:@selector(pressDown) forControlEvents:UIControlEventTouchDragInside];
    [self performSelector:@selector(storeColor) withObject:nil afterDelay:1];
}

- (void)touchUpReally {
    self.pressed=NO;
}

- (void)touchUp {
    [self performSelector:@selector(touchUpReally) withObject:nil afterDelay:.08];
}

- (void)pressDown {
    self.pressed=YES;
}

- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self setupTapping];
        // Initialization code
    }
    return self;
}

- (id)initWithCoder:(NSCoder *)aDecoder {
    if (self=[super initWithCoder:aDecoder]) {
        [self setupTapping];
    }
    return self;
}

- (BOOL)iOS6 {
    return [self respondsToSelector:@selector(setAttributedTitle:forState:)];
}

- (void)storeColor {
    self.storedTitleColor=self.titleLabel.textColor;
    if ([self iOS6]) {
        if (self.currentAttributedTitle) {
            self.attributes=[[self.currentAttributedTitle attributesAtIndex:0 effectiveRange:nil] mutableCopy];
            self.storedTitleColor=[self.attributes objectForKey:NSForegroundColorAttributeName];
        }
    }
}

- (void)setPressed:(BOOL)pressed {
    _pressed=pressed;
    if (self.currentTitle) {
        if (pressed) {
            [self setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        } else {
            [self setTitleColor:self.storedTitleColor forState:UIControlStateNormal];
        }
    } else {
        if ([self iOS6]) {
            if (pressed) {
                [self.attributes setObject:[UIColor whiteColor] forKey:NSForegroundColorAttributeName];
            } else {
                [self.attributes setObject:self.storedTitleColor forKey:NSForegroundColorAttributeName];
            }
            NSAttributedString *attributedString = [[NSAttributedString alloc] initWithString:self.currentAttributedTitle.string attributes:self.attributes];
            [self setAttributedTitle:attributedString forState:UIControlStateNormal];
        }
    }
    
    [self setNeedsDisplay];
}

- (void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event {
    self.pressed=YES;
    [super touchesBegan:touches withEvent:event];
}

- (void)touchesCancelled:(NSSet *)touches withEvent:(UIEvent *)event {
    [super touchesCancelled:touches withEvent:event];
    [self touchUp];
}

- (void)touchesEnded:(NSSet *)touches withEvent:(UIEvent *)event {
    [super touchesEnded:touches withEvent:event];
    [self touchUp];
}

- (void)touchesMoved:(NSSet *)touches withEvent:(UIEvent *)event {
    [super touchesMoved:touches withEvent:event];
    //self.pressed=YES;
}

// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect
{
    if (self.pressed) {
        for (UIBezierPath *line in self.pathsPressed) {
            [line stroke];
        }
    } else {
        for (UIBezierPath *line in self.pathsNotPressed) {
            [line stroke];
        }
    }
}

- (void)setBounds:(CGRect)bounds {
    [super setBounds:bounds];
    self.pathsNotPressed=nil;
    self.pathsPressed=nil;
    [self setNeedsDisplay];
}

- (void)setFrame:(CGRect)frame {
    [super setFrame:frame];
    self.pathsNotPressed=nil;
    self.pathsPressed=nil;
    [self setNeedsDisplay];
}

- (NSSet *)pathsNotPressed {
    CGRect rect=self.bounds;
    NSString *rectString = NSStringFromCGRect(rect);
    static NSMutableDictionary *storedPaths;
    if (!storedPaths) {
        storedPaths=[NSMutableDictionary dictionary];
    }
    id paths = [storedPaths objectForKey:rectString];
    if (paths) return paths;
    
    if (!_pathsNotPressed) {
        
        CGRect rect=self.bounds;
        int min = 15;
        if (UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad) {
            min=20;
        }
        BOOL(^large)(double) = ^(double number) {
            int difference = number-0;
            if (difference<0) {
                difference*=-1;
            }
            return (BOOL)(difference>min);
        };
        BOOL(^inRoundedRect)(double,double) = ^(double x, double y) {
            BOOL farFromTopLeft = large(x*y);
            BOOL farFromTopRight = large((rect.size.width-x)*y);
            BOOL farFromBottomLeft = large((rect.size.height-y)*x);
            BOOL farFromBottomRight = large((rect.size.height-y)*(rect.size.width-x));
            return (BOOL)(farFromTopLeft&&farFromBottomLeft&&farFromBottomRight&&farFromTopRight);
        };
        
        _pathsNotPressed=[self rect:rect
                          withColor:^UIColor *(double x, double y) {
            UIColor *color;
            //at top, yellow, at bottom orange
            double red = 0;
            double blue= 5;
            //between .5 and 1 in range 0-rect.size.height
            double green = .5+((.5/rect.size.height)*y);
            color=[UIColor colorWithRed:red green:green blue:blue alpha:1];
            
            return color;}
                                 if:(^BOOL(double x, double y) {
                BOOL draw = inRoundedRect(x,y);
                return draw;
            })];
    }
    [storedPaths setObject:_pathsNotPressed forKey:rectString];
    
    return _pathsNotPressed;
}

- (NSSet *)pathsPressed {
    CGRect rect=self.bounds;
    NSString *rectString = NSStringFromCGRect(rect);
    static NSMutableDictionary *storedPaths;
    if (!storedPaths) {
        storedPaths=[NSMutableDictionary dictionary];
    }
    id paths = [storedPaths objectForKey:rectString];
    if (paths) return paths;
    
    if (!_pathsPressed) {
        
        int min = 10;
        if (UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad) {
            min=20;
        }
        BOOL(^large)(double) = ^(double number) {
            int difference = number-0;
            if (difference<0) {
                difference*=-1;
            }
            return (BOOL)(difference>min);
        };
        BOOL(^inRoundedRect)(double,double) = ^(double x, double y) {
            BOOL farFromTopLeft = large(x*y);
            BOOL farFromTopRight = large((rect.size.width-x)*y);
            BOOL farFromBottomLeft = large((rect.size.height-y)*x);
            BOOL farFromBottomRight = large((rect.size.height-y)*(rect.size.width-x));
            return (BOOL)(farFromTopLeft&&farFromBottomLeft&&farFromBottomRight&&farFromTopRight);
        };
        
        _pathsPressed=[self rect:rect
                       withColor:^UIColor *(double x, double y) {
                           UIColor *color;
                           //at top, yellow, at bottom orange
                           double red = 0;
                           double blue= 5;
                           //between .5 and 1 in range 0-rect.size.height
                           double green = -4/(rect.size.height*rect.size.height)*(y-rect.size.height/2)*(y-rect.size.height/2)+1;
                           color=[UIColor colorWithRed:red green:green blue:blue alpha:1];
                           
                           return color;
                       }
                              if:(^BOOL(double x, double y) {
            BOOL draw = inRoundedRect(x,y);
            return draw;
        })];
    }
    [storedPaths setObject:_pathsPressed forKey:rectString];
    
    return _pathsPressed;
}

@end
