//
//  DistanceBrain.h
//  Programs
//
//  Created by Lee Danilek on 8/10/11.
//  Copyright 2011 __MyCompanyName__. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "ProgramBrain.h"

@interface DistanceBrain : ProgramBrain

@property NumberCoordinate *point1;
@property NumberCoordinate *point2;
@property NumberValue *d;

@end