//
//  GraphBrain3D.h
//  Multi-Calc
//
//  Created by Lee Danilek on 9/12/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>

typedef struct {
    float Position[3];
    float Color[4];
} Vertex;

@interface GraphBrain3D : NSObject

- (GLubyte *)indices;
- (Vertex *)vertices;
- (unsigned int)indexCount;
- (unsigned int)vertexCount;

@end
