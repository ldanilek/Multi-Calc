//
//  GraphBrain3D.m
//  Multi-Calc
//
//  Created by Lee Danilek on 9/12/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "GraphBrain3D.h"
#import "Equation.h"

const Vertex Vertices[] = {
    {{1, -1, 0}, {1, 0, 0, 1}},
    {{1, 1, 0}, {.8, 0.2, 0.5, 1}},
    {{-1, 1, 0}, {0, 1, 0, 1}},
    {{-1, -1, 0}, {0, 1, 1, 1}},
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

- (NSArray *)equations {
    return @[[[Equation3D alloc] initWithFunction:@"x^2+y^2"]];
}
/*
- (unsigned int)vertexCount {
    double width = self.xMax-self.xMin;
    double height = self.yMax-self.yMin;
    width/=self.xIncrement;
    height/=self.yIncrement;
    unsigned int vertices = (width+1)*(height+1);
    unsigned int verticesForEachEquation = vertices*(unsigned int)[self equations].count;
    return verticesForEachEquation;
}

- (unsigned int)indexCount {
    double width = self.xMax-self.xMin;
    double height = self.yMax-self.yMin;
    width/=self.xIncrement;
    height/=self.yIncrement;
    unsigned int area = width*height;
    unsigned int triangles = area*2;
    unsigned int indices = triangles*3;
    return indices;
}*/

- (double)xMin {
    if (!_xMin) {
        _xMin=-10;
    }
    return _xMin;
}

- (double)xMax {
    if (!_xMax) {
        _xMax=10;
    }
    return _xMax;
}

- (double)yMin {
    if (!_yMin) {
        _yMin=-10;
    }
    return _yMin;
}

- (double)yMax {
    if (!_yMax) {
        _yMax=10;
    }
    return _yMax;
}

- (double)xIncrement {
    if (!_xIncrement) {
        _xIncrement=.5;
    }
    return _xIncrement;
}

- (double)yIncrement {
    if (!_yIncrement) {
        _yIncrement=.5;
    }
    return _yIncrement;
}
/*
- (GLubyte *)indices {
    
    unsigned int indexCount = [self indexCount];
    
    GLubyte *pointerToFirstIndex = malloc(sizeof(*pointerToFirstIndex) * indexCount);
    
    GLubyte *pointerToCurrentIndex = pointerToFirstIndex;
    
    for (Equation3D *equation in [self equations]) {
        for (double x=self.xMin; x<=self.xMax; x+=self.xIncrement) {
            for (double y=self.yMin; y<=self.yMax; y+=self.yIncrement) {
                
                GLubyte index;
                
                pointerToCurrentIndex++;
            }
        }
    }
    
    return pointerToFirstIndex;
}

- (Vertex *)vertices {
    unsigned int vertexCount = [self vertexCount];
    
    Vertex *pointerToFirstVertex = malloc(sizeof(*pointerToFirstVertex) * vertexCount);
    
    Vertex *pointerToCurrentVertex = pointerToFirstVertex;
    
    for (Equation3D *equation in [self equations]) {
        Function2Inputs function = equation.function2Inputs;
        for (double x=self.xMin; x<=self.xMax; x+=self.xIncrement) {
            for (double y = self.yMin; y<=self.yMax; y+=self.yIncrement) {
                
                Vertex vertex;
                CGFloat red;
                CGFloat blue;
                CGFloat green;
                CGFloat alpha;
                [equation.color getRed:&red green:&green blue:&blue alpha:&alpha];
                vertex.color[0]=red;
                vertex.color[1]=green;
                vertex.color[2]=blue;
                vertex.color[3]=alpha;
                
                vertex.position[0]=x;
                vertex.position[1]=y;
                double z = function(x,y);
                vertex.position[2]=z;
                
                *pointerToCurrentVertex = vertex;
                
                pointerToCurrentVertex++;
            }
        }
    }
    
    return pointerToFirstVertex;
}
*/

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
