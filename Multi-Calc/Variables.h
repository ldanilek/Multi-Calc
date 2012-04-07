//
//  Variables.h
//  Multi-Calc
//
//  Created by Lee Danilek on 4/7/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "MultiCalcProtocol.h"

@interface Variables : NSObject

+ (NSDictionary *)hiddenConstants;
+ (NSDictionary *)constants;
+ (NSDictionary *)variables;
+ (NumberValue)variable:(NSString *)variable;
+ (void)setVariable:(NSString *)variable toValue:(NumberValue)newMemoryValue;
+ (void)messUpVariables;
+ (void)setPassword;
+ (void)setStarterVariables;
+ (NSArray *)password;
+ (void)deleteVariable:(NSString *)variable;

@end
