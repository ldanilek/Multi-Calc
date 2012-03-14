//
//  System2EquationsBrain.m
//  Calculator
//
//  Created by Lee Danilek on 8/25/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "System2EquationsBrain.h"

@implementation System2EquationsBrain

@synthesize formula, name;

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

- (void)compute
{
    self.a = [[self.inputs objectAtIndex:0] analyzeExpressionDelegate:self.delegate].value;
    self.b = [[self.inputs objectAtIndex:1] analyzeExpressionDelegate:self.delegate].value;
    self.c = [[self.inputs objectAtIndex:2] analyzeExpressionDelegate:self.delegate].value;
    self.d = [[self.inputs objectAtIndex:3] analyzeExpressionDelegate:self.delegate].value;
    self.e = [[self.inputs objectAtIndex:4] analyzeExpressionDelegate:self.delegate].value;
    self.f = [[self.inputs objectAtIndex:5] analyzeExpressionDelegate:self.delegate].value;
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
    
    self.outputs=[NSArray arrayWithObjects:[NSString stringWithFormat:@"(%g)", self.x], [NSString stringWithFormat:@"(%g)", self.y], nil];
}

@synthesize outputs;
@synthesize inputTitles=_inputTitles;
@synthesize outputTitles=_outputTitles;

- (void)setOutputs:(NSArray *)newoutputs {
    outputs=[newoutputs arrayByAddingObjectsFromArray:newoutputs];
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
        outputs = [NSArray arrayWithObjects:@"(x)", @"(y)", nil];
    }
    return outputs;
}

@end

