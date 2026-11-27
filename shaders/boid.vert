#version 430 core

#include "sky.glsl"
#include "bird.glsl"

layout(std430, binding = 0) readonly buffer PosA { vec4 posA[]; };
layout(std430, binding = 1) readonly buffer VelA { vec4 velA[]; };
layout(std430, binding = 10) readonly buffer GeneA { uint geneA[]; };

uniform float uTime;

void main() {
  uint i = birdIndex();
  if (skipBird(i)) {
    return;
  }

  vec4 pos = posA[i];
  float fear = float(geneA[i] >> 24u) / 255.0;

  // slate flees late, amber flees early, faster is lighter
  vec3 late = vec3(0.30, 0.38, 0.50);
  vec3 early = vec3(0.86, 0.55, 0.22);
  vec3 base = mix(late, early, smoothstep(0.2, 0.9, fear)) * (0.6 + 0.55 * pos.w);

  float h = fract(sin(float(i) * 12.9898) * 43758.5453);
  float flap = sin(uTime * (11.0 + 4.0 * h) + h * 6.2831853);

  drawBird(pos.xyz, velA[i].xyz, base, flap);
}
