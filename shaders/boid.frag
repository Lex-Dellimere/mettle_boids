#version 430 core
#include "sky.glsl"
#include "shade.glsl"
in vec3 vWorld;
in vec3 vColor;
uniform vec3 uEye;
uniform float uFogDist;
out vec4 FragColor;
void main() { FragColor = vec4(shade(vColor, vWorld, uEye, uFogDist), 1.0); }
