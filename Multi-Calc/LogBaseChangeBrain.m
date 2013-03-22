//
//  LogBaseChangeBrain.m
//  Programs
//
//  Created by Lee Danilek on 8/5/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "LogBaseChangeBrain.h"

@implementation LogBaseChangeBrain

@synthesize formula, name;

- (NSString *)name
{
    if (!name){
        name = @"Change Base";
    }
    return name;
}

- (NSString *)formula
{
    if (!formula){
        formula = @"logb Y= X. b^X=Y.";
    }
    return formula;
}

- (BOOL)autoCalculate {
    return YES;
}

- (void)compute
{
    self.b = [[self.inputs objectAtIndex:0] analyzeExpression];
    self.y = [[self.inputs objectAtIndex:1] analyzeExpression];
    if ((![self.b goodNumber])||(![self.y goodNumber])) {
        self.outputs=[NSArray arrayWithObjects:@"Bad Input", nil];
        return;
    }
    
    self.x = [[self.y logNatural] divideBy:[self.b logNatural]];
    
    self.outputs=@[[self.x display]];
}
@synthesize inputTitles=_inputTitles;
@synthesize outputTitles=_outputTitles;

- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [NSArray arrayWithObjects:@"b", @"y", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = [[NSMutableArray alloc] initWithObjects:@"x", nil];
    }
    return _outputTitles;
}

@end

@implementation DecimalNumber (LogBaseChange)

- (DecimalNumber *)logBase:(DecimalNumber *)base {
    return [[self naturalLog] decimalNumberByDividingBy:[base naturalLog]];
}

@end

@implementation NumberValue (LogBaseChange)

- (NumberValue *)logBase:(NumberValue *)base {
    return [[self logNatural] divideBy:[base logNatural]];
}

@end
