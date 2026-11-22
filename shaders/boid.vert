#version 430 core
// One boid: a starling shape placed and turned by its velocity, wings
// flapping, coloured by the genes the falcons select on: slate blue for a
// boid that flees late, amber for one that flees early, lighter for faster.
// As the flock evolves, its colour shifts.
#include "common.glsl"
#include "sky.glsl"
uniform mat4 uView;
uniform mat4 uProj;
uniform float uSize;
uniform float uTime;
out vec3 vWorld;
out vec3 vColor;

void main() {
  uint id = uint(gl_InstanceID);
  vec3 p = posA[id].xyz;
  vec4 g = unpackUnorm4x8(geneA[id]);
  vec3 f; vec3 side; vec3 up;
  birdFrame(velA[id].xyz, f, side, up);
  float h = hashf(id);
  float flap = sin(uTime * (11.0 + 4.0 * h) + h * 6.2831853);
  vWorld = p + birdCorner(gl_VertexID, f, side, up, flap) * uSize;
  vec3 late = vec3(0.30, 0.38, 0.50);
  vec3 early = vec3(0.86, 0.55, 0.22);
  vColor = mix(late, early, smoothstep(0.2, 0.9, g.w)) * (0.6 + 0.55 * posA[id].w);
  gl_Position = uProj * uView * vec4(vWorld, 1.0);
}
