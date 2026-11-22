#version 430 core
// One triangle that covers the screen. Each corner carries the point it shows
// on the far plane, so the fragment shader gets the view direction per pixel.
uniform mat4 uView;
uniform mat4 uProj;
out vec4 vFar;
void main() {
  vec2 p = vec2(float((gl_VertexID << 1) & 2), float(gl_VertexID & 2)) * 2.0 - 1.0;
  vFar = inverse(uProj * uView) * vec4(p, 1.0, 1.0);
  gl_Position = vec4(p, 1.0, 1.0);
}
