#version 430 core
// The falcon is drawn solid, darker than the flock, after the sky.
out vec4 FragColor;
uniform vec3 uInk;
void main() { FragColor = vec4(uInk, 1.0); }
