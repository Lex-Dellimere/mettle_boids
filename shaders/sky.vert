#version 430 core

// fullscreen triangle, with each corner's point on the far plane

uniform mat4 uViewProj;
out vec4 vFar;

void main() {
  vec2 p = vec2(float((gl_VertexID << 1) & 2), float(gl_VertexID & 2)) * 2.0 - 1.0;
  vFar = inverse(uViewProj) * vec4(p, 1.0, 1.0);
  gl_Position = vec4(p, 1.0, 1.0);
}
