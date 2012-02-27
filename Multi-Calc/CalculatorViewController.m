//
//  CalculatorViewController.m
//  Calculator
//
//  Created by Lee Danilek on 6/23/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <AudioToolbox/AudioToolbox.h>
#import "CalculatorViewController.h"
#define VARIABLE_PREFIX @"%"//replaces all instances of VARIABLE_PREFIX with @"%"
#define CURSOR_BLINK_TIME .56
#import "NSString+ConvenienceString.h"

#define GRAPHANALYZEDONE @"Graph Analyze Done"

@interface CalculatorViewController() {
    double totalProgress;//these are variables to speed graphing
    double currentProgress;
}
+ (NSString *)insertString:(NSString *)inserted intoString:(NSString *)superstring atIndex:(unsigned int)index;
- (void)moveDisplayUp;
- (BOOL)stringFits:(NSString *)string;
- (void)performScroll;
- (NSString *)textOfLine:(unsigned int)line;
- (UILabel *)displayLine:(unsigned int)line;
- (void)noBlinkingOrCursor;
@end

@implementation CalculatorViewController
@synthesize expressionToCompute=_expressionToCompute;
@synthesize delegate=_delegate;
@synthesize explanationLabel=_explanationLabel;
@synthesize buttonsAboveGraph=_buttonsAboveGraph;

- (int)indexOfLastLineUsed {
    if (![self.display5.text isEqualToString:@""]) return 5;
    if (![self.display4.text isEqualToString:@""]) return 4;
    if (![self.display3.text isEqualToString:@""]) return 3;
    if (![self.display2.text isEqualToString:@""]) return 2;
    return 1;
}

- (UILabel *)lastUsedLine {
    return [self displayLine:[self indexOfLastLineUsed]];
}

- (int)firstBlankLineIndex {
    int lastUsed = [self indexOfLastLineUsed];
    if (lastUsed==5) {
        [self moveDisplayUp];
        return 5;
    }
    return lastUsed+1;
}

@synthesize cursorIndex=_cursorIndex;
- (void)expressionAnswer:(NumberValue)answer {
    [self noBlinkingOrCursor];
    self.expressionToCompute=@"";
    self.expressionCursorIndex=0;
    NSString *answerString=[NSString displayOfValue:answer delegate:self.delegate];
    [self lastUsedLine].text=[[self lastUsedLine].text stringByAppendingString:[@"=" stringByAppendingString:answerString]];
    self.cursorLine=[self firstBlankLineIndex];
    self.cursorIndex=0;
    
    [[NSString stringWithFormat:@"%@→Ans", [NSString replacementForValue:answer delegate:self.delegate]] analyzeVariableSetterDelegate:self.delegate];
    [self blink];
}

- (unsigned int)safeCursorIndex {
    NSString *lineText = [self textOfLine:self.cursorLine];
    if (_cursorIndex>lineText.length) {
        _cursorIndex=lineText.length;
    }
    return _cursorIndex;
}

@synthesize cursorLine=_cursorLine;
- (void)setCursorLine:(unsigned int)cursorLine {
    if (cursorLine>5) {//check bounds
        [self moveDisplayUp];
        cursorLine=5;
    }
    if (cursorLine<1) {
        cursorLine=1;
    }
    if (cursorLine!=_cursorLine) {//has changed
        _cursorLine=cursorLine;
        NSString *textAtNewCursorLine=[self textOfLine:cursorLine];
        NSRange rangeBeforeCursor = NSMakeRange(0, self.safeCursorIndex);
        NSString *textBeforeCursor = [textAtNewCursorLine substringWithRange:rangeBeforeCursor];
        NSRange rangeOfBeforeCursorInExpression = [self.expressionToCompute rangeOfString:textBeforeCursor];
        if (rangeOfBeforeCursorInExpression.length) {
            self.expressionCursorIndex=rangeOfBeforeCursorInExpression.location+rangeOfBeforeCursorInExpression.length;
        }
        [self blink];
    }
}

- (void)moveDisplayUp {
    if (self.type==GraphingCalculatorTypeYEquals)return;
    for (int n=1; n<5; n++) {
        [self displayLine:n].text=[self textOfLine:n+1];
    }
    self.display5.text=@"";
}

- (NSString *)textOfLine:(unsigned int)line {
    if (line<1) {
        line=1;
    }
    if (line>5) {
        line=5;
    }
    switch (line) {
        case 1:
            return self.display1.text;
            
        case 2:
            return self.display2.text;
            
        case 3:
            return self.display3.text;
            
        case 4:
            return self.display4.text;
            
        case 5:
            return self.display5.text;
            
        default:
            NSLog(@"This is an impossible state");
            abort();
    }
}

- (UILabel *)displayLine:(unsigned int)line {
    if (line<1) {
        line=1;
    }
    if (line>5) {
        line=5;
    }
    switch (line) {
        case 1:
            return self.display1;
            
        case 2:
            return self.display2;
            
        case 3:
            return self.display3;
            
        case 4:
            return self.display4;
            
        case 5:
            return self.display5;
            
        default:
            NSLog(@"This is an impossible state");
            abort();
    }
}

- (int)minimumCursorIndex {
    if (self.type==GraphingCalculatorTypeYEquals) {
        return 2;
    } else {
        return 0;
    }
}

- (void)setCursorIndex:(unsigned int)cursorIndex {//range: 0 to end of screen
    if (cursorIndex!=_cursorIndex) {
        if (cursorIndex>=[self minimumCursorIndex]) {
            NSString *currentTextAtLine = [[self textOfLine:self.cursorLine] stringByReplacingOccurrencesOfString:CURSOR withString:@""];
            if (cursorIndex>currentTextAtLine.length) {
                cursorIndex=currentTextAtLine.length;
            }
            NSString *proposedText = [currentTextAtLine stringByAppendingString:CURSOR];
            BOOL fitsOnLine = [self stringFits:proposedText];
            if (fitsOnLine) {
                _cursorIndex=cursorIndex;
            } else {
                _cursorIndex=[self minimumCursorIndex];
                self.cursorLine++;
            }
        } else {
            self.cursorLine--;
            unsigned int endOfCursorLine=[self textOfLine:self.cursorLine].length;
            _cursorIndex=endOfCursorLine;
        }
        [self blink];
    }
}

- (void)insertCursor {
    NSString *currentTextAtLine = [self textOfLine:self.cursorLine];
    NSString *newLineText = [CalculatorViewController insertString:CURSOR intoString:currentTextAtLine atIndex:self.cursorIndex];
    [self displayLine:self.cursorLine].text=newLineText;
    [self performSelector:@selector(removeCursor) withObject:nil afterDelay:CURSOR_BLINK_TIME];
}

- (void)blink {
    [self noBlinkingOrCursor];
    [self insertCursor];
}

+ (NSString *)string:(NSString *)string remove:(NSString *)substring {
    return [string stringByReplacingOccurrencesOfString:substring withString:@""];
}

- (void)noBlinkingOrCursor {
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(insertCursor) object:nil];
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(removeCursor) object:nil];
    self.display1.text=[self.class string:self.display1.text remove:CURSOR];
    self.display2.text=[self.class string:self.display2.text remove:CURSOR];
    self.display3.text=[self.class string:self.display3.text remove:CURSOR];
    self.display4.text=[self.class string:self.display4.text remove:CURSOR];
    self.display5.text=[self.class string:self.display5.text remove:CURSOR];
}

- (void)removeCursor {
    self.display1.text=[self.class string:self.display1.text remove:CURSOR];
    self.display2.text=[self.class string:self.display2.text remove:CURSOR];
    self.display3.text=[self.class string:self.display3.text remove:CURSOR];
    self.display4.text=[self.class string:self.display4.text remove:CURSOR];
    self.display5.text=[self.class string:self.display5.text remove:CURSOR];
    [self performSelector:@selector(insertCursor) withObject:nil afterDelay:CURSOR_BLINK_TIME];
}

+ (NSSet *)operationsWhichNeedArgumentBefore {
    return [[NSSet alloc] initWithObjects:@"+", @"*", @"/", @"^", @"²", @"→", nil];
}

#define ANIMATED YES

#define PERCENTSERIOUS 90

- (NSString *)randomFunnyExplanation {
    int (^randomBetween)(int, int) = ^(int lower, int higher) {
        int range = higher-lower+1;
        int randomNumber = 0;
        if (range>0) {
            randomNumber = rand()%range+lower;
        } else {
            randomNumber = lower;
        }
        return randomNumber;
    };
    int random = randomBetween(0,10);
    switch (random) {
        case 0:
            return @"Goofing Off";
            break;
            
        case 1:
            return @"Listening to Music";
            break;
            
        case 2:
            return @"Procrastinating";
            break;
            
        case 3:
            return @"Calculating π";
            break;
            
        case 4:
            return @"Referencing internet";
            break;
            
        case 5:
            return @"Taking a nap";
            break;
            
        case 6:
            return @"Crashing device";
            break;
            
        case 7:
            return @"Reading your mind";
            break;
            
        case 8:
            return @"Forgetting what to do";
            break;
            
        case 9:
            return @"Starting over";
            break;
            
        case 10:
            return @"Transferring files";
            break;
            
        default:
            return @"Playing angry birds";
            break;
    }
}

- (NSString *)explanationWord {
    int (^randomBetween)(int, int) = ^(int lower, int higher) {
        int range = higher-lower+1;
        int randomNumber = 0;
        if (range>0) {
            randomNumber = rand()%range+lower;
        } else {
            randomNumber = lower;
        }
        return randomNumber;
    };
    NSString *serious = @"";
    if (self.type==GraphingCalculatorTypeDefault) {
        serious=@"Computing Expression";
    } else if (self.type==GraphingCalculatorTypeGraph) {
        serious=@"Calculating Graph Values";
    } else if (self.type==GraphingCalculatorTypeTable) {
        serious=@"Calculating Table";
    }
    if (randomBetween(0,100)<=PERCENTSERIOUS) {
        return serious;
    } else {
        return [self randomFunnyExplanation];
    }
}

- (void)setProgress:(double)newProgress {
    if (self.operationProgressBar.isHidden) self.operationProgressBar.hidden=NO;
    [self.operationProgressBar setProgress:newProgress animated:NO];
    self.explanationLabel.text=[self explanationWord];
    if (self.explanationLabel.isHidden) self.explanationLabel.hidden=NO;
    if (newProgress==0) {
        self.operationProgressBar.hidden=YES;
        self.explanationLabel.hidden=YES;
    }
    if (newProgress==1) {
        self.explanationLabel.hidden=YES;
    }
}
/*
- (void)sendMessage:(NSArray *)message
{
    void(^handleMessage)(void) = ^ {
        if ([message containsObject:@"AllProcessesComplete"]) {
            NSLog(@"All Done");
            currentProgress=0;
            totalProgress=0;
            [self setProgress:1];
            [self.operationProgressBar setProgress:1 animated:NO];
            self.operationProgressBar.hidden = YES;
            self.operationProgressBar.progress = 0;
            return;
        }
        if ([message containsObject:@"GraphAnalyzeDone"]) {
            if (self.type==GraphingCalculatorTypeGraph)[self.graphView setNeedsDisplay];
            return;
        }
        NSString *type = [message objectAtIndex:0];
        NSString *topic = [message objectAtIndex:1];
        NSString *valueIdentifier = [message objectAtIndex:2];
        NSString *value = [message objectAtIndex:3];
        if ([type isEqual:@"AnalyzeInput"]) {//type starting step 2 of 3
            
            if ([topic isEqualToString:@"Progress"]) {
                
                if ([valueIdentifier isEqual:@"TotalProcessCount"]) {
                    if (self.type==GraphingCalculatorTypeDefault) {
                        if (!totalProgress) {
                            totalProgress=[value doubleValue];
                        }
                    }
                } else if ([valueIdentifier isEqualToString:@"Starting"]) {
                    if (self.type==GraphingCalculatorTypeDefault) {
                        self.operationProgressBar.hidden=NO;
                        
                        if ([value isEqual:@"Next"]) {
                            currentProgress++;
                        }
                        double toAddOrSubtract = 1/(totalProgress*3);
                        double fraction = currentProgress/totalProgress;
                        fraction -= toAddOrSubtract;
                        
                        if (fraction>1) fraction=1;
                        if (fraction<0) fraction=0;
                        NSLog(@"Set Progress to %g%@", fraction*100, @"%");
                        [self setProgress:fraction];
                    }
                } else if ([valueIdentifier isEqualToString:@"Ending"]) {
                    if (self.type==GraphingCalculatorTypeDefault) {
                        self.operationProgressBar.hidden=NO;
                        
                        double toAddOrSubtract = 1/(totalProgress*3);
                        double fraction = currentProgress/totalProgress;
                        fraction += 2*toAddOrSubtract;
                        
                        if (fraction>1) fraction=1;
                        if (fraction<0) fraction=0;
                        NSLog(@"Set Progress to %g%@", fraction*100, @"%");
                        [self setProgress:fraction];
                    }
                }
                
            }
            
        } else if ([type isEqual:@"ComputeFunction"]) {
            if ([topic isEqual:@"GraphValues"]) {
                if ([valueIdentifier isEqual:@"TotalProcessCount"]) {
                    if ((self.type==GraphingCalculatorTypeGraph)||(self.type==GraphingCalculatorTypeTable)) {
                        if (!totalProgress) {
                            totalProgress=[value doubleValue];
                        }
                    }
                } else if ([valueIdentifier isEqualToString:@"Starting"]) {
                    if ((self.type==GraphingCalculatorTypeGraph)||(self.type==GraphingCalculatorTypeTable)) {
                        self.operationProgressBar.hidden=NO;
                        
                        if ([value isEqual:@"Next"]) {
                            currentProgress++;
                        }
                        double toAddOrSubtract = 1/(totalProgress*3);
                        double fraction = currentProgress/totalProgress;
                        fraction -= toAddOrSubtract;
                        
                        if (fraction>1) fraction=1;
                        if (fraction<0) fraction=0;
                        NSLog(@"Set Progress to %g%@", fraction*100, @"%");
                        [self setProgress:fraction];
                    }
                } else if ([valueIdentifier isEqualToString:@"Ending"]) {
                    if ((self.type==GraphingCalculatorTypeGraph)||(self.type==GraphingCalculatorTypeTable)) {
                        self.operationProgressBar.hidden=NO;
                        
                        double toAddOrSubtract = 1/(totalProgress*3);
                        double fraction = currentProgress/totalProgress;
                        fraction += 2*toAddOrSubtract;
                        
                        if (fraction>1) fraction=1;
                        if (fraction<0) fraction=0;
                        NSLog(@"Set Progress to %g%@", fraction*100, @"%");
                        [self setProgress:fraction];
                    }
                }
            }
        }
    };
    if ([self.delegate supportsBlocks]) {
        dispatch_async(dispatch_get_main_queue(), handleMessage);
    } else {
        handleMessage();
    }
}
*/

@synthesize displayView=_displayView;

@synthesize answerKey=_answerKey;
@synthesize firstButtonView=_firstButtonView;
@synthesize secondButtonView=_secondButtonView;
@synthesize thirdButtonView=_thirdButtonView;
@synthesize fourthButtonView=_fourthButtonView;

@synthesize tablesView=_tablesView;
@synthesize operationProgressBar=_operationProgressBar;

- (void)hideTablesView
{
    self.tablesView.hidden=YES;
}

- (void)loadButtons
{
    if (!self.firstButtonView) {
        CGRect newFrame = self.buttonScrollView.bounds;
        CalculatorButtonsView *firstButtons=[[CalculatorButtonsView alloc] initWithFrame:newFrame];
        self.firstButtonView = firstButtons;
        self.firstButtonView.calculatorViewController=self;
        [self.buttonScrollView addSubview:self.firstButtonView];
        
        newFrame.origin.x+=self.buttonScrollView.bounds.size.width;
        CalculatorButtonsView *secondButtons=[[CalculatorButtonsView alloc] initWithFrame:newFrame];
        self.secondButtonView = secondButtons;
        self.secondButtonView.calculatorViewController=self;
        [self.buttonScrollView addSubview:self.secondButtonView];
        
        newFrame.origin.x+=self.buttonScrollView.bounds.size.width;
        CalculatorButtonsView *thirdButtons = [[CalculatorButtonsView alloc] initWithFrame:newFrame];
        self.thirdButtonView = thirdButtons;
        self.thirdButtonView.calculatorViewController=self;
        [self.buttonScrollView addSubview:self.thirdButtonView];
        
        newFrame.origin.x+=self.buttonScrollView.bounds.size.width;
        CalculatorButtonsView *fourthButtons=[[CalculatorButtonsView alloc] initWithFrame:newFrame];
        self.fourthButtonView = fourthButtons;
        self.fourthButtonView.calculatorViewController=self;
        [self.buttonScrollView addSubview:self.fourthButtonView];
        
        self.buttonScrollView.pagingEnabled=YES;
        self.buttonScrollView.contentSize = CGSizeMake(self.buttonScrollView.bounds.size.width*4, self.buttonScrollView.bounds.size.height);
    }
    BOOL secondKeyboards = !self.firstOperationLayoutShowing;
    self.firstButtonView.second = secondKeyboards;
    [self.firstButtonView setUpButtonPage:0];
    self.secondButtonView.second = secondKeyboards;
    [self.secondButtonView setUpButtonPage:1];
    self.thirdButtonView.second = secondKeyboards;
    [self.thirdButtonView setUpButtonPage:2];
    self.fourthButtonView.second = secondKeyboards;
    [self.fourthButtonView setUpButtonPage:3];
}

- (void)setUpGraph {
    UIPanGestureRecognizer *pangesture = [[UIPanGestureRecognizer alloc] initWithTarget:self.graphView action:@selector(scroll:)];
    UIPinchGestureRecognizer *pinchgesture = [[UIPinchGestureRecognizer alloc] initWithTarget:self.graphView action:@selector(zoom:)];
    [self.graphView addGestureRecognizer:pangesture];
    [self.graphView addGestureRecognizer:pinchgesture];
}

- (void)generalProgress:(NSNotification *)notification {
    NSString *general = [notification.userInfo objectForKey:GENERALINFO];
    if ([general isEqualToString:ALLDONE]) {
        NSLog(@"All Done");
        currentProgress=0;
        totalProgress=0;
        [self setProgress:1];
        [self.operationProgressBar setProgress:1 animated:NO];
        self.operationProgressBar.hidden = YES;
        self.operationProgressBar.progress = 0;
    }
}

- (void)calculationProgress:(NSNotification *)notification {
    if (self.type==GraphingCalculatorTypeDefault) {
        NSString *progressPropertyOfNotification = [notification.userInfo objectForKey:PROGRESSPROPERTY];
        if ([progressPropertyOfNotification isEqualToString:ENDINGNEXT]) {
            double toSubtract = 1/(totalProgress*3);
            double fraction = currentProgress/totalProgress;
            fraction += toSubtract;
            if (fraction>1) fraction=1;
            if (fraction<0) fraction=0;
            [self setProgress:fraction];
        } else if ([progressPropertyOfNotification isEqualToString:STARTINGNEXT]) {
            NSNumber *progressNumber = [notification.userInfo objectForKey:PROGRESSION];
            currentProgress+=[progressNumber intValue];
            double toSubtract = 1/(totalProgress*3);
            double fraction = currentProgress/totalProgress;
            fraction -= toSubtract;
            if (fraction>1) fraction=1;
            if (fraction<0) fraction=0;
            [self setProgress:fraction];
        } else if ([progressPropertyOfNotification isEqualToString:TOTAL]) {
            NSNumber *totalNumber = [notification.userInfo objectForKey:TOTAL];
            if (!totalProgress) {
                totalProgress=[totalNumber intValue];
            }
        }
    }
}

- (void)functionProgress:(NSNotification *)notification {
    NSString *progressPropertyOfNotification = [notification.userInfo objectForKey:PROGRESSPROPERTY];
    if ([progressPropertyOfNotification isEqualToString:GRAPHANALYZEDONE]) {
        if (self.type==GraphingCalculatorTypeGraph) {
            [self.graphView setNeedsDisplay];
        }
    } else if ([progressPropertyOfNotification isEqualToString:STARTINGNEXT]) {
        NSNumber *progression = [notification.userInfo objectForKey:PROGRESSION];
        self.operationProgressBar.hidden=NO;
        currentProgress+=[progression intValue];
        double toSubtract = 1/(totalProgress*3);
        double fraction = currentProgress/totalProgress;
        fraction-=toSubtract;
        if (fraction>1) fraction=1;
        if (fraction<0) fraction=0;
        //NSLog(@"Set Progress to %g%@", fraction*100, @"%");
        [self setProgress:fraction];
    } else if ([progressPropertyOfNotification isEqualToString:TOTAL]) {
        NSNumber *totalNumber = [notification.userInfo objectForKey:TOTAL];
        if (!totalProgress) {
            totalProgress=[totalNumber doubleValue];
        }
    }
    NSString *general = [notification.userInfo objectForKey:GENERALINFO];
    if ([general isEqualToString:ALLDONE]) {
        NSLog(@"All Done");
        currentProgress=0;
        totalProgress=0;
        [self setProgress:1];
        [self.operationProgressBar setProgress:1 animated:NO];
        self.operationProgressBar.hidden = YES;
        self.operationProgressBar.progress = 0;
    }
}

- (void)viewWillAppear:(BOOL)animated
{
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(functionProgress:) name:COMPUTEFUNCTIONPROGRESS object:self.delegate];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(calculationProgress:) name:ANALYZEINPUTPROGRESS object:self.delegate];
    [self hideTablesView];
    [self setUpGraph];
    [self loadButtons];
    [super viewWillAppear:animated];
}
@synthesize buttonScrollView;
@synthesize type=_type;

- (NSString *)analyzeFunctionInput:(NSString *)function {
    NSString *final = [[[function deleteSubstring:@"Y="] deleteSubstring:@"X="] deleteSubstring:@"r="];
    if ([final isEqualToString:@""]) {
        return @"";
    }
    final = [final deleteSubstring:@" "];
    final = [final stringByReplacingOccurrencesOfString:@"²" withString:@"^2"];
    while ([final occurancesOfString:@"("]>[final occurancesOfString:@")"]) {
        final=[final stringByAppendingString:@")"];
    }
    while ([final occurancesOfString:@"("]<[final occurancesOfString:@")"]) {
        final=[@"(" stringByAppendingString:final];
    }
    
    if ([self.delegate valueForSettingTitle:@"analyzeExpressionDelegate"]) {
        final = [final stringByReplacingOccurrencesOfString:@"sec" withString:@"QW"];
        final = [final stringByReplacingOccurrencesOfString:@"π" withString:@"pi"];
        final = [final stringByReplacingOccurrencesOfString:@"Φ" withString:@"phi"];
        BOOL should = [final containsLetters];
        NSDictionary *variables = nil;
        NSDictionary *constants = nil;
        NSDictionary *hiddenConstants = nil;
        if ([_delegate valueForSettingTitle:@"Variables Enabled"]&&should) variables = [_delegate variables];
        if ([_delegate valueForSettingTitle:@"Constants Enabled"]&&should) constants = [_delegate constants];
        if ([_delegate valueForSettingTitle:@"Secrets Enabled"]&&should) hiddenConstants = [_delegate hiddenConstants];
        for (NSString *variable in variables) {
            if ([final containsString:variable]) {
                NSString *replacement = [NSString stringWithFormat:@"(%@)", [NSString stringForDouble:[[variables objectForKey:variable] doubleValue]]];
                final = [final stringByReplacingOccurrencesOfString:variable withString:replacement];
            }
        }
        
        for (NSString *hiddenConstant in hiddenConstants) {
            if ([final containsString:hiddenConstant]) {
                NSString *replacement = [NSString stringWithFormat:@"(%@)", [NSString stringForDouble:[[hiddenConstants objectForKey:hiddenConstant] doubleValue]]];
                final = [final stringByReplacingOccurrencesOfString:hiddenConstant withString:replacement];
            }
        }
        
        for (NSString *constant in constants) {
            if ([final containsString:constant]&&![constant isEqual:@"e"]) {
                NSString *replacement = [NSString stringWithFormat:@"(%@)", [NSString stringForDouble:[[constants objectForKey:constant] doubleValue]]];
                final = [final stringByReplacingOccurrencesOfString:constant withString:replacement];
            }
        }
        
        if ([final containsString:@"e"]) {
            final = [final stringByReplacingOccurrencesOfString:@"e" withString:[NSString stringWithFormat:@"(%g)", [[constants objectForKey:@"e"] doubleValue]]];
        }
        final = [final stringByReplacingOccurrencesOfString:@"QW" withString:@"sec"];
    }
    
    final = [final stringByReplacingOccurrencesOfString:@"*-" withString:@"*@%!"];
    final = [final stringByReplacingOccurrencesOfString:@"+-" withString:@"+@%!"];
    final = [final stringByReplacingOccurrencesOfString:@"/-" withString:@"/@%!"];
    final = [final stringByReplacingOccurrencesOfString:@"^-" withString:@"^@%!"];
    final = [final stringByReplacingOccurrencesOfString:@"(-" withString:@"(@%!"];
    
    return final;
}

- (NSString *)analyzeFunctionName:(NSString *)function {
    NSString *final = [[[function stringByReplacingOccurrencesOfString:@"Y=" withString:@""] stringByReplacingOccurrencesOfString:@"X=" withString:@""] stringByReplacingOccurrencesOfString:@"r=" withString:@""];
    return final;
}

- (NSString *)variable {
    if ([self.delegate valueForSettingTitle:@"Polar"]) return THETA;
    if ([self.delegate valueForSettingTitle:@"Parametric"]) {
        return @"t";
    }
    return @"x";
    
}

- (UIColor *)yequalsbackgroundColor
{
    if (UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad) {
        return [UIColor colorWithRed:.8 green:.8 blue:1 alpha:1];
    } else {
        return [UIColor clearColor];
    }
}

- (void)setType:(GraphingCalculatorType)newType
{
    [self noBlinkingOrCursor];
    if (self.type==GraphingCalculatorTypeYEquals) {//always updates equations when leaving y=
        [self noBlinkingOrCursor];
        [self.brain.functions replaceObjectAtIndex:0 withObject:[self analyzeFunctionInput:self.display1.text]];
        [self.brain.functions replaceObjectAtIndex:1 withObject:[self analyzeFunctionInput:self.display2.text]];
        [self.brain.functions replaceObjectAtIndex:2 withObject:[self analyzeFunctionInput:self.display3.text]];
        [self.brain.functions replaceObjectAtIndex:3 withObject:[self analyzeFunctionInput:self.display4.text]];
        [self.brain.functions replaceObjectAtIndex:4 withObject:[self analyzeFunctionInput:self.display5.text]];
        
        [self.brain.functionNames replaceObjectAtIndex:0 withObject:[self analyzeFunctionName:self.display1.text]];
        [self.brain.functionNames replaceObjectAtIndex:1 withObject:[self analyzeFunctionName:self.display2.text]];
        [self.brain.functionNames replaceObjectAtIndex:2 withObject:[self analyzeFunctionName:self.display3.text]];
        [self.brain.functionNames replaceObjectAtIndex:3 withObject:[self analyzeFunctionName:self.display4.text]];
        [self.brain.functionNames replaceObjectAtIndex:4 withObject:[self analyzeFunctionName:self.display5.text]];
    }
    
    if (newType==GraphingCalculatorTypeDefault) {
        self.cursorLine=0;
        self.cursorIndex=[self minimumCursorIndex];
        self.brain.selectorToCallOnEnter=@selector(maybeAnalyzeInput:);
        self.display1.text=@"";
        self.display2.text=@"";
        self.display3.text=@"";
        self.display4.text=@"";
        self.display5.text=@"";
        self.graphView.hidden=YES;
    } else if (newType==GraphingCalculatorTypeYEquals) {
        self.cursorLine=1;
        self.cursorIndex=100;
        self.brain.selectorToCallOnEnter=@selector(analyzeExpression:);
        if ([self.delegate valueForSettingTitle:@"Function"]) {
            self.display1.text=[@"Y=" stringByAppendingString:[[self.brain functionNames] objectAtIndex:0]];
            self.display2.text=[@"Y=" stringByAppendingString:[[self.brain functionNames] objectAtIndex:1]];
            self.display3.text=[@"Y=" stringByAppendingString:[[self.brain functionNames] objectAtIndex:2]];
            self.display4.text=[@"Y=" stringByAppendingString:[[self.brain functionNames] objectAtIndex:3]];
            self.display5.text=[@"Y=" stringByAppendingString:[[self.brain functionNames] objectAtIndex:4]];
            self.display1.textColor = [UIColor blueColor];
            self.display2.textColor = [UIColor redColor];
            self.display3.textColor = [UIColor brownColor];
            self.display4.textColor = [UIColor orangeColor];
            self.display5.textColor = [UIColor purpleColor];
            self.display1.backgroundColor = [self yequalsbackgroundColor];
            self.display2.backgroundColor = [self yequalsbackgroundColor];
            self.display3.backgroundColor = [self yequalsbackgroundColor];
            self.display4.backgroundColor = [self yequalsbackgroundColor];
            self.display5.backgroundColor = [self yequalsbackgroundColor];
        } else if ([self.delegate valueForSettingTitle:@"Parametric"]) {
            self.display1.text=[@"X=" stringByAppendingString:[[self.brain functionNames] objectAtIndex:0]];
            self.display2.text=[@"Y=" stringByAppendingString:[[self.brain functionNames] objectAtIndex:1]];
            self.display3.text=[@"X=" stringByAppendingString:[[self.brain functionNames] objectAtIndex:2]];
            self.display4.text=[@"Y=" stringByAppendingString:[[self.brain functionNames] objectAtIndex:3]];
            self.display5.text=@"";
            self.display1.textColor = [UIColor blueColor];
            self.display2.textColor = [UIColor blueColor];
            self.display3.textColor = [UIColor redColor];
            self.display4.textColor = [UIColor redColor];
            self.display1.backgroundColor = [self yequalsbackgroundColor];
            self.display2.backgroundColor = [self yequalsbackgroundColor];
            self.display3.backgroundColor = [self yequalsbackgroundColor];
            self.display4.backgroundColor = [self yequalsbackgroundColor];
        } else if ([self.delegate valueForSettingTitle:@"Polar"]) {
            self.display1.text=[@"r=" stringByAppendingString:[[self.brain functionNames] objectAtIndex:0]];
            self.display2.text=[@"r=" stringByAppendingString:[[self.brain functionNames] objectAtIndex:1]];
            self.display3.text=[@"r=" stringByAppendingString:[[self.brain functionNames] objectAtIndex:2]];
            self.display4.text=[@"r=" stringByAppendingString:[[self.brain functionNames] objectAtIndex:3]];
            self.display5.text=[@"r=" stringByAppendingString:[[self.brain functionNames] objectAtIndex:4]];
            self.display1.textColor = [UIColor blueColor];
            self.display2.textColor = [UIColor redColor];
            self.display3.textColor = [UIColor brownColor];
            self.display4.textColor = [UIColor orangeColor];
            self.display5.textColor = [UIColor purpleColor];
        }
        self.expressionToCompute=@"";
        self.cursorLine=1;
        self.cursorIndex=[self minimumCursorIndex];
        self.expressionCursorIndex=0;
        self.brain.nestedParenthesis=0;
        [self blink];
        self.graphView.hidden=YES;
    } else if (newType==GraphingCalculatorTypeGraph) {
        self.graphView.hidden=NO;
        [self updateFunctionValuesAndThen:^{
            if (self.type==GraphingCalculatorTypeGraph)[self.graphView setNeedsDisplay];
            //[self sendMessage:[NSArray arrayWithObject:@"AllProcessesComplete"]];
            [[NSNotificationCenter defaultCenter] postNotificationName:GENERALPROCESSINFORMATION object:self userInfo:[NSDictionary dictionaryWithObjectsAndKeys:ALLDONE, GENERALINFO, nil]];
        }];
    } else if (newType==GraphingCalculatorTypeTable) {
        self.brain.selectorToCallOnEnter=nil;
        self.graphView.hidden=YES;
        [self.tablesView reloadData];
        self.tablesView.hidden=NO;
        self.tablesView.superview.hidden=NO;
    }
    if ((self.type==GraphingCalculatorTypeTable) && (self.type!=newType)) {
        [self hideTablesView];
    }
    if (newType==GraphingCalculatorTypeYEquals) {
        if ([self.delegate valueForSettingTitle:@"Function"]) [self.answerKey setTitle:@"x" forState:UIControlStateNormal];
        else if ([self.delegate valueForSettingTitle:@"Parametric"]) [self.answerKey setTitle:@"t" forState:UIControlStateNormal];
        else if ([self.delegate valueForSettingTitle:@"Polar"]) [self.answerKey setTitle:@"θ" forState:UIControlStateNormal];
    } else {
        [self.answerKey setTitle:@"Ans" forState:UIControlStateNormal];
    }
    if (newType!=GraphingCalculatorTypeYEquals) {
        self.display1.textColor = defaultDisplayColor;
        self.display2.textColor = defaultDisplayColor;
        self.display3.textColor = defaultDisplayColor;
        self.display4.textColor = defaultDisplayColor;
        self.display5.textColor = defaultDisplayColor;
        self.display1.backgroundColor = [UIColor clearColor];
        self.display2.backgroundColor = [UIColor clearColor];
        self.display3.backgroundColor = [UIColor clearColor];
        self.display4.backgroundColor = [UIColor clearColor];
        self.display5.backgroundColor = [UIColor clearColor];
    }
    _type=newType;
    self.cursorLine=1;
    self.cursorIndex=100;
}
- (void)updateFunctionValuesAndThen:(void(^)(void))block
{
    if (self.type==GraphingCalculatorTypeGraph)[self.graphView setNeedsDisplay];
    self.brain.selectorToCallOnEnter=nil;
    [self.brain deleteAllFunctionValues];
    BOOL function = [self.delegate valueForSettingTitle:@"Function"];
     BOOL preloadfunction = [self.delegate valueForSettingTitle:@"Pre-Load Function"];
    BOOL parametric = [self.delegate valueForSettingTitle:@"Parametric"];
    BOOL polar = [self.delegate valueForSettingTitle:@"Polar"];
    void(^update)(void) = ^(void) {
        if (function) {
            if (preloadfunction) {
                for (int n=1; n<=[self.brain usefulFunctions]; n++) {
                    [self.brain computeFunction:n starting:self.graphView.loadXMin ending:self.graphView.loadXMax step:self.graphView.loadXStep];
                    //[ProgramBrain sendMessage:@"GraphAnalyzeDone"];
                    [[NSNotificationCenter defaultCenter] postNotificationName:COMPUTEFUNCTIONPROGRESS object:self userInfo:[NSDictionary dictionaryWithObjectsAndKeys:[NSNumber numberWithInt:1], PROGRESSION, GRAPHANALYZEDONE, PROGRESSPROPERTY, nil]];
                }
            }
        } else if (parametric) {
            double tMin = [self.delegate valueForSettingTitle:@"T Min"];
            double tMax = [self.delegate valueForSettingTitle:@"T Max"];
            double tIncrement = [self.delegate valueForSettingTitle:@"T Increment"];
            for (int n=1; n<=[self.brain usefulFunctions]; n++) {
                [self.brain compute:n starting:tMin ending:tMax step:tIncrement];
                //[ProgramBrain sendMessage:@"GraphAnalyzeDone"];
                [[NSNotificationCenter defaultCenter] postNotificationName:COMPUTEFUNCTIONPROGRESS object:self userInfo:[NSDictionary dictionaryWithObjectsAndKeys:[NSNumber numberWithInt:1], PROGRESSION, GRAPHANALYZEDONE, PROGRESSPROPERTY, nil]];
            }
        } else if (polar) {
            double min= [self.delegate valueForSettingTitle:@"Min θ"];
            double max = [self.delegate valueForSettingTitle:@"Max θ"];
            double increment = [self.delegate valueForSettingTitle:@"θ Increment"];
            for (int n=1; n<=[self.brain usefulFunctions]; n++) {
                [self.brain compute:n starting:min ending:max step:increment];
                [[NSNotificationCenter defaultCenter] postNotificationName:COMPUTEFUNCTIONPROGRESS object:self userInfo:[NSDictionary dictionaryWithObjectsAndKeys:[NSNumber numberWithInt:1], PROGRESSION, GRAPHANALYZEDONE, PROGRESSPROPERTY, nil]];
                //[ProgramBrain sendMessage:@"GraphAnalyzeDone"];
            }
        }
    };
    if ([self.delegate supportsBlocks]) {
        dispatch_queue_t functionValueCompute = dispatch_queue_create("Compute Function Values", NULL);
        dispatch_async(functionValueCompute, ^{
            update();
            dispatch_async(dispatch_get_main_queue(), block);
        });
    } else {
        update();
        block();
    }
}
- (void)viewDidAppear:(BOOL)animated
{
    
    [self blink];
    self.brain.parametric = [self.delegate valueForSettingTitle:@"Parametric"];
    self.brain.polar = [self.delegate valueForSettingTitle:@"Polar"];
    self.graphView.tStep= [self.delegate valueForSettingTitle:@"T Increment"];
    self.graphView.tMin = [self.delegate valueForSettingTitle:@"T Min"];
    self.graphView.tMax = [self.delegate valueForSettingTitle:@"T Max"];
    self.graphView.thetaStep= [self.delegate valueForSettingTitle:@"θ Increment"];
    self.graphView.thetaMin = [self.delegate valueForSettingTitle:@"Min θ"];
    self.graphView.thetaMax = [self.delegate valueForSettingTitle:@"Max θ"];
    self.graphView.parametric = [self.delegate valueForSettingTitle:@"Parametric"];
    self.graphView.polar = [self.delegate valueForSettingTitle:@"Polar"];
    self.graphView.preloadFunction = [self.delegate valueForSettingTitle:@"Pre-Load Function"];
    self.graphView.loadXMax=[self.delegate valueForSettingTitle:@"Max X"];
    self.graphView.loadXMin = [self.delegate valueForSettingTitle:@"Min X"];
    self.graphView.loadXStep = [self.delegate valueForSettingTitle:@"X Step"];
    self.graphView.scale=[self.delegate valueForSettingTitle:@"Scale"];
    self.brain.radians = [self.delegate valueForSettingTitle:@"Radians"];
    [self.brain setVariable];
    [super viewDidAppear:animated];
    
    
    if (![[NSUserDefaults standardUserDefaults] boolForKey:@"Has Started Grapher Up Before"]) {
        [[NSUserDefaults standardUserDefaults] setBool:YES forKey:@"Has Started Grapher Up Before"];
        [[NSUserDefaults standardUserDefaults] synchronize];
        [self performScroll];
        /*
        UIAlertView *alertView = [[UIAlertView alloc] initWithTitle:@"Tips" message:@"Scroll the keypad to see more possibilities. Scroll and zoom graph (may be slow) and shake for settings." delegate:self cancelButtonTitle:@"Later" otherButtonTitles:@"Ok", nil];
        [alertView show];*/
    }
    [self.buttonScrollView flashScrollIndicators];
}

- (void)scrollToButtonView:(unsigned int)index {
    CGRect rect = CGRectMake(self.buttonScrollView.bounds.size.width*(index-1), 0, self.buttonScrollView.bounds.size.width, self.buttonScrollView.bounds.size.height);
    [self.buttonScrollView scrollRectToVisible:rect animated:YES];
}

- (void)scrollBack {
    [self scrollToButtonView:1];
}

- (void)performScroll {
    [self scrollToButtonView:2];
    [self performSelector:@selector(scrollBack) withObject:nil afterDelay:.5];
}

- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex
{
    NSString *title = [alertView buttonTitleAtIndex:buttonIndex];
    if ([title isEqualToString:@"Ok"]) {
        
    }
}

- (void)viewDidDisappear:(BOOL)animated
{
    [self noBlinkingOrCursor];
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [super viewDidDisappear:animated];
}


- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    self.modalTransitionStyle=UIModalTransitionStyleFlipHorizontal;
    return self;
}
@synthesize firstOperationLayoutShowing=_firstOperationLayoutShowing;

- (IBAction)modePressed:(UIButton *)sender
{
    NSString *mode = sender.titleLabel.text;
    if ([mode isEqualToString:@"Menu"]) {
        [self.delegate dismissModalViewControllerAnimated:YES];
    } else if ([mode isEqualToString:@"2nd"]) {
        //sender.highlighted=YES;
        int x = [self buttonScrollView].contentOffset.x;
        if (x<100) {
            [self scrollToButtonView:2];
        }
        self.firstOperationLayoutShowing = !self.firstOperationLayoutShowing;
        [sender setTitle:@"1st" forState:UIControlStateNormal];
        /*for (CalculatorButtonsView  *buttonView in self.buttonScrollView.subviews) {
            buttonView.second=!self.firstOperationLayoutShowing;
        }*/
        [self loadButtons];
    } else if ([mode isEqualToString:@"1st"]) {
        //sender.highlighted=YES;
        self.firstOperationLayoutShowing = !self.firstOperationLayoutShowing;
        [sender setTitle:@"2nd" forState:UIControlStateNormal];
        /*for (CalculatorButtonsView  *buttonView in self.buttonScrollView.subviews) {
         buttonView.second=!self.firstOperationLayoutShowing;
         }*/
        [self loadButtons];
    } else if ([mode isEqual:@"Y="]) {
        if (self.type!=GraphingCalculatorTypeYEquals) {
            self.type=GraphingCalculatorTypeYEquals;
        } else {
            self.type=GraphingCalculatorTypeDefault;
        }
    } else if ([mode isEqual:@"Graph"]) {
        if (self.type!=GraphingCalculatorTypeGraph) {
            self.type=GraphingCalculatorTypeGraph;
        } else {
            self.type=GraphingCalculatorTypeYEquals;
        }
    } else if ([mode isEqual:@"Table"]) {
        if (self.type!=GraphingCalculatorTypeTable) {
            self.type=GraphingCalculatorTypeTable;
        } else {
            self.type=GraphingCalculatorTypeYEquals;
        }
    } else if ([mode isEqual:@"^"]) {
        self.cursorLine--;
    } else if ([mode isEqual:@"v"]) {
        self.cursorLine++;
    } else if ([mode isEqualToString:@"<"]) {
        self.cursorIndex--;
        self.expressionCursorIndex--;
    } else if ([mode isEqualToString:@">"]) {
        self.cursorIndex++;
        self.expressionCursorIndex++;
    }
}

- (BOOL)newExpression
{
    return [self.expressionToCompute isEqualToString:@""];
}

+ (NSString *)insertString:(NSString *)inserted intoString:(NSString *)superstring atIndex:(unsigned int)index {
    if (index>superstring.length) {
        return [superstring stringByAppendingString:inserted];
    }
    NSString *beforeIndex = [superstring substringToIndex:index];
    NSString *afterIndex = [superstring substringFromIndex:index];
    return [NSString stringWithFormat:@"%@%@%@", beforeIndex, inserted, afterIndex];
}


- (BOOL)stringFits:(NSString *)string
{
    double length = [string sizeWithFont:self.display1.font].width;
    return (length<self.display1.bounds.size.width);
}

@synthesize expressionCursorIndex;

- (void)addTextToDisplay:(NSString *)text {
    UILabel *label = [self displayLine:self.cursorLine];
    label.text=[CalculatorViewController insertString:text intoString:[self textOfLine:self.cursorLine] atIndex:self.cursorIndex];
    self.expressionToCompute = [CalculatorViewController insertString:text intoString:self.expressionToCompute atIndex:self.expressionCursorIndex];
    self.cursorIndex+=text.length;
    self.expressionCursorIndex+=text.length;
}

- (void)addToDisplayCharacter:(NSString *)character
{
#define LENGTH_OF_LINE 14
    if ([character isEqualToString:@""]) {
        NSLog(@"No Character"); return;
    }
    [self noBlinkingOrCursor];
    if (self.type==GraphingCalculatorTypeDefault) {
        if ([[self.class operationsWhichNeedArgumentBefore] containsObject:character]) {//auto-insert Ans
            if ([self newExpression]) {
                character = [@"Ans" stringByAppendingString:character];
            }
        }
        [self addTextToDisplay:character];
    } else if (self.type==GraphingCalculatorTypeYEquals) {
        [self addTextToDisplay:character];
    }
    [self blink];
}

@synthesize display1=_display1, display2=_display2, display3=_display3, display4=_display4, display5=_display5;

- (CalculatorBrain *)brain{
    if (!brain)
    {
        brain = [[CalculatorBrain alloc] init];
        brain.delegate=(id <MathematicAnalyzationDelegate>) self.delegate;
    }
    return brain;
}

- (IBAction)digitPressed:(UIButton *)sender
{
    NSString *digit = sender.titleLabel.text;
    [self addToDisplayCharacter:digit];
}

- (NSString *)deleteLastCharacter//returns character deleted
{
    if (!self.cursorIndex) return @"";
    [self noBlinkingOrCursor];
    UILabel *cursorLabel = [self displayLine:self.cursorLine];
    NSString *current= [self textOfLine:self.cursorLine];
    NSRange range = NSMakeRange(self.cursorIndex-1, 1);
    NSString *deleted = [current substringWithRange:range];
    NSString *beginning = [current substringToIndex:self.cursorIndex-1];
    NSString *after = [current substringFromIndex:self.cursorIndex];
    cursorLabel.text=[beginning stringByAppendingString:after];
    if (self.type==GraphingCalculatorTypeDefault) {
        NSString *expressionBeginning = [self.expressionToCompute substringToIndex:self.expressionCursorIndex-1];
        NSString *expressionAfter = [self.expressionToCompute substringFromIndex:self.expressionCursorIndex];
        self.expressionToCompute=[expressionBeginning stringByAppendingString:expressionAfter];
        self.expressionCursorIndex--;
    }
    self.cursorIndex--;
    return deleted;
}

@synthesize graphView=_graphView;

- (IBAction)operationPressed:(UIButton *)sender
{
    NSString *operation = sender.currentTitle;
    [self operationName:operation];
}

- (void)clear {
    if (self.type==GraphingCalculatorTypeDefault) {
        //if (self.firstOperationLayoutShowing) {//C
        if ([self newExpression]||self.cursorLine==1) {//clear all
            [self.display1 setText:@""];
            [self.display2 setText:@""];
            [self.display3 setText:@""];
            self.display4.text = @"";
            self.cursorLine=1;
        } else {//clear lines working
            if (self.cursorLine==2) {
                self.display2.text = @"";
                self.display3.text = @"";
                self.display4.text = @"";
            } else if (self.cursorLine==3) {
                self.display3.text = @"";
                self.display4.text = @"";
            } else if (self.cursorLine==4) {
                self.display4.text = @"";
            }
        }
        self.brain.nestedParenthesis=0;
        self.expressionToCompute=@"";
        self.display5.text=@"";//need somewhere to type
        [self blink];
    } else if (self.type==GraphingCalculatorTypeYEquals) {
        BOOL parametric = [self.delegate valueForSettingTitle:@"Parametric"];
        BOOL polar = [self.delegate valueForSettingTitle:@"Polar"];
        switch (self.cursorLine) {
            case 1:
                if (parametric)self.display1.text=@"X=";
                else if (polar)self.display1.text=@"r=";
                else self.display1.text=@"Y=";
                break;
                
            case 2:
                if (polar)self.display2.text = @"r=";
                else self.display2.text=@"Y=";//function or parametric
                break;
                
            case 3:
                if (parametric)self.display3.text=@"X=";
                else if (polar)self.display3.text=@"r=";
                else self.display3.text=@"Y=";
                break;
                
            case 4:
                if (polar)self.display4.text=@"r=";
                else self.display4.text=@"Y=";
                break;
                
            case 5:
                if (parametric)self.display5.text=@"";
                else if (polar)self.display5.text=@"r=";
                else self.display5.text=@"Y=";
                break;
                
            default:
                NSLog(@"Check firstLineOfDisplayWithNewEquation");
                abort();
        }
    }
    self.cursorIndex=[self minimumCursorIndex];
    self.expressionCursorIndex=0;
}

- (void)equals {
    if (self.type==GraphingCalculatorTypeYEquals) {
        return;
    }
    if ([self newExpression]) {
        [self addToDisplayCharacter:@"Ans"];
    }
    
    //int oldCursorLine=self.cursorLine;
    [self noBlinkingOrCursor];
    NSString *toCalculate = self.expressionToCompute;
    dispatch_queue_t calculateQueue = dispatch_queue_create("Calculate on Graphing Calculator", NULL);//create queue
    
    int decimals = [self.delegate valueForSettingTitle:@"Decimal Place Value"];
    dispatch_async(calculateQueue, ^{
        NumberValue answer = [self.brain computeExpression:toCalculate];//may take a while, send to other queue (allow other interface to work)
        answer.value = Round(answer.value,decimals);
        if (GoodValue(answer)) {
            if (answer.value==42) {
                [self.delegate playGoodSound];
            }
        } else {
            //sound
            [self.delegate playSound];
        }
        
        dispatch_async(dispatch_get_main_queue(), ^{//update UI in main thread
            if (self.type==GraphingCalculatorTypeDefault) {
                BOOL hasNotChanged = NO;
                NSString *mayBeChanged = self.expressionToCompute;
                hasNotChanged = [mayBeChanged isEqualToString:toCalculate];
                if (hasNotChanged) {//if user hasn't changed equation
                    [self expressionAnswer:answer];//adds "=<#answer#>"
                    //if (oldCursorLine==self.cursorLine) self.cursorLine++;
                    //self.expressionToCompute=@"";
                    //[self blink];
                    //[ProgramBrain analyzeVariableSetter:[NSString stringWithFormat:@"%@→Ans", [ProgramBrain replacementForValue:answer delegate:self.delegate]] delegate:self.delegate];
                }
                [[NSNotificationCenter defaultCenter] postNotificationName:GENERALPROCESSINFORMATION object:self userInfo:[NSDictionary dictionaryWithObjectsAndKeys:ALLDONE, GENERALINFO, nil]];
            }
        });
    });
    dispatch_release(calculateQueue);
}

- (void)operationName:(NSString *)operation
{
    [self noBlinkingOrCursor];
    if ([operation isEqual:@"C"]) {
        [self clear];
    } else if ([operation isEqualToString:@"="]) {//=
        [self equals];
    } else if ([operation isEqual:@"⬅"]) {
        [self.brain deleteCharacter:[self deleteLastCharacter]];
    } else if ([[CalculatorButtonsView operationsWithParenthesisValue] containsObject:operation]) {
        [self addToDisplayCharacter:[operation stringByAppendingString:@"("]];
        self.brain.nestedParenthesis++;
    } else if ([operation isEqualToString:@")"]) {
        [self addToDisplayCharacter:@")"];
        self.brain.nestedParenthesis--;
    } else if ([operation isEqualToString:@"("]) {
        [self addToDisplayCharacter:@"("];
        self.brain.nestedParenthesis++;
    } else {
        [self addToDisplayCharacter:operation];
    }
}

- (void)didReceiveMemoryWarning
{
    // Releases the view if it doesn't have a superview.
    [super didReceiveMemoryWarning];
    
    // Release any cached data, images, etc that aren't in use.
}

#pragma mark - View lifecycle

 // Implement viewDidLoad to do additional setup after loading the view, typically from a nib.
 - (void)viewDidLoad
 {
     self.firstOperationLayoutShowing=YES;
     self.cursorLine=1;
     self.cursorIndex=0;
     self.expressionCursorIndex=0;
     self.display1.text = @"";
     self.display2.text = @"";
     self.display3.text = @"";
     self.display4.text = @"";
     self.display5.text = @"";
     if (UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad) {
         defaultDisplayColor = [UIColor whiteColor];
     } else {
         defaultDisplayColor = [UIColor blackColor];
     }
     self.expressionToCompute = @"";
     self.explanationLabel.text=@"";
     self.graphView.hidden=YES;
     self.graphView.delegate=(CalculatorBrain <GraphEquationsDelegate> *)self.brain;
     self.firstOperationLayoutShowing=YES;
     [super viewDidLoad];
 }

- (void)viewDidUnload
{
    [self setOperationProgressBar:nil];
    [self setExplanationLabel:nil];
    [self setButtonsAboveGraph:nil];
    [super viewDidUnload];
    // Release any retained subviews of the main view.
    // e.g. self.myOutlet = nil;
}
- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    // Return YES for supported orientations
    BOOL portrait = (interfaceOrientation == UIInterfaceOrientationPortrait)||(interfaceOrientation == UIInterfaceOrientationPortraitUpsideDown);
    if (portrait) {
        self.displayView.frame=CGRectMake(6, 5, 307, 194);
    } else {
        CGRect screen = [[UIScreen mainScreen] bounds];
        CGRect newRect = CGRectMake(0, 0, screen.size.height, screen.size.width);
        self.displayView.frame=newRect;
    }
    if (UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPhone) {
        self.graphView.bounds=self.displayView.bounds;
    }
    
    if (self.type==GraphingCalculatorTypeGraph){
        [self.graphView setNeedsDisplay];
    }
    if (UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPhone) return YES;
    if ((self.type==GraphingCalculatorTypeDefault)||(self.type==GraphingCalculatorTypeYEquals)) {
        return portrait;
    } else if ((self.type==GraphingCalculatorTypeGraph)||(self.type==GraphingCalculatorTypeTable)) {
        for (UIButton *button in self.buttonsAboveGraph) {
            if (![button.currentTitle isEqualToString:@"Menu"]) {
                button.hidden=!portrait;
            } else {
                if (!portrait) button.frame = CGRectMake(10, 640, button.bounds.size.width, button.bounds.size.height);
                else button.frame=CGRectMake(10, 413, 155, 108);
            }
        }
        return YES;
    }
    return NO;
}

- (NSArray *)tableViewXValues {
    NSMutableArray *toAddTo = [[NSMutableArray alloc] init];
    double start = [self.delegate valueForSettingTitle:@"Table Minimum"];
    double end = [self.delegate valueForSettingTitle:@"Table Maximum"];
    double increase = [self.delegate valueForSettingTitle:@"Table Increment"];
    for (double n=start; n<=end; n+=increase) {
        //start = [self.delegate valueForSettingTitle:@"X Minimum"];
        [toAddTo addObject:[NSNumber numberWithDouble:n]];
    }
    return [toAddTo copy];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    int amount = [[self tableViewXValues] count];
    return amount;
}

- (NSString *)analyzeNumber:(double)number//for table
{
    double value = number;
    if (value!=NIL_VALUE) {
        return [NSString stringWithFormat:@"%g", Round(value, [self.delegate valueForSettingTitle:@"Round Decimal Place"])];
    } else {
        return @"";
    }
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section
{
    NSString *spaces = @"      ";
    NSString *startingSpace = @"";
    if (UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad) {
        spaces = @"               ";
        startingSpace = @"                                     ";
    }
    if ([self.delegate valueForSettingTitle:@"Function"]) {
        return [NSString stringWithFormat:@"%@x%@y1%@y2%@y3%@y4%@y5",startingSpace, spaces, spaces, spaces, spaces,spaces];
    } else if ([self.delegate valueForSettingTitle:@"Parametric"]) {
        return [NSString stringWithFormat:@"%@t%@x1%@y1%@x2%@y2",startingSpace, spaces, spaces, spaces, spaces];
    } else if ([self.delegate valueForSettingTitle:@"Polar"]) {
        return [NSString stringWithFormat:@"%@θ%@r1%@r2%@r3%@r4%@r5",startingSpace, spaces, spaces, spaces, spaces,spaces];
    } else {
        return @"";
    }
    
}

#define IPHONE_OFFSET_TABLE_LABELS 50
#define LABELS_HEIGHT 30
#define LABELS_WIDTH 50
#define LABELS_TOP_DISTANCE 5

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *cellIdentifier = @"TableCell";
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    if (cell == nil) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIdentifier];
    }
    UIFont *font = [UIFont fontWithName:@"Courier New" size:16];
    double OFFSET_TABLE_LABELS = IPHONE_OFFSET_TABLE_LABELS;
    double originX = 5;
    if (UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM()) {
        OFFSET_TABLE_LABELS=90;
        originX = 190;
    }
    
    CGRect labelFrame = CGRectMake(originX, LABELS_TOP_DISTANCE, LABELS_WIDTH, LABELS_HEIGHT);
    UILabel *xLabel = [[UILabel alloc] initWithFrame:labelFrame];
    xLabel.text=[self analyzeNumber:[[[self tableViewXValues] objectAtIndex:indexPath.row] doubleValue]];
    double x=[xLabel.text doubleValue];
    xLabel.font=font;
    
   labelFrame.origin.x+=OFFSET_TABLE_LABELS;
    UILabel *y1Label = [[UILabel alloc] initWithFrame:labelFrame];
    y1Label.text=[self analyzeNumber:[self.brain function:1 forX:x]];
    y1Label.font=font;
    
    labelFrame.origin.x+=OFFSET_TABLE_LABELS;
    UILabel *y2Label = [[UILabel alloc] initWithFrame:labelFrame];
    y2Label.text=[self analyzeNumber:[self.brain function:2 forX:x]];
    y2Label.font=font;
    
    labelFrame.origin.x+=OFFSET_TABLE_LABELS;
    UILabel *y3Label = [[UILabel alloc] initWithFrame:labelFrame];
    y3Label.text=[self analyzeNumber:[self.brain function:3 forX:x]];
    y3Label.font=font;
    
    labelFrame.origin.x+=OFFSET_TABLE_LABELS;
    UILabel *y4Label = [[UILabel alloc] initWithFrame:labelFrame];
    y4Label.text=[self analyzeNumber:[self.brain function:4 forX:x]];
    y4Label.font=font;
    
    labelFrame.origin.x+=OFFSET_TABLE_LABELS;
    UILabel *y5Label = [[UILabel alloc] initWithFrame:labelFrame];
    y5Label.text=[self analyzeNumber:[self.brain function:5 forX:x]];
    y5Label.font=font;
    
    if (x==42) {
        UILabel *hintLabel = [[UILabel alloc] initWithFrame:CGRectMake(5, 0, 250, 40)];
        hintLabel.text = @"Use Passcode in Constants List";
        [cell.contentView addSubview:hintLabel];
    } else {
    [cell.contentView addSubview:xLabel];
    [cell.contentView addSubview:y1Label];
    [cell.contentView addSubview:y2Label];
    [cell.contentView addSubview:y3Label];
    [cell.contentView addSubview:y4Label];
    [cell.contentView addSubview:y5Label];
    }
    
    cell.detailTextLabel.text = @"";
    cell.textLabel.text = @"";
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    return cell;
}

@end
