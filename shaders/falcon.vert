#version 430 core

#include "sky.glsl"
#include "bird.glsl"

layout(std430, binding = 10) readonly buffer Hunt { vec4 hunt[]; };

uniform float uTime;

void main() {
  uint f = birdIndex();
  if (skipBird(f)) {
    return;
  }

  float flap = sin(uTime * 7.0 + float(f) * 1.7);
  drawBird(hunt[3u * f].xyz, hunt[3u * f + 1u].xyz, vec3(0.16, 0.15, 0.17), flap);
}
