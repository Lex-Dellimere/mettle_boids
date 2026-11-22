#version 430 core
// One boid: a starling shape placed and turned by its velocity, wings flapping.
#include "common.glsl"
#include "sky.glsl"
uniform mat4 uView;
uniform mat4 uProj;
uniform float uSize;
uniform float uTime;
out vec3 vWorld;

void main() {
  uint id = uint(gl_InstanceID);
  vec3 p = posA[id].xyz;
  vec3 f; vec3 side; vec3 up;
  birdFrame(velA[id].xyz, f, side, up);
  // each bird flaps at its own phase and a slightly different rate
  float h = fract(sin(float(id) * 12.9898) * 43758.5453);
  float flap = sin(uTime * (11.0 + 4.0 * h) + h * 6.2831853);
  vWorld = p + birdCorner(gl_VertexID, f, side, up, flap) * uSize;
  gl_Position = uProj * uView * vec4(vWorld, 1.0);
}
