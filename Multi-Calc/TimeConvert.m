//
//  TimeConvert.m
//  Calculator
//
//  Created by Lee Danilek on 8/27/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import "TimeConvert.h"

@implementation TimeConvert

@synthesize formula, name;

- (NSString *)name
{
    if (!name){
        name = @"Duration";
    }
    return name;
}

@synthesize delegate;

@synthesize onlyOneInput;

- (BOOL)onlyOneInput {
    return NO;
}

- (NSArray *)passCode
{
    NSArray *full = [self.delegate password];
    NSArray *onePlus = [NSArray array];
    for (int n=0; n<full.count; n++) {
        onePlus = [onePlus arrayByAddingObject:[NSNumber numberWithInt:[[full objectAtIndex:n] intValue]+1]];
    }
    return onePlus;
}

- (NSString *)passcodeString 
{
    return [NSString stringWithFormat:@"\n\n\n\n\n\nYou Passcode is %@.", [[self passCode] componentsJoinedByString:@", "]];
}

- (NSString *)formula
{
    if (!formula){
        formula = [NSString stringWithFormat:@"Enter a single value or multiple values to compile. For example, this program will tell you how many hours are in 2 weeks and 3 days. Years and months are averaged to account for leap years. %@", [self passcodeString]];
    }
    return formula;
}

- (void)setOutputsToNil
{
    for (int n=0; n<self.outputs.count; n++) {
        [self.outputs replaceObjectAtIndex:n withObject:[NSNumber numberWithDouble:NIL_VALUE]];
    }
}

@synthesize second, minute, hour, day, week, month, year;

- (void)compute
{
    self.second = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:0] delegate:self.delegate];
    self.minute = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:1] delegate:self.delegate];
    self.hour = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:2] delegate:self.delegate];
    self.day = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:3] delegate:self.delegate];
    self.week = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:4] delegate:self.delegate];
    self.month = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:5] delegate:self.delegate];
    self.year = [ProgramBrain maybeAnalyzeInput:[self.inputs objectAtIndex:6] delegate:self.delegate];
    
    if ((second==NIL_VALUE)||(minute==NIL_VALUE)||(hour==NIL_VALUE)||(day==NIL_VALUE)||(week==NIL_VALUE)||(month==NIL_VALUE)||(year==NIL_VALUE)) {
        [self setOutputsToNil];
        return;
    }
    month+=year*12;
    day+=month*30.4375;
    day+=week*7;
    hour+=day*24;
    minute+=hour*60;
    second+=minute*60;
    year=0;
    month=0;
    day=0;
    week=0;
    hour=0;
    minute=0;
    //add programming stuff
    for (int n=0; n<=7; n++) {
        if (second) {
            minute=second/60;
        }
        if (minute) {
            second=minute*60;
            hour=minute/60;
        }
        if (hour) {
            minute=hour*60;
            day=hour/24;
        }
        if (day) {
            hour=day*24;
            week=day/7;
            month=day/30.4375;
            year=day/365.25;
        }
        if (week) {
            day=week*7;
        }
        if (month) {
            day=month*30.4375;
        }
        if (year) {
            day=year*365.25;
        }
    }
    
    [self.outputs replaceObjectAtIndex:0 withObject:[NSString stringWithFormat:@"%g", self.second]];
    [self.outputs replaceObjectAtIndex:1 withObject:[NSString stringWithFormat:@"%g", self.minute]];
    [self.outputs replaceObjectAtIndex:2 withObject:[NSString stringWithFormat:@"%g", self.hour]];
    [self.outputs replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"%g", self.day]];
    [self.outputs replaceObjectAtIndex:4 withObject:[NSString stringWithFormat:@"%g", self.week]];
    [self.outputs replaceObjectAtIndex:5 withObject:[NSString stringWithFormat:@"%g", self.month]];
    [self.outputs replaceObjectAtIndex:6 withObject:[NSString stringWithFormat:@"%g", self.year]];
}

@synthesize inputs, outputs;

- (NSArray *)inputs
{
    if (!inputs){
        inputs = [[NSMutableArray alloc] initWithObjects:@"sec", @"min", @"hr", @"day", @"week", @"month", @"year", nil];
    }
    return inputs;
}

- (NSArray *)outputs
{
    if (!outputs){
        outputs = [[NSMutableArray alloc] initWithObjects:@"sec", @"min", @"hr", @"day", @"week", @"month", @"year", nil];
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

