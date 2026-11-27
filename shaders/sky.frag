#version 430 core

#include "sky.glsl"

in vec4 vFar;
uniform vec3 uEye;
out vec4 FragColor;

void main() {
  vec3 dir = normalize(vFar.xyz / vFar.w - uEye);
  FragColor = vec4(skyColor(dir), 1.0);
}
