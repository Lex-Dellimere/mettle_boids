// Fragment shaders only: it needs dFdx and dFdy.
// Lit flat surface: sun from one side, sky light from above, a warm rim when
// the bird is between the eye and the sun; then haze with distance.
vec3 shade(vec3 base, vec3 world, vec3 eye, float fogDist) {
  vec3 n = normalize(cross(dFdx(world), dFdy(world)));
  vec3 toEye = normalize(eye - world);
  if (dot(n, toEye) < 0.0) { n = -n; }
  float sun = max(dot(n, SUN), 0.0);
  float sky = 0.5 + 0.5 * n.y;
  vec3 col = base * (vec3(0.48, 0.53, 0.60) * sky + SUN_COLOR * sun * 0.9);
  float back = max(dot(-toEye, SUN), 0.0);
  col += SUN_COLOR * pow(1.0 - abs(dot(n, toEye)), 2.0) * back * 0.55;
  vec3 dir = world - eye;
  float d = length(dir);
  return mix(col, skyColor(dir / d), 1.0 - exp(-d / fogDist));
}
