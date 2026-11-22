// The evening sky: a low sun, warm near the horizon, cool grey blue overhead,
// dark ground below. Birds fade toward the sky colour behind them with distance.
const vec3 SUN = normalize(vec3(-0.62, 0.10, -0.78));
const vec3 SUN_COLOR = vec3(1.0, 0.78, 0.52);

vec3 skyColor(vec3 dir) {
  float up = dir.y;
  vec3 zenith = vec3(0.24, 0.33, 0.43);
  vec3 high = vec3(0.50, 0.58, 0.64);
  vec3 horizon = vec3(0.95, 0.74, 0.54);
  vec3 ground = vec3(0.17, 0.16, 0.16);
  vec3 c;
  if (up < 0.0) {
    c = mix(horizon * 0.8, ground, smoothstep(0.0, 0.10, -up));
  } else {
    c = mix(horizon, high, smoothstep(0.0, 0.25, up));
    c = mix(c, zenith, smoothstep(0.25, 0.9, up));
  }
  float toward = max(dot(dir, SUN), 0.0);
  c += SUN_COLOR * (pow(toward, 14.0) * 0.22 + pow(toward, 250.0) * 0.5);
  c += vec3(1.0, 0.95, 0.85) * smoothstep(0.9993, 0.9997, toward);    // the sun's disc
  return c;
}

// A starling seen from any side: nose, two wing tips and a tail, two triangles.
// The wing tips rise and fall with `flap` (-1..1).
vec3 birdCorner(int k, vec3 f, vec3 side, vec3 up, float flap) {
  vec3 nose = f * 0.9;
  vec3 tail = -f * 1.0;
  vec3 wing = -f * 0.15 + up * (0.55 * flap);
  if (k == 0 || k == 3) { return nose; }
  if (k == 1) { return wing - side * 1.5; }
  if (k == 5) { return wing + side * 1.5; }
  return tail;
}

void birdFrame(vec3 v, out vec3 f, out vec3 side, out vec3 up) {
  f = normalize(v + vec3(1e-6));
  side = normalize(cross(f, abs(f.y) > 0.95 ? vec3(1.0, 0.0, 0.0) : vec3(0.0, 1.0, 0.0)));
  up = cross(side, f);
}
