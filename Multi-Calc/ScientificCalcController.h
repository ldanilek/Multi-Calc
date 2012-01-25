//
//  ScientificCalcController.h
//  Calculator
//
//  Created by Lee Danilek on 9/9/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "ScientificBrain.h"
#import "BasicViewController.h"
#import "CalculatorMenu.h"
#import "ProgramBrain.h"
#import "CalculatorViewController.h"

@protocol saveMemory <NSObject>

- (void)setVariable:(NSString *)variable toValue:(double)value;
- (double)variable:(NSString *)variable;
- (void)dismissModalViewControllerAnimated:(BOOL)animated;
- (BOOL)supportsBlocks;
- (void)playSound;

@end

@interface ScientificCalcController : UIViewController 
{
    ScientificBrain *brain;
    NSSet *operationsWhichNeedArgumentBefore;
}
@property BOOL shouldBlinkCursor;

@property (retain) IBOutlet UIActivityIndicatorView *spinner;

@property BOOL isEdittingEquation;

@property (retain, readonly) ScientificBrain *brain;
@property (retain) id <saveMemory> delegate;
@property (retain) IBOutlet UILabel *display1;
@property (retain) IBOutlet UILabel *display2;
@property (retain, nonatomic) NSString *display;
- (IBAction)digitPressed:(UIButton *)sender;
- (IBAction)operationPressed:(UIButton *)sender;
- (IBAction)modePressed:(UIButton *)sender;
- (void)releaseOutlets;
- (void)addToDisplayCharacter:(NSString *)character;
- (void)blink;
- (void)displayAnswer:(double)answer;


- (void)deleteCursor;

@end