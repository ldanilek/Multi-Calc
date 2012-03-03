//
//  ConwayBrain.h
//  Multi-Calc
//
//  Created by Lee Danilek on 3/2/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface ConwayBrain : NSObject

- (id)initWithWidth:(unsigned int)width height:(unsigned int)height;
@property (nonatomic) unsigned int width;
@property (nonatomic) unsigned int height;
- (BOOL)displayAliveX:(int)x Y:(int)y;
- (BOOL)usedToBeAliveX:(int)x Y:(int)y;
- (void)update;

@end
