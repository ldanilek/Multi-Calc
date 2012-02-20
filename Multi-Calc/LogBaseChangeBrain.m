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

- (void)setOutputsToNil
{
    for (int n=0; n<self.outputs.count; n++) {
        [self.outputs replaceObjectAtIndex:n withObject:[NSNumber numberWithDouble:NIL_VALUE]];
    }
}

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

@synthesize b, y, x;

- (void)compute
{
    self.b = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:0] delegate:self.delegate];
    self.y = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:1] delegate:self.delegate];
    if ((!GoodValue(b))||(!GoodValue(y))) {
        [self setOutputsToNil];
        return;
    }
    
    self.x = value(log(y.value)/log(b.value));
    
    [self.outputs replaceObjectAtIndex:0 withObject:[self.class displayForValue:self.x delegate:self.delegate]];
}

@synthesize inputs, outputs;

- (NSArray *)inputs
{
    if (!inputs){
        inputs = [[NSMutableArray alloc] initWithObjects:@"b", @"y", nil];
    }
    return inputs;
}

- (NSArray *)outputs
{
    if (!outputs){
        outputs = [[NSMutableArray alloc] initWithObjects:@"x", nil];
    }
    return outputs;
}

- (id)init
{
    self = [super init];
    if (self) {
        // Initialization code here.
    }
    
    return self;
}

- (void)dealloc
{/*
    [name release];
    [formula release];
    [inputs release];
    [outputs release];
    [super dealloc];*/
}

@end
