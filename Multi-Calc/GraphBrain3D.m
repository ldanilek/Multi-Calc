//
//  GraphBrain3D.m
//  Multi-Calc
//
//  Created by Lee Danilek on 9/12/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "GraphBrain3D.h"

const Vertex Vertices[] = {
    {{1, -1, 0}, {1, 0, 0, 1}},
    {{1, 1, 0}, {1, 0, 0, 1}},
    {{-1, 1, 0}, {0, 1, 0, 1}},
    {{-1, -1, 0}, {0, 1, 0, 1}},
    {{1, -1, -1}, {1, 0, 0, 1}},
    {{1, 1, -1}, {1, 0, 0, 1}},
    {{-1, 1, -1}, {0, 1, 0, 1}},
    {{-1, -1, -1}, {0, 1, 0, 1}}
};

const GLubyte Indices[] = {
    // Front
    0, 1, 2,
    2, 3, 0,
    // Back
    4, 6, 5,
    4, 7, 6,
    // Left
    2, 7, 3,
    7, 6, 2,
    // Right
    0, 4, 1,
    4, 1, 5,
    // Top
    6, 2, 1,
    1, 6, 5,
    // Bottom
    0, 3, 7,
    0, 7, 4
};

@implementation GraphBrain3D

- (unsigned int)vertexCount {
    return sizeof(Vertices)/sizeof(Vertices[0]);
}

- (unsigned int)indexCount {
    return sizeof(Indices)/sizeof(Indices[0]);
}

- (GLubyte *)indices {
    return (GLubyte *)Indices;
}

- (Vertex *)vertices {
    return (Vertex *)Vertices;
}

@end
