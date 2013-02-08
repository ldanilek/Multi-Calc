//
//  ConwayBrain.h
//  Multi-Calc
//
//  Created by Lee Danilek on 3/2/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface ConwayBrain : NSObject

- (id)initWithWidth:(unsigned short)width height:(unsigned short)height;
@property (nonatomic) unsigned short width;
@property (nonatomic) unsigned short height;
- (BOOL)displayAliveX:(short)x Y:(short)y;
- (void)update;
@property (nonatomic) unsigned int generation;

@end
