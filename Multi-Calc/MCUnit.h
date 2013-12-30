//
//  MCUnit.h
//  Multi-Calc
//
//  Created by Lee Danilek on 6/29/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>

#import "MCSubUnit.h"

@interface MCUnit : NSObject <NSCoding, NSCopying>

@property NSSet *numerator;
@property NSSet *denominator;
- (NSString *)display;

- (id)initWithNumerator:(NSSet *)numerator denominator:(NSSet *)denominator;

@end
