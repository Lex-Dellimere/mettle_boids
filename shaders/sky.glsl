// The dusk sky: warm at the horizon, grey blue overhead, dark ground below.
// Birds fade toward the sky colour behind them with distance.
vec3 skyColor(vec3 dir) {
  float up = dir.y;
  vec3 zenith = vec3(0.30, 0.36, 0.45);
  vec3 high = vec3(0.56, 0.58, 0.62);
  vec3 horizon = vec3(0.93, 0.72, 0.55);
  vec3 ground = vec3(0.24, 0.21, 0.20);
  if (up < 0.0) { return mix(horizon, ground, smoothstep(0.0, 0.12, -up)); }
  vec3 c = mix(horizon, high, smoothstep(0.0, 0.22, up));
  return mix(c, zenith, smoothstep(0.22, 0.85, up));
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
  f = normalize(v);
  side = normalize(cross(f, abs(f.y) > 0.95 ? vec3(1.0, 0.0, 0.0) : vec3(0.0, 1.0, 0.0)));
  up = cross(side, f);
}
