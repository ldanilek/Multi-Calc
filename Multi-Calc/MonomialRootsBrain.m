//
//  MonomialRootsBrain.m
//  Multi-Calc
//
//  Created by Lee Danilek on 3/8/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "MonomialRootsBrain.h"
#import "NSDecimalNumber+AdvancedMath.h"
#import "NSArray+Convenience.h"

@implementation MonomialRootsBrain

@synthesize roots=_roots;

@synthesize constant=_constant;
@synthesize exponent=_exponent;

@synthesize inputTitles=_inputTitles;
@synthesize outputTitles=_outputTitles;

- (void)loadInputs {
    self.constant = [[self.inputs objectAtIndex:0] analyzeExpression];
    self.exponent = [[[self.inputs objectAtIndex:1] analyzeExpression].real intValue];
}

+ (NumberValue *)r:(double)r cis:(double)theta {
    double a=r*cos(theta);
    double b=r*sin(theta);
    NumberValue *number=[NumberValue value:0];
    number.value=a;
    number.imaginaryPart=b;
    return number;
}

- (void)compute
{
	[self loadInputs];
    self.roots=nil;
	if ((!self.exponent)||![self.constant goodNumber]) {
        self.outputs=[NSArray arrayWithObjects:@"Bad Input", nil];
        return;
    }
    //add programming stuff
    NSMutableArray *roots = [NSMutableArray array];
    NSDecimalNumber *myExponent = [NSDecimalNumber decimalNumberWithMantissa:self.exponent exponent:0 isNegative:NO];
    NumberValue *firstRoot = [self.constant principalRoot:myExponent];
    NSLog(@"First root:%@", firstRoot);
    [roots addObject:firstRoot];
    NSDecimalNumber *angleChange = [[NSDecimalNumber twoPi] decimalNumberByDividingBy:myExponent];
    //NSDecimalNumber *angle = [firstRoot theta];
    NSLog(@"Rotate angle:%@", angleChange);
    for (int n=1; n<self.exponent; n++) {
        NumberValue *nextRoot = [firstRoot numberByRotatingAngle:angleChange];
        NSLog(@"Next root:%@", nextRoot);
        [roots addObject:nextRoot];
    }
    self.roots = [roots replaceObjectsWith:^(NumberValue *root) {
        return [root display];
    }];
    
    self.outputs=[self.roots copy];
}


- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [NSArray arrayWithObjects:@"C", @"n", nil];
    }
    return _inputTitles;
}

@synthesize outputs=_outputs;

- (NSArray *)outputs {
    if (!_outputs) {
        _outputs = [NSArray arrayWithObject:@""];
    }
    return _outputs;
}

- (NSArray *)outputTitles
{
    NSMutableArray *arrayOfRoot=[NSMutableArray arrayWithCapacity:self.outputs.count];
    for (int n=0; n<self.outputs.count; n++) {
        [arrayOfRoot addObject:@"x"];
    }
    _outputTitles=[arrayOfRoot copy];
    return _outputTitles;
}

- (BOOL)onlyOneInput {
    return NO;
}

@synthesize formula=_formula;
@synthesize name=_name;

- (NSString *)name
{
    if (!_name){
        _name = @"Roots";
    }
    return _name;
}

- (NSString *)formula
{
    if (!_formula){
        _formula = @"x^n=C, solves for x. Constant can be any real, imaginary, or complex number.";
    }
    return _formula;
}

@end
