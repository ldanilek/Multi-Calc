//
//  Graph3DViewController.m
//  Multi-Calc
//
//  Created by Lee Danilek on 9/17/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "Graph3DViewController.h"

@interface Graph3DViewController ()

@property (strong, nonatomic) EAGLContext *context;
@property (strong, nonatomic) GLKBaseEffect *effect;
@property (nonatomic) GLuint vertexBuffer;
@property (nonatomic) GLuint indexBuffer;
@property (nonatomic) GLKMatrix4 modelViewMatrix;

@end

@implementation Graph3DViewController

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        [self setupData];
        // Custom initialization
    }
    return self;
}

- (GLKBaseEffect *)effect {
    if (!_effect) {
        _effect=[[GLKBaseEffect alloc] init];
        float aspect = fabsf(self.view.bounds.size.width / self.view.bounds.size.height);
        GLKMatrix4 projectionMatrix = GLKMatrix4MakePerspective(GLKMathDegreesToRadians(65.0f), aspect, 4.0f, 10.0f);
        _effect.transform.projectionMatrix=projectionMatrix;
    }
    return _effect;
}

- (EAGLContext *)context {
    if (!_context) {
        _context=[[EAGLContext alloc] initWithAPI:kEAGLRenderingAPIOpenGLES2];
    }
    return _context;
}

- (void)loadView {
    GLKView *view = [[GLKView alloc] initWithFrame:[[UIScreen mainScreen] bounds] context:self.context];
    view.context=self.context;
    view.delegate=self;
    self.view=view;
}

- (void)setupGL {
    self.preferredFramesPerSecond=10;
    self.modelViewMatrix=GLKMatrix4MakeTranslation(0.0, 0.0, -6.0);
    
    [self setupData];
}

- (void)tearDownGL {
    glDeleteBuffers(1, &_indexBuffer);
    glDeleteBuffers(1, &_vertexBuffer);
}

- (void)setupData {
    Vertex *vertices = [self.brain vertices];
    
    /*if (self.indexBuffer) {
        glDeleteBuffers(1, &_indexBuffer);
    }
    
    if (self.vertexBuffer) {
        glDeleteBuffers(1, &_vertexBuffer);
    }*/
    
    GLuint vertexBuffer;
    glGenBuffers(1, &vertexBuffer);
    glBindBuffer(GL_ARRAY_BUFFER, vertexBuffer);
    glBufferData(GL_ARRAY_BUFFER, [self.brain vertexCount]*sizeof(*vertices), vertices, GL_STATIC_DRAW);
    
    self.vertexBuffer=vertexBuffer;
    
    GLuint *indices = [self.brain indices];
    
    GLuint indexBuffer;
    glGenBuffers(1, &indexBuffer);
    glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, indexBuffer);
    glBufferData(GL_ELEMENT_ARRAY_BUFFER, [self.brain indexCount]*sizeof(*indices), indices,
                 GL_STATIC_DRAW);
    
    self.indexBuffer = indexBuffer;
}

- (GraphBrain3D *)brain {
    if (!_brain) {
        _brain=[[GraphBrain3D alloc] init];
    }
    return _brain;
}

- (void)viewDidLoad
{
    self.vertexBuffer=0;
    self.indexBuffer=0;
    [self setupGL];
    [super viewDidLoad];
	// Do any additional setup after loading the view.
}

- (void)viewDidUnload
{
    [super viewDidUnload];
    // Release any retained subviews of the main view.
}

#pragma mark - GLKViewDelegate

- (void)glkView:(GLKView *)view drawInRect:(CGRect)rect {
    
    [EAGLContext setCurrentContext:self.context];
    
    glClearColor(0.0, 0.0, 0.0, 1.0);
    glClear(GL_COLOR_BUFFER_BIT);
    
    [self.effect prepareToDraw];
    
    glBindBuffer(GL_ARRAY_BUFFER, self.vertexBuffer);
    glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, self.indexBuffer);
    
    glEnableVertexAttribArray(GLKVertexAttribPosition);
    glVertexAttribPointer(GLKVertexAttribPosition, 3, GL_FLOAT, GL_FALSE, sizeof(Vertex), (const GLvoid *) 0);
    glEnableVertexAttribArray(GLKVertexAttribColor);
    glVertexAttribPointer(GLKVertexAttribColor, 4, GL_FLOAT, GL_FALSE, sizeof(Vertex), (const GLvoid *) (GLvoid*) (sizeof(float) * 3));
    
    glDrawElements(GL_TRIANGLES, (GLsizei)[self.brain indexCount], GL_UNSIGNED_INT, 0);
}

- (void)setupModelViewMatrix {
    self.effect.transform.modelviewMatrix=self.modelViewMatrix;
}

#pragma mark - GLKViewControllerDelegate

- (void)update {
    [self setupData];
    
    [self setupModelViewMatrix];
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
    return (interfaceOrientation == UIInterfaceOrientationPortrait);
}

@end
