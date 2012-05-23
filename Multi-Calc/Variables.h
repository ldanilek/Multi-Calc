//
//  Variables.h
//  Multi-Calc
//
//  Created by Lee Danilek on 4/7/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "MultiCalcProtocol.h"
#import "NSNumber+ExpressionNumber.h"

@interface Variables : NSObject

+ (NSDictionary *)hiddenConstants;//same as constants
+ (NSDictionary *)constants;//dictionary key constantname value nsnumber double
+ (NSDictionary *)variables;//dictionary key variablename value string numbervalue
+ (NumberValue *)variable:(NSString *)variable;
+ (void)setVariable:(NSString *)variable toValue:(NumberValue *)newMemoryValue;
+ (void)messUpVariables;
+ (void)setPassword;
+ (void)setStarterVariables;
+ (NSArray *)password;
+ (void)deleteVariable:(NSString *)variable;
+ (id)valueForStoredVariable:(NSDictionary *)storedVariable;
+ (NSDictionary *)storageForValue:(id)value;

@end
