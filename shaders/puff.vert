#version 430 core
// Feathers where a bird was caught: 12 specks per catch that drift out and
// fall for a second and a half.
#include "common.glsl"
uniform mat4 uView;
uniform mat4 uProj;
uniform float uTime;
uniform float uSpread;
uniform float uPointScale;
out float vFade;
void main() {
  uint id = uint(gl_VertexID);
  vec4 pf = puff[id / 12u];
  float age = uTime - pf.w;
  if (pf.w <= 0.0 || age < 0.0 || age > 1.5) { gl_Position = vec4(2.0, 2.0, 2.0, 1.0); vFade = 0.0; return; }
  vec3 dir = normalize(vec3(hashf(id * 3u), hashf(id * 3u + 1u), hashf(id * 3u + 2u)) - 0.5);
  vec3 p = pf.xyz + dir * uSpread * (1.0 - exp(-age * 3.0)) - vec3(0.0, 1.0, 0.0) * age * age * uSpread * 0.4;
  gl_Position = uProj * uView * vec4(p, 1.0);
  gl_PointSize = uPointScale / gl_Position.w;
  vFade = 1.0 - age / 1.5;
}
