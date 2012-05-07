//
//  System2EquationsBrain.m
//  Calculator
//
//  Created by Lee Danilek on 8/25/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "System2EquationsBrain.h"
#import "Equation.h"

@implementation System2EquationsBrain

@synthesize formula, name;

- (NSArray *)equationsForGraphing {
    [self loadInputs];
    //ax+by=c
    //dx+ey=f
    //y=(c-ax)/b
    //y=(f-dx)/e
    NSString *format = @"(%g-%gx)/%g";
    NSString *firstEquation = [NSString stringWithFormat:format, self.c, self.a, self.b];
    NSString *secondEquation = [NSString stringWithFormat:format, self.f, self.d, self.e];
    Equation *first = [[Equation alloc] initWithFunction:firstEquation variable:@"x"];
    Equation *second = [[Equation alloc] initWithFunction:secondEquation variable:@"x"];
    return [NSArray arrayWithObjects:first, second, nil];
}

- (NSArray *)quikComputingValues {
    return [NSArray arrayWithObjects:[NSString stringWithFormat:@"x: %g", self.x], [NSString stringWithFormat:@"y: %g", self.y],/* [NSString stringWithFormat:@"a: %g", self.a], [NSString stringWithFormat:@"b: %g", self.b], [NSString stringWithFormat:@"c: %g", self.c], [NSString stringWithFormat:@"d: %g", self.d], [NSString stringWithFormat:@"e: %g", self.e], [NSString stringWithFormat:@"f: %g", self.f],*/ nil];
}

- (NSString *)name
{
    if (!name){
        name = @"2 Equations";
    }
    return name;
}

- (NSString *)formula
{
    if (!formula){
        formula = @"ax+by=c, dx+ey=f";
    }
    return formula;
}

@synthesize a, b, c, d, e, f, x, y;

- (void)loadInputs {
    self.a = [[self.inputs objectAtIndex:0] analyzeExpression].value;
    self.b = [[self.inputs objectAtIndex:1] analyzeExpression].value;
    self.c = [[self.inputs objectAtIndex:2] analyzeExpression].value;
    self.d = [[self.inputs objectAtIndex:3] analyzeExpression].value;
    self.e = [[self.inputs objectAtIndex:4] analyzeExpression].value;
    self.f = [[self.inputs objectAtIndex:5] analyzeExpression].value;
}

- (void)compute
{
    [self loadInputs];
    if ((a==NIL_VALUE)||(b==NIL_VALUE)||(c==NIL_VALUE)||(d==NIL_VALUE)||(e==NIL_VALUE)||(f==NIL_VALUE)) {
        self.outputs=[NSArray arrayWithObjects:@"(?)", @"(?)", nil];
        return;
    }
    //uses augmented matrix method
    b=b/a;
    c=c/a;
    e=e-d*b;
    f=f-d*c;
    f=f/e;
    c=c-b*f;
    
    x=c;
    y=f;
    
    self.outputs=[NSArray arrayWithObjects:[NSString stringWithFormat:@"(%g)", self.x], [NSString stringWithFormat:@"(%g)", self.y], [NSString stringWithFormat:@"(%g, %g)", self.x, self.y], nil];
}

@synthesize outputs;
@synthesize inputTitles=_inputTitles;
@synthesize outputTitles=_outputTitles;

- (void)setOutputs:(NSArray *)newoutputs {
    outputs=[NSArray arrayWithObjects:[newoutputs objectAtIndex:0], [newoutputs objectAtIndex:1], [newoutputs objectAtIndex:0], [newoutputs objectAtIndex:1], [newoutputs objectAtIndex:2], nil];
}

- (NSArray *)inputTitles {
    if (!_inputTitles) {
        _inputTitles=[NSArray arrayWithObjects:@"a", @"b", @"c", @"d", @"e", @"f", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles {
    if (!_outputTitles) {
        _outputTitles=[NSArray arrayWithObjects:@"+", @"=", @"+", @"=", nil];
    }
    return _outputTitles;
}

- (NSArray *)outputs
{
    if (!outputs){
        outputs = [NSArray arrayWithObjects:@"(x)", @"(y)", @"(x)", @"(y)", @"(x, y)", nil];
    }
    return outputs;
}

-  (CGRect)frameForType:(ProgramViewType)type index:(unsigned int)index iPad:(BOOL)iPad orientationPortrait:(BOOL)portrait convert:(BOOL)convert {
    if (index==4&&type==ProgramViewTypeOutput) {
        if (iPad) {
            return CGRectMake(0, 200, 400, 50);
        } else {
            return CGRectMake(0, 100, 200, 40);
        }
    }
    
    CGRect frame = CGRectZero;
    unsigned int equation = floor(index/3);//equation (row)
    unsigned int column = index%3;
    unsigned int outputEquation = floor(index/2);
    unsigned int outputColumn = index%2;
    switch (type) {
        case ProgramViewTypeInput:
            if (iPad) {
                frame.origin.y=5+equation*90;
                frame.size.height=50;
                frame.size.width=100;
                frame.origin.x=5+column*210;
            } else {
                frame.origin.y=5+equation*40;
                frame.origin.x=5+column*150;
                frame.size.height=30;
                frame.size.width=80;
            }
            return frame;
            
        case ProgramViewTypeOutput:
            if (iPad) {
                frame.size.height=50;
                frame.size.width=70;
                frame.origin.y=5+outputEquation*90;
                frame.origin.x=105+outputColumn*210;
            } else {
                frame.size.height=30;
                frame.size.width=60;
                frame.origin.y=5+outputEquation*40;
                frame.origin.x=85+outputColumn*150;
            }
            return frame;
            
        case ProgramViewTypeOutputTitle:
            
            frame=[self frameForType:ProgramViewTypeOutput index:index iPad:iPad orientationPortrait:portrait convert:convert];
            //frame.origin.x+=frame.size.width;
            return frame;
            break;
            
        default:
            return [super frameForType:type index:index iPad:iPad orientationPortrait:portrait];
            break;
    }
}

@end

