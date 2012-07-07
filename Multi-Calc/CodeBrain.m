//
//  CodeBrain.m
//  Calculator
//
//  Created by Lee Danilek on 12/10/11.
//  Copyright (c) 2011 Hanover High School. All rights reserved.
//


#import "CodeBrain.h"

@implementation CodeBrain


+ (NSString *)baseCode:(NSString *)clearText withVariation:(int)variation
{
    //NSString *adaptedclear = clearText;
    NSString *hazyText = [clearText stringByReplacingOccurrencesOfString:@" " withString:@"*"];
    double probabilityPerDigit = 26/variation;
    NSMutableArray *digitProbabilities = [[NSMutableArray alloc] init];
    for (int n=0; n<variation; n++) {
        [digitProbabilities addObject:[NSNumber numberWithDouble:(n*probabilityPerDigit)]];
    }
    [digitProbabilities addObject:[NSNumber numberWithDouble:26]];
    
    for (int n=0; n<clearText.length; n++) {
        NSString *letter = [clearText substringWithRange:NSMakeRange(n, 1)];
        int decimalValue = [letter valueOfCharacter];
        if (decimalValue) {
            NSString *letterValue = [NSString stringWithFormat:@"%d", decimalValue];
            NSString *baseLetter = [NSString stringWithFormat:@"%@ ", [letterValue convertBase:10 toBase:variation]];
            
            NSString *adaptedBaseReplacement = baseLetter;
            for (int n=0; n<baseLetter.length-1; n++) {
                NSString *digitString = [baseLetter substringWithRange:NSMakeRange(n, 1)];
                int digit = [digitString intValue];
                double maxProbability = [[digitProbabilities objectAtIndex:digit+1] doubleValue];
                double minProbability = [[digitProbabilities objectAtIndex:digit] doubleValue];
                int random = [ProgramBrain randomBetweenMin:minProbability+1 andMax:maxProbability];
                NSString *randomLetter = [NSString letter:random];
                adaptedBaseReplacement = [NSString stringWithFormat:@"%@%@%@", [adaptedBaseReplacement substringToIndex:n], randomLetter, [adaptedBaseReplacement substringFromIndex:n+1]];
            }
            NSLog(@"Base Coded Letter %@ to %@", letter, adaptedBaseReplacement);
            int distanceFromEnd = (int)clearText.length-n;
            int indexForLetterNow = (int)hazyText.length-distanceFromEnd;
            NSString *afterLetter = [hazyText substringFromIndex:indexForLetterNow+1];
            NSString *beforeLetter = [hazyText substringToIndex:indexForLetterNow];
            hazyText = [NSString stringWithFormat:@"%@%@%@", beforeLetter, adaptedBaseReplacement, afterLetter];
        }
    }
    NSLog(@"Coded %@ into %@", clearText, hazyText);
    return hazyText;
}

+ (NSString *)baseDecode:(NSString *)code withVariation:(int)variation {
    NSString *clearText = code;
    clearText = [clearText stringByReplacingOccurrencesOfString:@"*" withString:@"* "];
    double probabilityPerDigit = 26/variation;
    NSMutableArray *digitProbabilities = [[NSMutableArray alloc] init];
    for (int n=0; n<variation; n++) {
        [digitProbabilities addObject:[NSNumber numberWithDouble:(n*probabilityPerDigit)]];
    }
    [digitProbabilities addObject:[NSNumber numberWithDouble:26]];
    for (int n=0; n<code.length; n++) {
        NSString *letter = [code substringWithRange:NSMakeRange(n, 1)];
        int indexCodedLetter = [letter valueOfLetter];
        if (indexCodedLetter) {
            int digitBase = 0;
            for (int i = 0; i<digitProbabilities.count-1; i++) {
                double maxProbability = [[digitProbabilities objectAtIndex:i+1] doubleValue];
                double minProbability = [[digitProbabilities objectAtIndex:i] doubleValue];
                if ((indexCodedLetter>minProbability)&&(indexCodedLetter<=maxProbability)) {
                    digitBase=i;
                }
            }
            clearText = [clearText stringByReplacingOccurrencesOfString:letter withString:[NSString stringWithFormat:@"%d", digitBase]];
        }
    }
    NSArray *letters = [clearText componentsSeparatedByString:@" "];
    //NSString *baseLetters = clearText;
    clearText = [@" " stringByAppendingString:clearText];
    for (int n=0; n<letters.count; n++) {
        NSString *letter = [letters objectAtIndex:n];
        NSString *decodedLetter;// = letter;
        if (![letter containsString:@"*"]) {
            if ([clearText containsString:letter]) {
                int index = [[letter convertBase:variation toBase:10] intValue];
                decodedLetter = [NSString letter:index];
                
                int indexOfLetter = (int)[clearText rangeOfString:letter].location;
                NSString *before = [clearText substringToIndex:indexOfLetter];
                NSString *after = [clearText substringFromIndex:indexOfLetter+letter.length];
                int spacesBefore = [before occurancesOfString:@" "];
                while ((spacesBefore<n)) {
                    indexOfLetter = (int)[after rangeOfString:letter].location+indexOfLetter+1;
                    before = [clearText substringToIndex:indexOfLetter];
                    after = [clearText substringFromIndex:indexOfLetter+letter.length];
                    spacesBefore = [before occurancesOfString:@" "];
                }
                
                //int endOfLetter = indexOfLetter+letter.length;
                
                //NSString *upToThatPoint = [clearText substringToIndex:indexOfLetter];
                //NSString *afterLetter = [clearText substring
                clearText = [NSString stringWithFormat:@"%@%@%@", before, decodedLetter, after];
                //clearText = [clearText stringByReplacingOccurrencesOfString:[NSString stringWithFormat:@" %@ ", letter] withString:[NSString stringWithFormat:@"%@ ", decodedLetter]];
                NSLog(@"Base %@ = Letter %@", letter, decodedLetter);
            }
        }
    }
    clearText = [clearText stringByReplacingOccurrencesOfString:@" " withString:@""];
    clearText = [clearText stringByReplacingOccurrencesOfString:@"*" withString:@" "];
    NSLog(@"Decoded %@ to %@", code, clearText);
    return clearText;
}

+ (NSString *)codeClearText:(NSString *)clearText withCodeType:(CodeType)type variation:(int)variation
{
    if (type==BaseSwitch) {
        return [self.class baseCode:(NSString *)clearText withVariation:(int)variation];
    } else {
        return @"";
    }
}

+ (NSString *)decodeCode:(NSString *)code withCodeType:(CodeType)type variation:(int)variation
{
    if (type==BaseSwitch) {
        return [self.class baseDecode:(NSString *)code withVariation:(int)variation];
    } else {
        return @"";
    }
}



@synthesize formula=_formula;

- (void)compute
{
    clearText = [self.inputs objectAtIndex:0];
    hazyText = [self.inputs objectAtIndex:1];
    type = [[self.inputs objectAtIndex:2] analyzeExpression].value;
    variance = [[self.inputs objectAtIndex:3] analyzeExpression].value;
    if (!variance) variance=2;
    BOOL inputClearText = ![clearText isEqualToString:@""];
	if ((type==NIL_VALUE)||(variance==NIL_VALUE)) {
        self.outputs=[NSArray arrayWithObject:@"Invalid"];
        return;
    }
    NSString *final = @"";
    //add programming stuff
    
    if (inputClearText) {
        if (type==1) {
            final = [self.class codeClearText:clearText withCodeType:BaseSwitch variation:variance];
        }
        hazyText=final;
    } else {
        if (type==1) {
            final = [self.class decodeCode:hazyText withCodeType:BaseSwitch variation:variance];
        }
        clearText=final;
    }
    
    _formula = final;
    self.outputs=[NSArray arrayWithObject:final];
}

@synthesize inputTitles=_inputTitles, outputTitles=_outputTitles;

- (NSArray *)inputTitles
{
    if (!_inputTitles){
        _inputTitles = [NSArray arrayWithObjects:@"Clear", @"Code", @"Type", @"V", nil];
    }
    return _inputTitles;
}

- (NSArray *)outputTitles
{
    if (!_outputTitles){
        _outputTitles = [NSArray arrayWithObjects:@"Final", nil];
    }
    return _outputTitles;
}

@synthesize onlyOneInput;

- (BOOL)onlyOneInput {
    return NO;
}

@synthesize name;

- (NSString *)name
{
    if (!name){
        name = @"Coding";
    }
    return name;
}

- (NSString *)formula
{
    if (!_formula){
        _formula = @"This program is for encoding messages using special cyphers specific to this app. They are most easily decoded using this program (on someone else's device). Input Clear message or Coded message. Then input Type (currently 1-2). Finally input variation (completely changes final but uses the same cypher), which practically allows integers 2-10.";
    }
    return _formula;
}

@end
