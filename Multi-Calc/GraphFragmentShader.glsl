varying lowp vec4 DestinationColor; // medp and highp if necessary low precision varying vector of color
 
void main(void) { // 2
    gl_FragColor = DestinationColor; // built in output variable
}