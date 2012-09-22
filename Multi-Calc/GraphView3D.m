//
//  GraphView3D.m
//  Multi-Calc
//
//  Created by Lee Danilek on 9/11/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "GraphView3D.h"
#import "CC3GLMatrix.h"
#import "GraphBrain3D.h"

@interface GraphView3D ()

@property (nonatomic, strong) CAEAGLLayer *eaglLayer;
@property (nonatomic, strong) EAGLContext *context;
@property (nonatomic) GLuint colorRenderBuffer;
@property (nonatomic) GLuint positionSlot;
@property (nonatomic) GLuint colorSlot;
@property (nonatomic) GLuint projectionUniform;
@property (nonatomic) GLuint rotationUniform;
@property (nonatomic) GLuint translationUniform;
@property (nonatomic) GLuint depthRenderBuffer;

@property (nonatomic, strong) CC3GLMatrix *translationMatrix;
@property (nonatomic, strong) CC3GLMatrix *rotationMatrix;

@property (nonatomic) double xVelocity;
@property (nonatomic) double yVelocity;

@end

@implementation GraphView3D

- (GraphBrain3D *)brain {
    if (!_brain) {
        _brain=[[GraphBrain3D alloc] init];
    }
    return _brain;
}

- (void)setupBuffers {
    glEnable(GL_DEPTH_TEST);
    
    GLuint frameBuffer;
    glGenFramebuffers(1, &frameBuffer);
    glBindFramebuffer(GL_FRAMEBUFFER, frameBuffer);
    
    glGenRenderbuffers(1, &_colorRenderBuffer);
    glBindRenderbuffer(GL_RENDERBUFFER, self.colorRenderBuffer);
    
    [self.context renderbufferStorage:GL_RENDERBUFFER fromDrawable:(CAEAGLLayer*)self.layer];
    
    GLint backingWidth;
    GLint backingHeight;
    
    glGetRenderbufferParameteriv(GL_RENDERBUFFER, GL_RENDERBUFFER_WIDTH, &backingWidth);
    glGetRenderbufferParameteriv(GL_RENDERBUFFER, GL_RENDERBUFFER_HEIGHT, &backingHeight);
    
    glFramebufferRenderbuffer(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_RENDERBUFFER, self.colorRenderBuffer);
    
    glGenRenderbuffers(1, &_depthRenderBuffer);
    glBindRenderbuffer(GL_RENDERBUFFER, self.depthRenderBuffer);
    glRenderbufferStorage(GL_RENDERBUFFER, GL_DEPTH_COMPONENT16, backingWidth, backingHeight);
    glFramebufferRenderbuffer(GL_FRAMEBUFFER, GL_DEPTH_ATTACHMENT, GL_RENDERBUFFER, self.depthRenderBuffer);
    
    glBindRenderbuffer(GL_RENDERBUFFER, self.colorRenderBuffer);//reset to color render buffer. Better way to do this? oh well, it works

}

- (void)rotate:(UIPanGestureRecognizer *)panGesture {
    CGPoint rotation = [panGesture translationInView:self];
    if (panGesture.state!=UIGestureRecognizerStateEnded) {
        self.yVelocity=rotation.x;
        self.xVelocity=rotation.y;
    }
    
    [panGesture setTranslation:CGPointZero inView:self];
}

- (void)rotateZ:(UIRotationGestureRecognizer *)rotation {
    CGFloat rotate = rotation.rotation*-.5;
    
    [self.rotationMatrix rotateBy:CC3VectorMake(0, 0, rotate)];
    
    [rotation setRotation:0];
}

- (void)setXVelocity:(double)xVelocity {
    _xVelocity=xVelocity;
}

- (void)setYVelocity:(double)yVelocity {
    _yVelocity=yVelocity;
}

- (void)move:(UIPanGestureRecognizer *)panGesture {
    CGPoint motion = [panGesture translationInView:self];
    [self.translationMatrix translateByX:.02*motion.x];
    [self.translationMatrix translateByY:-.02*motion.y];
    [panGesture setTranslation:CGPointZero inView:self];
}

- (void)zoom:(UIPinchGestureRecognizer *)pinch {
    [self.rotationMatrix scaleUniformlyBy:pinch.scale];
    pinch.scale=1;
}

- (void)stopUpdatingAutomatically {
    [NSObject cancelPreviousPerformRequestsWithTarget:self];
}

- (void)setupGestures {
    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(rotate:)];
    UIRotationGestureRecognizer *rotation = [[UIRotationGestureRecognizer alloc] initWithTarget:self action:@selector(rotateZ:)];
    UIPanGestureRecognizer *pan2Fingers = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(move:)];
    pan.maximumNumberOfTouches=1;
    pan2Fingers.minimumNumberOfTouches=2;
    
    UIPinchGestureRecognizer *pinch = [[UIPinchGestureRecognizer alloc] initWithTarget:self action:@selector(zoom:)];
    [self addGestureRecognizer:pinch];
    [self addGestureRecognizer:pan];
    [self addGestureRecognizer:pan2Fingers];
    [self addGestureRecognizer:rotation];
}

- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self setupLayer];
        [self setupContext];
        
        [self setupBuffers];
        
        [self compileShaders];
        [self loadData];
        
        [self render];
        
        [self setupGestures];
    }
    return self;
}

+ (Class)layerClass {
    return [CAEAGLLayer class];
}

- (void)setupVertexBufferObjects {
    Vertex *vertices = [self.brain vertices];
    
    GLuint vertexBuffer;
    glGenBuffers(1, &vertexBuffer);
    glBindBuffer(GL_ARRAY_BUFFER, vertexBuffer);
    glBufferData(GL_ARRAY_BUFFER, [self.brain vertexCount]*sizeof(*vertices), vertices, GL_STATIC_DRAW);
    
    GLuint *indices = [self.brain indices];
    
    GLuint indexBuffer;
    glGenBuffers(1, &indexBuffer);
    glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, indexBuffer);
    glBufferData(GL_ELEMENT_ARRAY_BUFFER, [self.brain indexCount]*sizeof(*indices), indices, GL_STATIC_DRAW);
}

- (void)setupLayer {
    self.eaglLayer = (CAEAGLLayer *)self.layer;
    self.eaglLayer.opaque=YES;//for performance
}

- (void)setupContext {
    EAGLRenderingAPI api = kEAGLRenderingAPIOpenGLES2;
    self.context=[[EAGLContext alloc] initWithAPI:api];
    if (!self.context) {
        NSLog(@"Failed to initialize OpenGLES 2.0 context");
        exit(1);
    }
    if (![EAGLContext setCurrentContext:self.context]) {
        NSLog(@"Failed to set current OpenGL context");
        exit(1);
    }
}

- (CC3GLMatrix *)translationMatrix {
    if (!_translationMatrix) {
        _translationMatrix=[CC3GLMatrix matrix];
        [_translationMatrix populateFromTranslation:CC3VectorMake(0, 0, -7)];
    }
    return _translationMatrix;
}

- (CC3GLMatrix *)rotationMatrix {
    if (!_rotationMatrix) {
        _rotationMatrix = [CC3GLMatrix matrix];
        [_rotationMatrix populateFromRotation:CC3VectorMake(0, 0, 0)];
    }
    return _rotationMatrix;
}

- (CC3GLMatrix *)projection {
    CC3GLMatrix *projection = [CC3GLMatrix matrix];
    float h = 4.0f * self.frame.size.height / self.frame.size.width;
    [projection populateFromFrustumLeft:-2 andRight:2 andBottom:-h/2 andTop:h/2 andNear:4 andFar:10];//need to change with gestures
    return projection;
}

- (void)loadData {
    [self setupVertexBufferObjects];
}

#define FRAMES_PER_SECOND 40.0

- (void)render {
    glClearColor(0.0, 0.0, 0.0, 1.0);
    glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
    glEnable(GL_DEPTH_TEST);
    
    glUniformMatrix4fv(self.projectionUniform, 1, 0, [self projection].glMatrix);
    
    glUniformMatrix4fv(self.translationUniform, 1, 0, self.translationMatrix.glMatrix);
    
    [self.rotationMatrix rotateBy:CC3VectorMake(self.xVelocity, self.yVelocity, 0)];
    self.xVelocity*=.9;
    self.yVelocity*=.9;
    glUniformMatrix4fv(self.rotationUniform, 1, 0, self.rotationMatrix.glMatrix);
    
    glViewport(0, 0, self.frame.size.width, self.frame.size.height);//part of uiview to use for rendering
    
    glVertexAttribPointer(self.positionSlot, 3, GL_FLOAT, GL_FALSE,
                          sizeof(Vertex), 0);//send vertex to position in glsl
    glVertexAttribPointer(self.colorSlot, 4, GL_FLOAT, GL_FALSE,
                          sizeof(Vertex), (GLvoid*) (sizeof(float) * 3));//send color to SourceColor in glsl
    
    int indexCount = [self.brain indexCount];
    
    glDrawElements(GL_TRIANGLES, (GLsizei)indexCount, GL_UNSIGNED_INT, 0);//call vertex shader on vertices and fragment shader on every pixel
    //glDrawElements(GL_TRIANGLES, sizeof(Indices)/sizeof(Indices[0]), GL_UNSIGNED_BYTE, 0);
    
    [self.context presentRenderbuffer:GL_RENDERBUFFER];
    
    [self performSelector:@selector(render) withObject:nil afterDelay:1/FRAMES_PER_SECOND];
}

- (GLuint)compileShader:(NSString*)shaderName withType:(GLenum)shaderType {
    
    // 1
    NSString* shaderPath = [[NSBundle mainBundle] pathForResource:shaderName
                                                           ofType:@"glsl"];
    NSError* error;
    NSString* shaderString = [NSString stringWithContentsOfFile:shaderPath
                                                       encoding:NSUTF8StringEncoding error:&error];
    if (!shaderString) {
        NSLog(@"Error loading shader: %@", error.localizedDescription);
        exit(1);//error in getting file
    }
    
    // 2
    GLuint shaderHandle = glCreateShader(shaderType);
    
    // 3
    const char * shaderStringUTF8 = [shaderString UTF8String];
    int shaderStringLength = [shaderString length];
    glShaderSource(shaderHandle, 1, &shaderStringUTF8, &shaderStringLength);
    
    // 4
    glCompileShader(shaderHandle);
    
    // 5
    GLint compileSuccess;
    glGetShaderiv(shaderHandle, GL_COMPILE_STATUS, &compileSuccess);
    if (compileSuccess == GL_FALSE) {
        GLchar messages[256];
        glGetShaderInfoLog(shaderHandle, sizeof(messages), 0, &messages[0]);
        NSString *messageString = [NSString stringWithUTF8String:messages];
        NSLog(@"%@", messageString);
        exit(1);//error in glsl code
    }
    return shaderHandle;
    
}

- (void)compileShaders {
    
    // 1
    GLuint vertexShader = [self compileShader:@"GraphVertexShader"
                                     withType:GL_VERTEX_SHADER];
    GLuint fragmentShader = [self compileShader:@"GraphFragmentShader"
                                       withType:GL_FRAGMENT_SHADER];
    
    // 2
    GLuint programHandle = glCreateProgram();
    glAttachShader(programHandle, vertexShader);
    glAttachShader(programHandle, fragmentShader);
    glLinkProgram(programHandle);
    
    // 3
    GLint linkSuccess;
    glGetProgramiv(programHandle, GL_LINK_STATUS, &linkSuccess);
    if (linkSuccess == GL_FALSE) {
        GLchar messages[256];
        glGetProgramInfoLog(programHandle, sizeof(messages), 0, &messages[0]);
        NSString *messageString = [NSString stringWithUTF8String:messages];
        NSLog(@"%@", messageString);
        exit(1);
    }
    
    // 4
    glUseProgram(programHandle);
    
    // 5
    self.positionSlot = glGetAttribLocation(programHandle, "Position");
    self.colorSlot = glGetAttribLocation(programHandle, "SourceColor");
    glEnableVertexAttribArray(_positionSlot);
    glEnableVertexAttribArray(_colorSlot);
    
    self.projectionUniform=glGetUniformLocation(programHandle, "Projection");
    self.rotationUniform=glGetUniformLocation(programHandle, "Rotation");
    self.translationUniform=glGetUniformLocation(programHandle, "Translation");
}

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect
{
    // Drawing code
}
*/

@end
