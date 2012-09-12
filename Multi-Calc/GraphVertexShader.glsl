attribute vec4 Position; // input vector with 4 components
attribute vec4 SourceColor; // input color with 4 components

varying vec4 DestinationColor; // output variable to fragment shader

uniform mat4 Projection;
uniform mat4 Translation;//for translation only
uniform mat4 Rotation;//for rotation

void main(void) { // main function
    DestinationColor = SourceColor; // just set to input
    vec4 rotatedPoint = Rotation * Position;
    vec4 translatedPoint = Translation * rotatedPoint;
    gl_Position = Projection * translatedPoint; // embedded output variable
}