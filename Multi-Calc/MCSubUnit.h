//
//  MCSubUnit.h
//  Multi-Calc
//
//  Created by Lee Danilek on 6/29/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>

//like meters or kilograms

@interface MCSubUnit : NSObject <NSCopying, NSCoding>

@property (strong, nonatomic) NSString *fullname;
@property (strong, nonatomic, readonly) NSString *abbreviation;
@property (nonatomic) int power;

+ (MCSubUnit *)subunitWithName:(NSString *)fullname;

@end
