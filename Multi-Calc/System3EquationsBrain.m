//
//  System3EquationsBrain.m
//  Calculator
//
//  Created by Lee Danilek on 8/25/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//


#import "System3EquationsBrain.h"

@implementation System3EquationsBrain

@synthesize formula, name;

- (NSString *)name
{
    if (!name){
        name = @"3 Equations";
    }
    return name;
}

- (NSString *)formula
{
    if (!formula){
        formula = @"<p>ax+by+cz=d, ex+fy+gz=h, ix+jy+kz=l.</p><p>A NaN, -inf, or inf means all or no solutions.</p>";
    }
    return formula;
}

@synthesize a, b, c, d, e, f, g, h, i, j, k, l;
@synthesize x, y, z;

- (void)compute
{
    self.a = [[self.inputs objectAtIndex:0] analyzeExpressionDelegate:self.delegate].value;
    self.b = [[self.inputs objectAtIndex:1] analyzeExpressionDelegate:self.delegate].value;
    self.c = [[self.inputs objectAtIndex:2] analyzeExpressionDelegate:self.delegate].value;
    self.d = [[self.inputs objectAtIndex:3] analyzeExpressionDelegate:self.delegate].value;
    self.e = [[self.inputs objectAtIndex:4] analyzeExpressionDelegate:self.delegate].value;
    self.f = [[self.inputs objectAtIndex:5] analyzeExpressionDelegate:self.delegate].value;
    self.g = [[self.inputs objectAtIndex:6] analyzeExpressionDelegate:self.delegate].value;
    self.h = [[self.inputs objectAtIndex:7] analyzeExpressionDelegate:self.delegate].value;
    self.i = [[self.inputs objectAtIndex:8] analyzeExpressionDelegate:self.delegate].value;
    self.j = [[self.inputs objectAtIndex:9] analyzeExpressionDelegate:self.delegate].value;
    self.k = [[self.inputs objectAtIndex:10] analyzeExpressionDelegate:self.delegate].value;
    self.l = [[self.inputs objectAtIndex:11] analyzeExpressionDelegate:self.delegate].value;
    if ((a==NIL_VALUE)||(b==NIL_VALUE)||(c==NIL_VALUE)||(d==NIL_VALUE)||(e==NIL_VALUE)||(f==NIL_VALUE)||(g==NIL_VALUE)||(h==NIL_VALUE)||(i==NIL_VALUE)||(j==NIL_VALUE)||(k==NIL_VALUE)||(l==NIL_VALUE)) {
        self.outputs=[NSArray arrayWithObjects:@"(?)", @"(?)", @"(?)", nil];
        return;
    }
    
    //taken from calculator (uses augmented matrix)
    b=b/a;
    c=c/a;
    d=d/a;
    f=f-e*b;
    g=g-e*c;
    h=h-e*d;
    j=j-i*b;
    k=k-i*c;
    l=l-i*d;
    if (j) {
        double m=f/j;
        k=m*k-g;
        l=m*l-h;
    }
    l=l/k;
    h=h-g*l;
    h=h/f;
    d=d-b*h;
    d=d-c*l;
    
    x=d;
    y=h;
    z=l;
    
    self.outputs=[NSArray arrayWithObjects:[NSString stringWithFormat:@"(%g)", self.x], [NSString stringWithFormat:@"(%g)", self.y], [NSString stringWithFormat:@"(%g)", self.z], [NSString stringWithFormat:@"(%g, %g, %g)", x, y, z], nil];
}

- (CGRect)frameForType:(ProgramViewType)type index:(unsigned int)index iPad:(BOOL)iPad orientationPortrait:(BOOL)portrait convert:(BOOL)convert {//ignore convert
    
    if (index==9&&type==output) {
        if (iPad) {
            return CGRectMake(0, 400, 400, 50);
        } else {
            return CGRectMake(0, 120, 800, 40);
        }
    }
    
    CGRect frame = CGRectZero;
    unsigned int equation = floor(index/4);//equation (row)
    unsigned int column = index%4;
    unsigned int outputEquation = floor(index/3);
    unsigned int outputColumn = index%3;
    switch (type) {
        case input:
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
            
        case output:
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
            
        case outputTitle:
            
            frame=[self frameForType:output index:index iPad:iPad orientationPortrait:portrait convert:convert];
            //frame.origin.x+=frame.size.width;
            return frame;
            break;
        
        default:
            return [super frameForType:type index:index iPad:iPad orientationPortrait:portrait convert:convert];
            break;
    }
}

- (NSArray *)quikComputingValues {
    NSMutableArray *mutableComputingValues = [[NSMutableArray alloc] initWithCapacity:self.inputs.count+self.outputs.count/3];
    [mutableComputingValues addObject:[NSString stringWithFormat:@"x: %@", [[[self.outputs objectAtIndex:0] deleteFirst:@"("] deleteFirst:@")"]]];
    [mutableComputingValues addObject:[NSString stringWithFormat:@"y: %@", [[[self.outputs objectAtIndex:1] deleteFirst:@"("] deleteFirst:@")"]]];
    [mutableComputingValues addObject:[NSString stringWithFormat:@"z: %@", [[[self.outputs objectAtIndex:2] deleteFirst:@"("] deleteFirst:@")"]]];
    for (int inputIndex=0; inputIndex<self.inputs.count; inputIndex++) {
        [mutableComputingValues addObject:[NSString stringWithFormat:@"%@: %@", [self.inputTitles objectAtIndex:inputIndex], [self.inputs objectAtIndex:inputIndex]]];
    }
    return [mutableComputingValues copy];
}

@synthesize outputs;
@synthesize inputTitles;
@synthesize outputTitles=_outputTitles;

- (NSArray *)outputTitles {
    if (!_outputTitles) {
        _outputTitles=[NSArray arrayWithObjects:@"+", @"+", @"=", @"+", @"+", @"=", @"+", @"+", @"=", nil];
    }
    return _outputTitles;
}

- (NSArray *)inputTitles
{
    if (!inputTitles){
        inputTitles= [NSArray arrayWithObjects:@"a", @"b", @"c", @"d", @"e", @"f", @"g", @"h", @"i", @"j", @"k", @"l", nil];
    }
    return inputTitles;
}

- (void)setOutputs:(NSArray *)newoutputs {
    outputs=[NSArray arrayWithObjects:[newoutputs objectAtIndex:0], [newoutputs objectAtIndex:1], [newoutputs objectAtIndex:2], [newoutputs objectAtIndex:0], [newoutputs objectAtIndex:1], [newoutputs objectAtIndex:2], [newoutputs objectAtIndex:0], [newoutputs objectAtIndex:1], [newoutputs objectAtIndex:2], [newoutputs objectAtIndex:3], nil];
}

- (NSArray *)outputs
{
    if (!outputs){
        outputs = [NSArray arrayWithObjects:@"(x)", @"(y)", @"(z)", @"(x)", @"(y)", @"(z)", @"(x)", @"(y)", @"(z)", @"(x, y, z)", nil];
    }
    return outputs;
}

@end

