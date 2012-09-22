//
//  GraphView3D.h
//  Multi-Calc
//
//  Created by Lee Danilek on 9/11/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <OpenGLES/ES2/gl.h>
#import <OpenGLES/ES2/glext.h>
#import <GLKit/GLKit.h>
@class GraphBrain3D;

@interface GraphView3D : UIView

- (void)loadData;

@property (nonatomic, strong) GraphBrain3D *brain;

- (void)stopUpdatingAutomatically;

@end
