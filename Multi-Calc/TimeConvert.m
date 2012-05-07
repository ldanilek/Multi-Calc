//
//  TimeConvert.m
//  Calculator
//
//  Created by Lee Danilek on 8/27/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//
#import "Variables.h"
#import "TimeConvert.h"

@implementation TimeConvert

@synthesize formula, name;

- (BOOL)autoCalculate {
    return YES;
}

- (NSString *)name
{
    if (!name){
        name = @"Duration";
    }
    return name;
}

@synthesize onlyOneInput;

- (BOOL)onlyOneInput {
    return NO;
}

- (NSArray *)passCode
{
    NSArray *full = [Variables password];
    NSArray *onePlus = [NSArray array];
    for (int n=0; n<full.count; n++) {
        onePlus = [onePlus arrayByAddingObject:[NSNumber numberWithInt:[[full objectAtIndex:n] intValue]+1]];
    }
    return onePlus;
}

- (NSString *)passcodeString 
{
    return [NSString stringWithFormat:@"<br /><br /><br /><br /><br />You Passcode is %@.", [[self passCode] componentsJoinedByString:@", "]];
}

- (NSString *)formula
{
    if (!formula){
        formula = [NSString stringWithFormat:@"Enter a single value or multiple values to compile. For example, this program will tell you how many hours are in 2 weeks and 3 days. Years and months are averaged to account for leap years. %@", [self passcodeString]];
    }
    return formula;
}

@synthesize second, minute, hour, day, week, month, year;

- (void)compute
{
    self.second = [[self.inputs objectAtIndex:0] analyzeExpression].value;
    self.minute = [[self.inputs objectAtIndex:1] analyzeExpression].value;
    self.hour = [[self.inputs objectAtIndex:2] analyzeExpression].value;
    self.day = [[self.inputs objectAtIndex:3] analyzeExpression].value;
    self.week = [[self.inputs objectAtIndex:4] analyzeExpression].value;
    self.month = [[self.inputs objectAtIndex:5] analyzeExpression].value;
    self.year = [[self.inputs objectAtIndex:6] analyzeExpression].value;
    
    if ((second==NIL_VALUE)||(minute==NIL_VALUE)||(hour==NIL_VALUE)||(day==NIL_VALUE)||(week==NIL_VALUE)||(month==NIL_VALUE)||(year==NIL_VALUE)) {
        self.outputs=[NSArray arrayWithObject:@"Invalid"];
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
    
    self.outputs = [NSArray arrayWithObjects:[NSString displayOfDouble:self.second], [NSString displayOfDouble:self.minute], [NSString displayOfDouble:self.hour], [NSString displayOfDouble:self.day], [NSString displayOfDouble:self.week], [NSString displayOfDouble:month], [NSString displayOfDouble:self.year], nil];
}

@synthesize inputTitles=_inputTitles, outputTitles=_outputTitles;

- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [NSArray arrayWithObjects:@"sec", @"min", @"hr", @"day", @"week", @"month", @"year", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = self.inputTitles;
    }
    return _outputTitles;
}

@end

