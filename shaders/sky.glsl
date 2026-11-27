// evening sky

const vec3 SUN = normalize(vec3(-0.62, 0.10, -0.78));
const vec3 SUN_COLOR = vec3(1.0, 0.78, 0.52);

vec3 skyColor(vec3 dir) {
  vec3 zenith = vec3(0.24, 0.33, 0.43);
  vec3 high = vec3(0.50, 0.58, 0.64);
  vec3 horizon = vec3(0.95, 0.74, 0.54);
  vec3 ground = vec3(0.17, 0.16, 0.16);

  vec3 c;
  if (dir.y < 0.0) {
    c = mix(horizon * 0.8, ground, smoothstep(0.0, 0.10, -dir.y));
  } else {
    c = mix(horizon, high, smoothstep(0.0, 0.25, dir.y));
    c = mix(c, zenith, smoothstep(0.25, 0.9, dir.y));
  }

  // sun glow and disc
  float toward = max(dot(dir, SUN), 0.0);
  c += SUN_COLOR * (pow(toward, 14.0) * 0.22 + pow(toward, 250.0) * 0.5);
  c += vec3(1.0, 0.95, 0.85) * smoothstep(0.9993, 0.9997, toward);
  return c;
}
