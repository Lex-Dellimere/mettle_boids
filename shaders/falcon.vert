#version 430 core
// A falcon, one per instance: long swept wings, read from the hunt buffer.
#include "common.glsl"
#include "sky.glsl"
uniform mat4 uView;
uniform mat4 uProj;
uniform float uSize;
uniform float uTime;
out vec3 vWorld;
out vec3 vColor;
void main() {
  uint f = uint(gl_InstanceID);
  vec3 fw; vec3 side; vec3 up;
  birdFrame(hunt[3u * f + 1u].xyz, fw, side, up);
  float flap = sin(uTime * 7.0 + float(f) * 1.7);
  int k = gl_VertexID;
  vec3 c;
  if (k == 0 || k == 3) { c = fw * 1.0; }
  else if (k == 1) { c = -fw * 0.9 - side * 2.4 + up * (0.4 * flap); }
  else if (k == 5) { c = -fw * 0.9 + side * 2.4 + up * (0.4 * flap); }
  else { c = -fw * 1.1; }
  vWorld = hunt[3u * f].xyz + c * uSize;
  vColor = vec3(0.16, 0.15, 0.17);
  gl_Position = uProj * uView * vec4(vWorld, 1.0);
}
