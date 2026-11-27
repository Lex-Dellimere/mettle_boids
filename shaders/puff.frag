#version 430 core

in float vFade;
out vec4 FragColor;

void main() {
  vec2 q = gl_PointCoord * 2.0 - 1.0;
  float r = dot(q, q);
  if (r > 1.0) {
    discard;
  }
  FragColor = vec4(0.96, 0.92, 0.86, vFade * (1.0 - r) * 0.9);
}
