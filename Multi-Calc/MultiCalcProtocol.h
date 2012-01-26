//
//  MultiCalcProtocol.h
//  Multi-Calc
//
//  Created by Lee Danilek on 1/25/12.
//  Copyright (c) 2012 Hanover High School. All rights reserved.
//

#import <Foundation/Foundation.h>

@protocol CalculatorAppDelegate;

@protocol MenuProtocol <NSObject>

@property (weak, nonatomic) id <CalculatorAppDelegate> delegate;
- (void)setStarterVariables;
- (void)resetAllSettings;
- (void)messUpStuff;
- (void)setVariable:(NSString *)variable toValue:(double)value;
- (double)valueForSettingTitle:(NSString *)settingTitle;


@end

@protocol ProgramBrainDelegateProtocol <NSObject>

- (void)setVariable:(NSString *)variable toValue:(double)value;
- (double)valueForSettingTitle:(NSString *)settingTitle;
- (double)variable:(NSString *)variable;
- (NSDictionary *)constants;
- (NSDictionary *)hiddenConstants;

@end

@protocol VariablesDelegateProtocol <NSObject>

- (double)variable:(NSString *)variable;
- (void)deleteVariable:(NSString *)variable;
@property (retain, nonatomic) NSDictionary *variables;
- (NSDictionary *)constants;
- (NSDictionary *)hiddenConstants;
- (NSArray *)password;

@end

@protocol VariablesProtocol <NSObject>

@property (weak) id <VariablesDelegateProtocol> delegate;

@end

@protocol BasicCalculatorDelegateProtocol <NSObject>

- (void)setVariable:(NSString *)variable toValue:(double)value;
- (double)variable:(NSString *)variable;
- (void)dismissModalViewControllerAnimated:(BOOL)animated;
- (BOOL)supportsBlocks;

@end


@protocol MultiCalcProtocol <NSObject>



@end

@protocol CalculatorViewControllerDelegate <NSObject>

- (void)sendMessage:(NSArray *)message;

@end

@protocol CalculatorAppDelegate <NSObject>

- (void)sendMessage:(NSString *)message;

@property (weak) UIViewController  <CalculatorViewControllerDelegate> *currentViewController;

- (void)helpViewController:(UIViewController *)controller;

@end
