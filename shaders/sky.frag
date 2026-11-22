#version 430 core
// The sky, darkened by the birds in front of it: uBirds holds, per pixel, the
// sum of the birds drawn there, and exp(-sum) of the sky shows through.
#include "sky.glsl"
in vec4 vFar;
uniform vec3 uEye;
uniform vec3 uInk;
uniform sampler2D uBirds;
out vec4 FragColor;
void main() {
  vec3 dir = normalize(vFar.xyz / vFar.w - uEye);
  float birds = texelFetch(uBirds, ivec2(gl_FragCoord.xy), 0).r;
  vec3 col = skyColor(dir) * mix(vec3(1.0), uInk, 1.0 - exp(-birds));
  FragColor = vec4(col, 1.0);
}
