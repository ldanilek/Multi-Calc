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
#import "ProgramBrain.h"

@interface CalculatorViewController()
- (void)performScroll;
@end

@implementation CalculatorViewController
@synthesize delegate=_delegate;
@synthesize tableViewDisplay;
@synthesize explanationLabel;
@synthesize buttonsAboveGraph;

#define ANIMATED YES

#define PERCENTSERIOUS 90

- (NSString *)randomFunnyExplanation {
    int random = [ProgramBrain randomBetweenMin:0 andMax:10];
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
    GraphingCalculatorType type = self.type;
    NSString *serious = @"";
    if (type==GraphingCalculatorTypeDefault) {
        serious=@"Computing Expression";
    } else if (type==GraphingCalculatorTypeGraph) {
        serious=@"Calculating Graph Values";
    } else if (type==GraphingCalculatorTypeTable) {
        serious=@"Calculating Table";
    }
    if ([ProgramBrain randomBetweenMin:0 andMax:100]<=PERCENTSERIOUS) {
        return serious;
    } else {
        return [self randomFunnyExplanation];
    }
}

- (void)setProgress:(double)newProgress {
    self.operationProgressBar.hidden=NO;
    [self.operationProgressBar setProgress:newProgress animated:NO];
    self.explanationLabel.text=[self explanationWord];
    self.explanationLabel.hidden=NO;
    if (newProgress==0) {
        self.operationProgressBar.hidden=YES;
        self.explanationLabel.hidden=YES;
    }
    if (newProgress==1) {
        self.explanationLabel.hidden=YES;
    }
}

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
            [self.graphView setNeedsDisplay];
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

@synthesize displayView;

@synthesize answerKey;
@synthesize firstButtonView;
@synthesize secondButtonView;
@synthesize thirdButtonView;
@synthesize fourthButtonView;

@synthesize tablesView;
@synthesize operationProgressBar;



- (void)hideTablesView
{
    [self.tablesView removeFromSuperview];
    [self.tableViewDisplay setHidden:YES];
    self.tablesView.hidden=YES;
    //[self.tablesView release];
}

- (void)loadButtons
{
    BOOL loadedAlready = YES;
    if (!self.firstButtonView) {
        loadedAlready=NO;
        firstButtonView = [[CalculatorButtonsView alloc] initWithFrame:self.buttonScrollView.bounds];
        firstButtonView.calculatorViewController=self;
    }
    firstButtonView.second = !self.firstOperationLayoutShowing;
    [firstButtonView setUpButtonPage:0];
    if (!loadedAlready) [self.buttonScrollView addSubview:firstButtonView];
    
    CGRect newFrame = firstButtonView.frame;
    if (!loadedAlready) {
        newFrame.origin.x+=self.buttonScrollView.bounds.size.width;
        secondButtonView = [[CalculatorButtonsView alloc] initWithFrame:newFrame];
        secondButtonView.calculatorViewController=self;
    }
    secondButtonView.second = !self.firstOperationLayoutShowing;
    [secondButtonView setUpButtonPage:1];
    if (!loadedAlready) [self.buttonScrollView addSubview:secondButtonView];
    
    if (!loadedAlready) {
        newFrame.origin.x+=self.buttonScrollView.bounds.size.width;
        thirdButtonView = [[CalculatorButtonsView alloc] initWithFrame:newFrame];
        thirdButtonView.calculatorViewController=self;
    }
    thirdButtonView.second = !self.firstOperationLayoutShowing;
    [thirdButtonView setUpButtonPage:2];
    if (!loadedAlready) [self.buttonScrollView addSubview:thirdButtonView];
    
    if (!loadedAlready) {
        newFrame.origin.x+=self.buttonScrollView.bounds.size.width;
        fourthButtonView = [[CalculatorButtonsView alloc] initWithFrame:newFrame];
        fourthButtonView.calculatorViewController=self;
    }
    fourthButtonView.second = !self.firstOperationLayoutShowing;
    [fourthButtonView setUpButtonPage:3];
    if (!loadedAlready) [self.buttonScrollView addSubview:fourthButtonView];
    
    if (!loadedAlready) {
        self.buttonScrollView.pagingEnabled=YES;
        self.buttonScrollView.contentSize = CGSizeMake(self.buttonScrollView.bounds.size.width*4, self.buttonScrollView.bounds.size.height);
    }
}

- (void)setUpGraph {
    UIPanGestureRecognizer *pangesture = [[UIPanGestureRecognizer alloc] initWithTarget:self.graphView action:@selector(scroll:)];
    UIPinchGestureRecognizer *pinchgesture = [[UIPinchGestureRecognizer alloc] initWithTarget:self.graphView action:@selector(zoom:)];
    [self.graphView addGestureRecognizer:pangesture];
    [self.graphView addGestureRecognizer:pinchgesture];
}

- (void)viewWillAppear:(BOOL)animated
{
    //[self setGraphFrame];
    [self setUpGraph];
    [self loadButtons];
    [super viewWillAppear:animated];
}
@synthesize buttonScrollView;

@synthesize shouldBlinkCursor;

@synthesize type;

- (NSString *)analyzeFunctionInput:(NSString *)function {
    
    
    NSString *final = [[[function stringByReplacingOccurrencesOfString:@"Y=" withString:@""] stringByReplacingOccurrencesOfString:@"X=" withString:@""] stringByReplacingOccurrencesOfString:@"r=" withString:@""];
    if ([final isEqualToString:@""]) {
        return @"";
    }
    final = [final stringByReplacingOccurrencesOfString:@" " withString:@""];
    final = [final stringByReplacingOccurrencesOfString:@"²" withString:@"^2"];
    while ([ProgramBrain occurancesOfString:@"(" inString:final]>[ProgramBrain occurancesOfString:@")" inString:final]) {
        final=[final stringByAppendingString:@")"];
    }
    while ([ProgramBrain occurancesOfString:@"(" inString:final]<[ProgramBrain occurancesOfString:@")" inString:final]) {
        final=[@"(" stringByAppendingString:final];
    }
    
    if ([_delegate valueForSettingTitle:@"Enable for Graph"]) {
        final = [final stringByReplacingOccurrencesOfString:@"sec" withString:@"QW"];
        final = [final stringByReplacingOccurrencesOfString:@"asec" withString:@"[WQ"];
        final = [final stringByReplacingOccurrencesOfString:@"π" withString:@"pi"];
        final = [final stringByReplacingOccurrencesOfString:@"Φ" withString:@"phi"];
        BOOL should = [ProgramBrain containLetters:final];
        NSDictionary *variables = nil;
        NSDictionary *constants = nil;
        NSDictionary *hiddenConstants = nil;
        if ([_delegate valueForSettingTitle:@"Variables Enabled"]&&should) variables = [_delegate variables];
        if ([_delegate valueForSettingTitle:@"Constants Enabled"]&&should) constants = [_delegate constants];
        if ([_delegate valueForSettingTitle:@"Secrets Enabled"]&&should) hiddenConstants = [_delegate hiddenConstants];
        for (NSString *variable in variables) {
            if ([ProgramBrain string:final containsString:variable]) {
                NSString *replacement = [NSString stringWithFormat:@"(%@)", [ProgramBrain replacementFor:[[variables objectForKey:variable] doubleValue]]];
                final = [final stringByReplacingOccurrencesOfString:variable withString:replacement];
            }
        }
        
        for (NSString *hiddenConstant in hiddenConstants) {
            if ([ProgramBrain string:final containsString:hiddenConstant]) {
                NSString *replacement = [NSString stringWithFormat:@"(%@)", [ProgramBrain replacementFor:[[hiddenConstants objectForKey:hiddenConstant] doubleValue]]];
                final = [final stringByReplacingOccurrencesOfString:hiddenConstant withString:replacement];
            }
        }
        
        for (NSString *constant in constants) {
            if ([ProgramBrain string:final containsString:constant]&&![constant isEqual:@"e"]) {
                NSString *replacement = [NSString stringWithFormat:@"(%@)", [ProgramBrain replacementFor:[[constants objectForKey:constant] doubleValue]]];
                final = [final stringByReplacingOccurrencesOfString:constant withString:replacement];
            }
        }
        
        if ([ProgramBrain string:final containsString:@"e"]) {
            final = [final stringByReplacingOccurrencesOfString:@"e" withString:[NSString stringWithFormat:@"(%g)", [[constants objectForKey:@"e"] doubleValue]]];
        }
        final = [final stringByReplacingOccurrencesOfString:@"QW" withString:@"sec"];
        final = [final stringByReplacingOccurrencesOfString:@"[WQ" withString:@"asec"];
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
    if ([self.delegate valueForSettingTitle:@"Polar"]) return @"θ";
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
    if (self.type==GraphingCalculatorTypeYEquals) {//always updates equations when leaving y=
        [self deleteCursor];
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
        self.brain.selectorToCallOnEnter=@selector(maybeAnalyzeInput:);
        self.display1.text=@"";
        self.display2.text=@"";
        self.display3.text=@"";
        self.display4.text=@"";
        self.display5.text=@"";
        self.graphView.hidden=YES;
    } else if (newType==GraphingCalculatorTypeYEquals) {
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
        self.displayHidden=@"";
        self.firstLineOfDisplayWithNewEquation=1;
        self.lastLineOfDisplayWithNewEquation=1;
        self.brain.nestedParenthesis=0;
        [self addToDisplayCharacter:@"|"];
        self.shouldBlinkCursor=YES;
        self.graphView.hidden=YES;
    } else if (newType==GraphingCalculatorTypeGraph) {
        self.graphView.hidden=NO;
        [self updateFunctionValuesAndThen:^{
            [self.graphView setNeedsDisplay];
            //[self.spinner stopAnimating];
            [self sendMessage:[NSArray arrayWithObject:@"AllProcessesComplete"]];
        }];
    } else if (newType==GraphingCalculatorTypeTable) {
        self.brain.selectorToCallOnEnter=nil;
        self.graphView.hidden=YES;
        UIView *superView = self.displayView;
        if (UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad) {
            superView=self.tableViewDisplay;
            superView.hidden=NO;
        }
        self.tablesView = [[UITableView alloc] initWithFrame:superView.bounds style:UITableViewStylePlain];
        tablesView.delegate=self;
        tablesView.dataSource=self;
        self.tablesView.autoresizingMask=UIViewAutoresizingFlexibleWidth|UIViewAutoresizingFlexibleHeight;
        [superView insertSubview:tablesView belowSubview:self.spinner];
    }
    if ((type==GraphingCalculatorTypeTable) && (type!=newType)) {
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
    type=newType;
    
}
- (void)updateFunctionValuesAndThen:(void(^)(void))block
{
    [self.graphView setNeedsDisplay];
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
                    [ProgramBrain sendMessage:@"GraphAnalyzeDone"];
                }
            }
        } else if (parametric) {
            double tMin = [self.delegate valueForSettingTitle:@"T Min"];
            double tMax = [self.delegate valueForSettingTitle:@"T Max"];
            double tIncrement = [self.delegate valueForSettingTitle:@"T Increment"];
            for (int n=1; n<=[self.brain usefulFunctions]; n++) {
                [self.brain compute:n starting:tMin ending:tMax step:tIncrement];
                [ProgramBrain sendMessage:@"GraphAnalyzeDone"];
            }
        } else if (polar) {
            double min= [self.delegate valueForSettingTitle:@"Min θ"];
            double max = [self.delegate valueForSettingTitle:@"Max θ"];
            double increment = [self.delegate valueForSettingTitle:@"θ Increment"];
            for (int n=1; n<=[self.brain usefulFunctions]; n++) {
                [self.brain compute:n starting:min ending:max step:increment];
                [ProgramBrain sendMessage:@"GraphAnalyzeDone"];
            }
        }
    };
    if ([self.delegate supportsBlocks]) {
        [self.spinner startAnimating];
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
- (void)blink{
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(blinkCursor:) object:nil];
    [self performSelector:@selector(blinkCursor:) withObject:nil afterDelay:CURSOR_BLINK_TIME];
    [self addToDisplayCharacter:@"|"];
}

- (void)blinkCursor:(NSTimer *)timer
{
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(blinkCursor:) object:nil];
    if (self.shouldBlinkCursor) {
        BOOL cursorOnScreen = [ProgramBrain string:self.display1.text containsString:@"|"] || [ProgramBrain string:self.display2.text containsString:@"|"] || [ProgramBrain string:self.display3.text containsString:@"|"] || [ProgramBrain string:self.display4.text containsString:@"|"] || [ProgramBrain string:self.display5.text containsString:@"|"];
        if (cursorOnScreen) {
            [self deleteCursor];
        } else {
            [self addToDisplayCharacter:@"|"];
        }
    } else {
        [self deleteCursor];
    }
    [self performSelector:@selector(blinkCursor:) withObject:timer afterDelay:CURSOR_BLINK_TIME];
}

- (void)viewDidAppear:(BOOL)animated
{
    [self.graphView setNeedsDisplay];
    [self addToDisplayCharacter:@"|"]; self.shouldBlinkCursor=YES;
    [self performSelector:@selector(blinkCursor:) withObject:nil afterDelay:CURSOR_BLINK_TIME];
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
    [self.brain setVariable];
    self.brain.radians = [self.delegate valueForSettingTitle:@"Radians"];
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

- (void)scrollBack {
    CGRect rect = CGRectMake(self.buttonScrollView.bounds.size.width*0, 0, self.buttonScrollView.bounds.size.width, self.buttonScrollView.bounds.size.height);
    [self.buttonScrollView scrollRectToVisible:rect animated:YES];
}

- (void)performScroll {
    CGRect rect = CGRectMake(self.buttonScrollView.bounds.size.width*1, 0, self.buttonScrollView.bounds.size.width, self.buttonScrollView.bounds.size.height);
    [self.buttonScrollView scrollRectToVisible:rect animated:YES];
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
    self.shouldBlinkCursor=NO;
    [self deleteCursor];
    [super viewDidDisappear:animated];
}


- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    self.modalTransitionStyle=UIModalTransitionStyleFlipHorizontal;
    return self;
}


@synthesize spinner;

@synthesize firstOperationLayoutShowing;


@synthesize displayHidden;

@synthesize firstLineOfDisplayWithNewEquation, lastLineOfDisplayWithNewEquation;

@synthesize display;

- (NSString *)displayHidden
{
    if (!displayHidden) {
        displayHidden = @"";
    }
    return displayHidden;
}

- (IBAction)modePressed:(UIButton *)sender
{
    NSString *mode = sender.titleLabel.text;
    if ([mode isEqualToString:@"Menu"]) {
        [self.delegate dismissModalViewControllerAnimated:YES];
    } else if ([mode isEqualToString:@"2nd"]) {
        //sender.highlighted=YES;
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
    } else if ([mode isEqual:@"up"]) {
        if (self.type==GraphingCalculatorTypeYEquals){
            if (self.firstLineOfDisplayWithNewEquation==1){
                self.firstLineOfDisplayWithNewEquation=5;
                self.lastLineOfDisplayWithNewEquation=5;
            } else {
                self.firstLineOfDisplayWithNewEquation-=1;
                self.lastLineOfDisplayWithNewEquation=self.firstLineOfDisplayWithNewEquation;
            }
            [self deleteCursor];
            
        }
    } else if ([mode isEqual:@"down"]) {
        if (self.firstLineOfDisplayWithNewEquation==5){
            self.firstLineOfDisplayWithNewEquation=1;
            self.lastLineOfDisplayWithNewEquation=1;
        } else {
            self.firstLineOfDisplayWithNewEquation+=1;
            self.lastLineOfDisplayWithNewEquation=self.firstLineOfDisplayWithNewEquation;
        }
        [self deleteCursor];
    }
}

- (BOOL)newExpression
{
    int searchLine=firstLineOfDisplayWithNewEquation;
    NSString *display1WithoutCursor = [self.display1.text stringByReplacingOccurrencesOfString:@"|" withString:@""];
    NSString *display2WithoutCursor = [self.display2.text stringByReplacingOccurrencesOfString:@"|" withString:@""];
    NSString *display3WithoutCursor = [self.display3.text stringByReplacingOccurrencesOfString:@"|" withString:@""];
    NSString *display4WithoutCursor = [self.display4.text stringByReplacingOccurrencesOfString:@"|" withString:@""];
    NSString *display5WithoutCursor = [self.display5.text stringByReplacingOccurrencesOfString:@"|" withString:@""];
    BOOL firstLineIsNew = ((searchLine<=1)&&([display1WithoutCursor isEqual:@""]));
    BOOL secondLineIsNew = ((searchLine==2)&&([display2WithoutCursor isEqual:@""]));
    BOOL thirdLineIsNew = ((searchLine==3)&&([display3WithoutCursor isEqual:@""]));
    BOOL fourthLineIsNew = ((searchLine==4)&&([display4WithoutCursor isEqual:@""]));
    BOOL fifthLineIsNew = ((searchLine==5)&&([display5WithoutCursor isEqual:@""]));
    BOOL oneIsNew = (firstLineIsNew||secondLineIsNew||thirdLineIsNew||fourthLineIsNew||fifthLineIsNew);
    return oneIsNew;
    [self addToDisplayCharacter:@"|"]; self.shouldBlinkCursor=YES;
}

- (NSSet *)operationsWhichNeedArgumentBefore
{
    if (!operationsWhichNeedArgumentBefore) {
        operationsWhichNeedArgumentBefore=[[NSSet alloc] initWithObjects:@"+", @"*", @"/", @"^", @"²", @"→", nil];
    }
    return operationsWhichNeedArgumentBefore;
}

- (BOOL)stringFits:(NSString *)string
{
    double length = [string sizeWithFont:self.display1.font].width;
    return (length<self.display1.bounds.size.width);
}

- (void)addToDisplayCharacter:(NSString *)character
{
#define LENGTH_OF_LINE 14
    if (![character isEqual:@""]) {
        self.shouldBlinkCursor=NO;
        [self deleteCursor];
        
        
        if (self.type==GraphingCalculatorTypeDefault) {
            if ([[self operationsWhichNeedArgumentBefore] containsObject:[character substringToIndex:1]]) {//uses Ans
                if ([self newExpression]) {
                    character = [@"Ans" stringByAppendingString:character];
                }
            }
            if (([self stringFits:[self.display1.text stringByAppendingString:character]]) && (lastLineOfDisplayWithNewEquation<=1)) {
                self.display1.text = [self.display1.text stringByAppendingString:character];
                lastLineOfDisplayWithNewEquation=1;
            } else if (([self stringFits:[self.display2.text stringByAppendingString:character]]) && (lastLineOfDisplayWithNewEquation<=2)) {
                self.display2.text = [self.display2.text stringByAppendingString:character];
                lastLineOfDisplayWithNewEquation=2;
            } else if (([self stringFits:[self.display3.text stringByAppendingString:character]]) && (lastLineOfDisplayWithNewEquation<=3)) {
                self.display3.text = [self.display3.text stringByAppendingString:character];
                lastLineOfDisplayWithNewEquation=3;
            } else if (([self stringFits:[self.display4.text stringByAppendingString:character]]) && (lastLineOfDisplayWithNewEquation<=4)) {
                self.display4.text = [self.display4.text stringByAppendingString:character];
                lastLineOfDisplayWithNewEquation=4;
            } else if (([self stringFits:[self.display5.text stringByAppendingString:character]]) && (lastLineOfDisplayWithNewEquation<=5)) {
                self.display5.text = [self.display5.text stringByAppendingString:character];
                lastLineOfDisplayWithNewEquation=5;
            } else {
                if (firstLineOfDisplayWithNewEquation!=2) {
                    self.displayHidden = [self.displayHidden stringByAppendingString:self.display1.text];
                }
                self.display1.text = self.display2.text;
                self.display2.text = self.display3.text;
                self.display3.text = self.display4.text;
                self.display4.text = self.display5.text;
                self.display5.text = character;
                firstLineOfDisplayWithNewEquation--;
                lastLineOfDisplayWithNewEquation=5;
            }
            //totalDisplay = [totalDisplay stringByAppendingString:character];
        } else if (self.type==GraphingCalculatorTypeYEquals) {
            if (![character isEqual:@"|"]) {
                if ([self newExpression]) {
                    character = [@"Y=" stringByAppendingString:character];
                }
            }
            switch (self.lastLineOfDisplayWithNewEquation) {
                case 1:
                    self.display1.text = [self.display1.text stringByAppendingString:character];
                    break;
                    
                case 2:
                    self.display2.text = [self.display2.text stringByAppendingString:character];
                    break;
                    
                case 3:
                    self.display3.text = [self.display3.text stringByAppendingString:character];
                    break;
                    
                case 4:
                    self.display4.text = [self.display4.text stringByAppendingString:character];
                    break;
                    
                case 5:
                    self.display5.text = [self.display5.text stringByAppendingString:character];
                    break;
                    
                default:
                    self.display1.text = [self.display1.text stringByAppendingString:character];
                    break;
            }
        }
        
        
        
        NSString *firstLetter = [character substringToIndex:1];
        if (![firstLetter isEqualToString:@"="]) {
            if (![character isEqualToString:@"|"]) [self addToDisplayCharacter:@"|"];
            self.shouldBlinkCursor=YES;
            //[self blink];
        }/* else {
            totalDisplay=@"";
        }*/
    }
    
    
}

- (void)releaseOutlets {
    self.display1 = nil;
    self.display2 = nil;
    self.display3 = nil;
    self.display4 = nil;
    self.display5 = nil;
    self.answerKey=nil;
    //[self.firstButtonView release];
    //[self.secondButtonView release];
    //[self.thirdButtonView release];
    //[self.fourthButtonView release];
    self.buttonScrollView = nil;
}

@synthesize display1, display2, display3, display4, display5;

- (NSString *)display
{
    NSString *firstLine = [self.display1.text stringByReplacingOccurrencesOfString:@"Y=" withString:@""];
    NSString *secondLine = [self.display2.text stringByReplacingOccurrencesOfString:@"Y=" withString:@""];
    NSString *thirdLine = [self.display3.text stringByReplacingOccurrencesOfString:@"Y=" withString:@""];
    NSString *fourthLine = [self.display4.text stringByReplacingOccurrencesOfString:@"Y=" withString:@""];
    NSString *fifthLine = [self.display5.text stringByReplacingOccurrencesOfString:@"Y=" withString:@""];
    NSString *hiddenLine = self.displayHidden;
    NSString *theDisplay = nil;
    if (firstLineOfDisplayWithNewEquation<=1) {
        theDisplay = [[[[[hiddenLine stringByAppendingString:firstLine] stringByAppendingString:secondLine] stringByAppendingString:thirdLine] stringByAppendingString:fourthLine] stringByAppendingString:fifthLine];
    } else if (firstLineOfDisplayWithNewEquation==2) {
        theDisplay = [[[self.display2.text stringByAppendingString:self.display3.text] stringByAppendingString:fourthLine] stringByAppendingString:fifthLine];
    } else if (firstLineOfDisplayWithNewEquation==3) {
        theDisplay = [[self.display3.text stringByAppendingString:fourthLine] stringByAppendingString:fifthLine];
    } else if (firstLineOfDisplayWithNewEquation==4) {
        theDisplay = [self.display4.text stringByAppendingString:fifthLine];
    } else if (firstLineOfDisplayWithNewEquation==5) {
        theDisplay = self.display5.text;
    }
    return theDisplay;
}

- (CalculatorBrain *)brain{
    if (!brain)
    {
        brain = [[CalculatorBrain alloc] init];
        brain.delegate=(id <ProgramBrainDelegateProtocol>) self.delegate;
    }
    return brain;
}

- (IBAction)digitPressed:(UIButton *)sender
{
    NSString *digit = sender.titleLabel.text;
    [self addToDisplayCharacter:digit];
}

- (void)deleteCursor{
    self.display1.text = [self.display1.text stringByReplacingOccurrencesOfString:@"|" withString:@""];
    self.display2.text = [self.display2.text stringByReplacingOccurrencesOfString:@"|" withString:@""];
    self.display3.text = [self.display3.text stringByReplacingOccurrencesOfString:@"|" withString:@""];
    self.display4.text = [self.display4.text stringByReplacingOccurrencesOfString:@"|" withString:@""];
    self.display5.text = [self.display5.text stringByReplacingOccurrencesOfString:@"|" withString:@""];
}

- (NSString *)deleteLastCharacter//returns character deleted
{
    self.shouldBlinkCursor=NO;
    [self deleteCursor];
    NSString *deleted = nil;
    if (self.type==GraphingCalculatorTypeDefault) {
        if (![self.display5.text isEqualToString:@""] && self.firstLineOfDisplayWithNewEquation<=5) {
            deleted = [self.display5.text substringFromIndex:(self.display5.text.length-1)];
            self.display5.text = [self.display5.text substringToIndex:(self.display5.text.length-1)];
        } else if (![self.display4.text isEqualToString:@""] && self.firstLineOfDisplayWithNewEquation<=4) {
            deleted = [self.display4.text substringFromIndex:(self.display4.text.length-1)];
            self.display4.text = [self.display4.text substringToIndex:(self.display4.text.length-1)];
        } else if (![self.display3.text isEqualToString:@""] && self.firstLineOfDisplayWithNewEquation<=3) {
            deleted = [self.display3.text substringFromIndex:(self.display3.text.length-1)];
            self.display3.text = [self.display3.text substringToIndex:(self.display3.text.length-1)];
        } else if (![self.display2.text isEqualToString:@""] && self.firstLineOfDisplayWithNewEquation<=2) {
            deleted = [self.display2.text substringFromIndex:(self.display2.text.length-1)];
            self.display2.text = [self.display2.text substringToIndex:(self.display2.text.length-1)];
        } else if (![self.display1.text isEqualToString:@""] && self.firstLineOfDisplayWithNewEquation<=1) {
            deleted = [self.display1.text substringFromIndex:(self.display1.text.length-1)];
            self.display1.text = [self.display1.text substringToIndex:(self.display1.text.length-1)];
        }
    } else if (self.type==GraphingCalculatorTypeYEquals) {
        if (![self.display5.text isEqualToString:@""] && self.firstLineOfDisplayWithNewEquation==5) {
            deleted = [self.display5.text substringFromIndex:(self.display5.text.length-1)];
            self.display5.text = [self.display5.text substringToIndex:(self.display5.text.length-1)];
        } else if (![self.display4.text isEqualToString:@""] && self.firstLineOfDisplayWithNewEquation==4) {
            deleted = [self.display4.text substringFromIndex:(self.display4.text.length-1)];
            self.display4.text = [self.display4.text substringToIndex:(self.display4.text.length-1)];
        } else if (![self.display3.text isEqualToString:@""] && self.firstLineOfDisplayWithNewEquation==3) {
            deleted = [self.display3.text substringFromIndex:(self.display3.text.length-1)];
            self.display3.text = [self.display3.text substringToIndex:(self.display3.text.length-1)];
        } else if (![self.display2.text isEqualToString:@""] && self.firstLineOfDisplayWithNewEquation==2) {
            deleted = [self.display2.text substringFromIndex:(self.display2.text.length-1)];
            self.display2.text = [self.display2.text substringToIndex:(self.display2.text.length-1)];
        } else if (![self.display1.text isEqualToString:@""] && self.firstLineOfDisplayWithNewEquation==1) {
            deleted = [self.display1.text substringFromIndex:(self.display1.text.length-1)];
            self.display1.text = [self.display1.text substringToIndex:(self.display1.text.length-1)];
        }
    }
    
    [self addToDisplayCharacter:@"|"];
    self.shouldBlinkCursor=YES;
    return deleted;
}

@synthesize graphView=_graphView;

- (IBAction)operationPressed:(UIButton *)sender
{
    NSString *operation = sender.currentTitle;
    [self operationName:operation];
}

- (void)operationName:(NSString *)operation
{
    if ([operation isEqual:@"C"])
    {
        if (self.type==GraphingCalculatorTypeDefault) {
            //if (self.firstOperationLayoutShowing) {//C
            if ([self newExpression]) {//clear all
                [self.display1 setText:@""];
                [self.display2 setText:@""];
                [self.display3 setText:@""];
                self.display4.text = @"";
                self.display5.text = @"";
                self.displayHidden = @"";
                firstLineOfDisplayWithNewEquation=1;
                lastLineOfDisplayWithNewEquation=1;
                self.brain.nestedParenthesis=0;
                [self addToDisplayCharacter:@"|"];
                self.shouldBlinkCursor=YES;
            } else {//clear lines working
                if (self.firstLineOfDisplayWithNewEquation<=1) {
                    [self.display1 setText:@""];
                    [self.display2 setText:@""];
                    [self.display3 setText:@""];
                    self.display4.text = @"";
                    self.display5.text = @"";
                    self.displayHidden = @"";
                    firstLineOfDisplayWithNewEquation=1;
                    lastLineOfDisplayWithNewEquation=1;
                    self.brain.nestedParenthesis=0;
                    [self addToDisplayCharacter:@"|"];
                    [self addToDisplayCharacter:@"|"]; self.shouldBlinkCursor=YES;
                } else if (self.firstLineOfDisplayWithNewEquation==2) {
                    self.display2.text = @"";
                    self.display3.text = @"";
                    self.display4.text = @"";
                    self.display5.text = @"";
                    self.brain.nestedParenthesis=0;
                    lastLineOfDisplayWithNewEquation=2;
                    [self addToDisplayCharacter:@"|"]; self.shouldBlinkCursor=YES;
                    self.displayHidden=@"";
                } else if (self.firstLineOfDisplayWithNewEquation==3) {
                    self.display3.text = @"";
                    self.display4.text = @"";
                    self.display5.text = @"";
                    self.brain.nestedParenthesis=0;
                    lastLineOfDisplayWithNewEquation=3;
                    [self addToDisplayCharacter:@"|"]; self.shouldBlinkCursor=YES;
                    self.displayHidden=@"";
                } else if (self.firstLineOfDisplayWithNewEquation==4) {
                    self.display4.text = @"";
                    self.display5.text = @"";
                    self.brain.nestedParenthesis=0;
                    lastLineOfDisplayWithNewEquation=4;
                    [self addToDisplayCharacter:@"|"]; self.shouldBlinkCursor=YES;
                    self.displayHidden=@"";
                } else if (self.firstLineOfDisplayWithNewEquation==5) {
                    self.display5.text = @"";
                    self.brain.nestedParenthesis=0;
                    lastLineOfDisplayWithNewEquation=5;
                    [self addToDisplayCharacter:@"|"]; self.shouldBlinkCursor=YES;
                    self.displayHidden=@"";
                }
            }
        } else if (self.type==GraphingCalculatorTypeYEquals) {
            BOOL parametric = [self.delegate valueForSettingTitle:@"Parametric"];
            BOOL polar = [self.delegate valueForSettingTitle:@"Polar"];
            if (![self newExpression]) {
                self.displayHidden=@"";
                switch (self.firstLineOfDisplayWithNewEquation) {
                    case 1:
                        if (parametric)self.display1.text=@"X=";
                        else if (polar)self.display1.text=@"r=";
                        else self.display1.text=@"Y=";
                        break;
                        
                    case 2:
                        if (polar)self.display2.text = @"r=";
                        else self.display2.text=@"Y=";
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
                        self.display1.text=@"Y=";
                        self.display2.text=@"Y=";
                        self.display3.text=@"Y=";
                        self.display4.text=@"Y=";
                        self.display5.text=@"Y=";
                        break;
                }
            } else {
                self.display1.text=@"Y=";
                self.display2.text=@"Y=";
                self.display3.text=@"Y=";
                self.display4.text=@"Y=";
                self.display5.text=@"Y=";
                self.displayHidden=@"";
                firstLineOfDisplayWithNewEquation=1;
                lastLineOfDisplayWithNewEquation=1;
                self.brain.nestedParenthesis=0;
                [self addToDisplayCharacter:@"|"];
                self.shouldBlinkCursor=YES;
            }
            lastLineOfDisplayWithNewEquation=firstLineOfDisplayWithNewEquation;
        }
    } else if ([operation isEqualToString:@"="]) {//=
        if ([self newExpression]) {
            [self addToDisplayCharacter:@"Ans"];
        }
        self.shouldBlinkCursor=NO;
        [self deleteCursor];
        NSString *toCalculate = self.display;
        
        if ([self.delegate supportsBlocks]) {
            [spinner startAnimating];
            dispatch_queue_t calculateQueue = dispatch_queue_create("Calculate on Graphing Calculator", NULL);//create queue
            dispatch_async(calculateQueue, ^{
                double answer = [self.brain computeExpression:toCalculate];//may take a while, send to other queue (allow other interface to work)
                NSString *answerString = nil;
                double compare = NIL_VALUE;
                double otherCompare = [[[self.delegate hiddenConstants] objectForKey:@"calculator"] doubleValue];
                double reallyOther = [[NSString stringWithFormat:@"%g", compare] doubleValue];
                int decimals = [self.delegate valueForSettingTitle:@"Decimal Place Value"];
                if (!((answer<pow(10, -1*decimals))&&(answer>-1*pow(10, -1*decimals))) && !((answer>pow(10,decimals))||(-1*answer<-1*pow(10, decimals)))) answer = [ProgramBrain round:answer toDecimals:decimals];
                if ((answer!=compare)&&(answer!=otherCompare)&&(answer!=reallyOther)) {
                    if (answer==42) {
                        [self.delegate playGoodSound];
                    }
                    answerString = [NSString stringWithFormat:@"%g", answer];
                } else {
                    answerString=@"Invalid";
                    //sound
                    [self.delegate playSound];
                }
                
                dispatch_async(dispatch_get_main_queue(), ^{//update UI in main thread
                    if (self.type==GraphingCalculatorTypeDefault) {
                        BOOL hasNotChanged = NO;
                        NSString *mayBeChanged = self.display;
                        hasNotChanged = [mayBeChanged isEqualToString:toCalculate];
                        if (hasNotChanged) {//if user hasn't changed equation
                            
                            [self addToDisplayCharacter:[@"=" stringByAppendingString:answerString]];//adds "=<#answer#>"
                            if ([self.display1.text isEqualToString:@""]) {
                                firstLineOfDisplayWithNewEquation=1;
                                lastLineOfDisplayWithNewEquation=1;
                            } else if ([self.display2.text isEqualToString:@""]) {
                                firstLineOfDisplayWithNewEquation=2;
                                lastLineOfDisplayWithNewEquation=2;
                            } else if ([self.display3.text isEqualToString:@""]) {
                                firstLineOfDisplayWithNewEquation=3;
                                lastLineOfDisplayWithNewEquation=3;
                            } else if ([self.display4.text isEqualToString:@""]) {
                                firstLineOfDisplayWithNewEquation=4;
                                lastLineOfDisplayWithNewEquation=4;
                            } else if ([self.display5.text isEqualToString:@""]) {
                                firstLineOfDisplayWithNewEquation=5;
                                lastLineOfDisplayWithNewEquation=5;
                            } else {
                                firstLineOfDisplayWithNewEquation=5;
                                lastLineOfDisplayWithNewEquation=5;
                                self.display1.text = self.display2.text;
                                self.display2.text = self.display3.text;
                                self.display3.text = self.display4.text;
                                self.display4.text = self.display5.text;
                                self.display5.text = @"";
                            }
                            self.displayHidden=@"";
                            [self addToDisplayCharacter:@"|"]; self.shouldBlinkCursor=YES;
                            [ProgramBrain analyzeVariableSetter:[NSString stringWithFormat:@"%g→Ans", answer] delegate:self.delegate];
                        }
                        [self sendMessage:[NSArray arrayWithObject:@"AllProcessesComplete"]];
                    
                    } else if (self.type == GraphingCalculatorTypeYEquals) {
                        BOOL hasNotChanged = NO;
                        NSString *mayBeChanged = self.display;
                        hasNotChanged = [mayBeChanged isEqualToString:toCalculate];
                        if (hasNotChanged) {
                            //[self.brain.functions replaceObjectAtIndex:(firstLineOfDisplayWithNewEquation-1) withObject:[toCalculate stringByReplacingOccurrencesOfString:@"Y=" withString:@""]];
                        }
                        firstLineOfDisplayWithNewEquation++;
                        lastLineOfDisplayWithNewEquation++;
                        [self addToDisplayCharacter:@"|"]; self.shouldBlinkCursor=YES;
                    }
                    [spinner stopAnimating];//stop spinning
                });
            });
            dispatch_release(calculateQueue);
        } else {//old phones
            double answer = [self.brain computeExpression:self.display];
            NSString *answerString = [NSString stringWithFormat:@"%g", [ProgramBrain round:answer toDecimals:[self.delegate valueForSettingTitle:@"Decimal Place Value"]]];
            if (answer==NIL_VALUE) answerString = @"Invalid";
            [self sendMessage:[NSArray arrayWithObject:@"AllProcessesComplete"]];
            [self addToDisplayCharacter:[@"=" stringByAppendingString:answerString]];//adds "=<#answer#>"
            if ([self.display1.text isEqualToString:@""]) {
                firstLineOfDisplayWithNewEquation=1;
                lastLineOfDisplayWithNewEquation=1;
            } else if ([self.display2.text isEqualToString:@""]) {
                firstLineOfDisplayWithNewEquation=2;
                lastLineOfDisplayWithNewEquation=2;
            } else if ([self.display3.text isEqualToString:@""]) {
                firstLineOfDisplayWithNewEquation=3;
                lastLineOfDisplayWithNewEquation=3;
            } else if ([self.display4.text isEqualToString:@""]) {
                firstLineOfDisplayWithNewEquation=4;
                lastLineOfDisplayWithNewEquation=4;
            } else if ([self.display5.text isEqualToString:@""]) {
                firstLineOfDisplayWithNewEquation=5;
                lastLineOfDisplayWithNewEquation=5;
            } else {
                firstLineOfDisplayWithNewEquation=5;
                lastLineOfDisplayWithNewEquation=5;
                self.display1.text = self.display2.text;
                self.display2.text = self.display3.text;
                self.display3.text = self.display4.text;
                self.display4.text = self.display5.text;
                self.display5.text = @"";
            }
            self.displayHidden=@"";
            [self addToDisplayCharacter:@"|"]; self.shouldBlinkCursor=YES;
            [ProgramBrain analyzeVariableSetter:[NSString stringWithFormat:@"%g→Ans", answer] delegate:_delegate];
        }
    } else if ([operation isEqual:@"⬅"]) {
        [self.brain deleteCharacter:[self deleteLastCharacter]];
    } else if ([[CalculatorButtonsView operationsWithParenthesisValue] containsObject:operation]) {
        [self addToDisplayCharacter:[operation stringByAppendingString:@"("]];
        self.brain.nestedParenthesis++;
    } else {
        if ([operation isEqualToString:@")"]) {
            [self addToDisplayCharacter:@")"];
            self.brain.nestedParenthesis--;
        } else if ([operation isEqualToString:@"("]) {
            [self addToDisplayCharacter:@"("];
            self.brain.nestedParenthesis++;
        } else {
            [self addToDisplayCharacter:operation];
        }
    }
}

- (void)dealloc
{
    [self releaseOutlets];
    /*[brain release];
    [operationProgressBar release];
    [explanationLabel release];
    [super dealloc];*/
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
     self.lastLineOfDisplayWithNewEquation=1;
     //totalDisplay=@"";
     self.display1.text = @"";
     self.display2.text = @"";
     self.display3.text = @"";
     self.display4.text = @"";
     self.display5.text = @"";
     if (UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPad) defaultDisplayColor = [UIColor whiteColor];
     else defaultDisplayColor = [UIColor blackColor];
     self.displayHidden = @"";
     self.explanationLabel.text=@"";
     self.graphView.hidden=YES;
     self.graphView.delegate=(CalculatorBrain <GraphEquationsDelegate> *)self.brain;
     self.firstLineOfDisplayWithNewEquation=1;
     self.shouldBlinkCursor=YES;
     self.firstOperationLayoutShowing=YES;
     [super viewDidLoad];
 }
 

- (void)viewDidUnload
{
    [self releaseOutlets];
    [self setOperationProgressBar:nil];
    [self setExplanationLabel:nil];
    [self setButtonsAboveGraph:nil];
    [self setTableViewDisplay:nil];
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
        CGRect newRect = CGRectMake(5, 5, screen.size.height-10, screen.size.width-30);
        self.displayView.frame=newRect;
    }
    if (UI_USER_INTERFACE_IDIOM()==UIUserInterfaceIdiomPhone) {
        self.graphView.bounds=self.displayView.bounds;
    }
    
    [self.graphView setNeedsDisplay];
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
        return [NSString stringWithFormat:@"%g", [ProgramBrain round:value toDecimals:[self.delegate valueForSettingTitle:@"Round Decimal Place"]]];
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
