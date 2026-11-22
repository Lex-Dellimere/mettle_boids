#version 430 core
// The falcon: the bird shape, bigger, read from the hunt buffer.
#include "common.glsl"
#include "sky.glsl"
uniform mat4 uView;
uniform mat4 uProj;
uniform float uSize;
uniform float uTime;
out vec3 vWorld;
void main() {
  vec3 f; vec3 side; vec3 up;
  birdFrame(hunt[1].xyz, f, side, up);
  float flap = sin(uTime * 7.0);
  // a falcon's wings are long and swept back
  int k = gl_VertexID;
  vec3 c;
  if (k == 0 || k == 3) { c = f * 1.0; }
  else if (k == 1) { c = -f * 0.9 - side * 2.4 + up * (0.4 * flap); }
  else if (k == 5) { c = -f * 0.9 + side * 2.4 + up * (0.4 * flap); }
  else { c = -f * 1.1; }
  vWorld = hunt[0].xyz + c * uSize;
  gl_Position = uProj * uView * vec4(vWorld, 1.0);
}
