//
//  Graph3DViewController.h
//  Multi-Calc
//
//  Created by Lee Danilek on 9/17/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <GLKit/GLKit.h>
#import "GraphBrain3D.h"

@interface Graph3DViewController : GLKViewController//not used

@property (strong, nonatomic) GraphBrain3D *brain;

@end
