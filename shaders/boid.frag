#version 430 core
// Each bird adds how much it hides of the sky behind it to a float texture
// (additive blending, so draw order does not matter). The sky pass then
// darkens each pixel by exp(-total), so dense parts of the flock get dark
// smoothly instead of clipping to black. Far birds fade into the haze.
in vec3 vWorld;
uniform vec3 uEye;
uniform float uFogDist;
uniform float uWeight;
out vec4 FragColor;
void main() {
  float d = length(vWorld - uEye);
  float haze = 1.0 - exp(-d / uFogDist);
  FragColor = vec4(uWeight * (1.0 - 0.85 * haze), 0.0, 0.0, 1.0);
}
