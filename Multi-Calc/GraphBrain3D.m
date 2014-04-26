//
//  GraphBrain3D.m
//  Multi-Calc
//
//  Created by Lee Danilek on 9/12/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "GraphBrain3D.h"
#import "Equation.h"

//#define CUBE 0

#ifdef CUBE
const Vertex Vertices[] = {
    {{1, -1, 1}, {1, 0, 0, 1}},
    {{1, 1, 1}, {1, 0, 0, 1}},
    {{-1, 1, 1}, {1, 1, 1, 1}},
    {{-1, -1, 1}, {0, 1, 0, 1}},
    {{1, -1, -1}, {1, 0, 0, 1}},
    {{1, 1, -1}, {1, 0, 0, 1}},
    {{-1, 1, -1}, {0, 1, 0, 1}},
    {{-1, -1, -1}, {0, 1, 0, 1}}
};

const GLuint Indices[] = {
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

#endif

@implementation GraphBrain3D

#ifndef CUBE

+ (Equation3D *)testEquation {
    Equation3D *equation = [[Equation3D alloc] initWithFunction:@"sqrt(x^2)+sqrt(y^2)"];
    equation.color=[UIColor blueColor];
    return equation;
}

+ (Equation3D *)otherTestEquation {
    Equation3D *other = [[Equation3D alloc] initWithFunction:@"x^2+sin(y)^2"];
    other.color=[UIColor redColor];
    return other;
}

- (NSArray *)equations {
    return @[[self.class otherTestEquation], [self.class testEquation]];
}

#define AXISVERTEXCOUNT 12
#define AXISTRIANGLECOUNT 6

- (unsigned int)vertexCount {
    double width = self.xMax-self.xMin;
    double height = self.yMax-self.yMin;
    width/=self.xIncrement;
    height/=self.yIncrement;
    unsigned int vertices = (width+1)*(height+1);
    unsigned int verticesForEachEquation = vertices*(unsigned int)[self equations].count;
    unsigned int includingAxis = verticesForEachEquation+AXISVERTEXCOUNT;
    return includingAxis;
}

- (unsigned int)indexCount {
    unsigned int row = [self yIndicesCount];
    unsigned int column = [self xIndicesCount];
    unsigned int area = ((row-1)*(column-1))*3*2;
    unsigned int perEquation = area*(unsigned int)[self equations].count;
    return perEquation+(AXISTRIANGLECOUNT*3);
}

- (double)xMin {
    if (!_xMin) {
        _xMin=-5;
    }
    return _xMin;
}

- (double)xMax {
    if (!_xMax) {
        _xMax=5;
    }
    return _xMax;
}

- (double)yMin {
    if (!_yMin) {
        _yMin=-5;
    }
    return _yMin;
}

- (double)yMax {
    if (!_yMax) {
        _yMax=5;
    }
    return _yMax;
}

- (double)xIncrement {
    if (!_xIncrement) {
        _xIncrement=.1;
    }
    return _xIncrement;
}

- (double)yIncrement {
    if (!_yIncrement) {
        _yIncrement=.1;
    }
    return _yIncrement;
}

- (unsigned int)xIndicesCount {
    unsigned int distance = (self.xMax-self.xMin)/self.xIncrement;
    return distance+1;
}

- (unsigned int)yIndicesCount {
    unsigned int distance = (self.yMax-self.yMin)/self.yIncrement;
    return distance+1;
}

- (GLuint *)indices {
    
    unsigned int indexCount = [self indexCount];
    
    GLuint *pointerToFirstIndex = malloc(sizeof(*pointerToFirstIndex) * indexCount);
    
    __block GLuint *pointerToCurrentIndex = pointerToFirstIndex;
    
    __block unsigned int indicesAdded=0;
    
    void(^nextIndex)(GLuint) = ^(GLuint index) {
        *pointerToCurrentIndex = index;
        pointerToCurrentIndex++;
        indicesAdded++;
    };
    
    unsigned int columnCount = [self xIndicesCount];
    unsigned int rowCount = [self yIndicesCount];
    
    __block unsigned int bottomLeftVertexIndex = 0;
    
    for (Equation3D *equation in [self equations]) {
        NSLog(@"Equation: %@", equation);
        for (unsigned int y=1; y<rowCount; y++) {
            for (unsigned int x=1; x<columnCount; x++) {
                
                GLuint indexOfBottomLeft = bottomLeftVertexIndex;
                GLuint indexOfBottomRight = bottomLeftVertexIndex+1;
                GLuint indexOfTopRight = bottomLeftVertexIndex+1+columnCount;
                GLuint indexOfTopLeft = bottomLeftVertexIndex+columnCount;
                
                nextIndex(indexOfBottomLeft);
                nextIndex(indexOfBottomRight);
                nextIndex(indexOfTopRight);
                
                nextIndex(indexOfBottomLeft);
                nextIndex(indexOfTopRight);
                nextIndex(indexOfTopLeft);
                
                bottomLeftVertexIndex++;
            }
            bottomLeftVertexIndex++;
        }
        bottomLeftVertexIndex+=columnCount;
    }
    
    for (int n=1; n<=3; n++) {
        //first triangle
        nextIndex(bottomLeftVertexIndex);
        nextIndex(bottomLeftVertexIndex+1);
        nextIndex(bottomLeftVertexIndex+2);
        //second triangle
        nextIndex(bottomLeftVertexIndex+3);
        nextIndex(bottomLeftVertexIndex);
        nextIndex(bottomLeftVertexIndex+2);
        //next axis
        bottomLeftVertexIndex+=4;
    }
    
    return pointerToFirstIndex;
}

static Vertex axisVertex(double red, double green, double blue) {
    Vertex vertex;
    vertex.color[0]=red;
    vertex.color[1]=green;
    vertex.color[2]=blue;
    vertex.color[3]=1;
    return vertex;//yellow
}

- (Vertex) xAxisVertexY:(double) y negativeX: (BOOL) negativeX {
    Vertex vertex = axisVertex(1,0,0);
    if (negativeX) {
        vertex.position[0]=self.xMin;
    } else {
        vertex.position[0]=self.xMax;
    }
    vertex.position[1]=y;
    vertex.position[2]=0;
    return vertex;
}

- (Vertex)yAxisVertexX:(double)x negativeY:(BOOL)negativeY {
    Vertex vertex=axisVertex(0,1,0);
    if (negativeY) {
        vertex.position[1]=self.yMin;
    } else {
        vertex.position[1]=self.yMax;
    }
    vertex.position[0]=x;
    vertex.position[2]=0;
    return vertex;
}

- (Vertex)zAxisVertexX:(double) x negativeZ:(BOOL)negativeZ {
    Vertex vertex=axisVertex(0,0,1);
    if (negativeZ) {
        vertex.position[2]=-100;
    } else {
        vertex.position[2]=100;
    }
    vertex.position[0]=x;
    vertex.position[1]=0;
    return vertex;
}

- (Vertex *)vertices {
    unsigned int vertexCount = [self vertexCount];
    
    Vertex *pointerToFirstVertex = malloc(sizeof(*pointerToFirstVertex) * vertexCount);
    
    __block Vertex *pointerToCurrentVertex = pointerToFirstVertex;
    
    void(^nextVertex)(Vertex) = ^(Vertex newVertex) {
        *pointerToCurrentVertex=newVertex;
        pointerToCurrentVertex++;
    };
    
    for (Equation3D *equation in [self equations]) {
        CGFloat red;
        CGFloat blue;
        CGFloat green;
        CGFloat alpha;
        [equation.color getRed:&red green:&green blue:&blue alpha:&alpha];
        Function2Inputs function = equation.function2Inputs;
        for (double y=self.yMin; y<=self.yMax; y+=self.yIncrement) {
            for (double x = self.xMin; x<=self.xMax; x+=self.xIncrement) {
                
                Vertex vertex;
                
                vertex.color[0]=red;
                vertex.color[1]=green;
                vertex.color[2]=blue;
                vertex.color[3]=alpha;
                
                vertex.position[0]=x;
                vertex.position[1]=y;
                double z = function(x,y);
                vertex.position[2]=z;
                
                nextVertex(vertex);
            }
        }
    }
    
    //now axes
    //x axis
    nextVertex([self xAxisVertexY:.1 negativeX:NO]);
    nextVertex([self xAxisVertexY:-.1 negativeX:NO]);
    nextVertex([self xAxisVertexY:.1 negativeX:YES]);
    nextVertex([self xAxisVertexY:-.1 negativeX:YES]);
    
    nextVertex([self yAxisVertexX:.1 negativeY:NO]);
    nextVertex([self yAxisVertexX:-.1 negativeY:NO]);
    nextVertex([self yAxisVertexX:.1 negativeY:YES]);
    nextVertex([self yAxisVertexX:-.1 negativeY:YES]);
    
    nextVertex([self zAxisVertexX:.1 negativeZ:NO]);
    nextVertex([self zAxisVertexX:-.1 negativeZ:NO]);
    nextVertex([self zAxisVertexX:.1 negativeZ:YES]);
    nextVertex([self zAxisVertexX:-.1 negativeZ:YES]);
    
    
    return pointerToFirstVertex;
}


#else
- (unsigned int)vertexCount {
    return sizeof(Vertices)/sizeof(Vertices[0]);
}

- (unsigned int)indexCount {
    return sizeof(Indices)/sizeof(Indices[0]);
}

- (GLuint *)indices {
    return (GLuint *)Indices;
}

- (Vertex *)vertices {
    return (Vertex *)Vertices;
}
#endif

@end
