//
//  GraphBrain3D.h
//  Multi-Calc
//
//  Created by Lee Danilek on 9/12/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>

typedef struct {
    float position[3];
    float color[4];
} Vertex;

@interface GraphBrain3D : NSObject

- (GLubyte *)indices;
- (Vertex *)vertices;
- (unsigned int)indexCount;
- (unsigned int)vertexCount;

@property (nonatomic) double xMin;
@property (nonatomic) double xMax;
@property (nonatomic) double yMin;
@property (nonatomic) double yMax;

@property (nonatomic) double xIncrement;
@property (nonatomic) double yIncrement;

@end
