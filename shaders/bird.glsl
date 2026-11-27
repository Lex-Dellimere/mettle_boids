// needs sky.glsl. 64 birds per instance, 4 corners each:
// 0 nose, 1 left tip, 2 tail, 3 right tip. the tips light their wing.

const uint PER_INSTANCE = 64u;

uniform mat4 uViewProj;
uniform vec3 uEye;
uniform uint uBirds;
uniform float uSize;
uniform float uFogDist;
uniform vec4 uShape; // nose, tail, wing offset, span
uniform float uLift;

flat out vec3 vColor;

uint birdIndex() {
  return uint(gl_InstanceID) * PER_INSTANCE + uint(gl_VertexID) / 4u;
}

vec3 corner(int k, vec3 fwd, vec3 side, vec3 up, float flap) {
  if (k == 0) {
    return fwd * uShape.x;
  }
  if (k == 2) {
    return -fwd * uShape.y;
  }

  vec3 wing = -fwd * uShape.z + up * (uLift * flap);
  if (k == 1) {
    return wing - side * uShape.w;
  }
  return wing + side * uShape.w;
}

vec3 light(vec3 base, vec3 n, vec3 pos) {
  vec3 toEye = normalize(uEye - pos);
  if (dot(n, toEye) < 0.0) {
    n = -n;
  }

  float sun = max(dot(n, SUN), 0.0);
  float sky = 0.5 + 0.5 * n.y;
  vec3 c = base * (vec3(0.48, 0.53, 0.60) * sky + SUN_COLOR * sun * 0.9);

  // rim light when the sun is behind the bird
  float back = max(dot(-toEye, SUN), 0.0);
  float edge = 1.0 - abs(dot(n, toEye));
  c += SUN_COLOR * edge * edge * back * 0.55;

  vec3 dir = pos - uEye;
  float d = length(dir);
  return mix(c, skyColor(dir / d), 1.0 - exp(-d / uFogDist));
}

void drawBird(vec3 pos, vec3 vel, vec3 base, float flap) {
  int k = gl_VertexID & 3;

  vec3 fwd = normalize(vel + vec3(1e-6));
  vec3 helper = abs(fwd.y) > 0.95 ? vec3(1.0, 0.0, 0.0) : vec3(0.0, 1.0, 0.0);
  vec3 side = normalize(cross(fwd, helper));
  vec3 up = cross(side, fwd);

  vec3 c = corner(k, fwd, side, up, flap);
  vec3 world = pos + c * uSize;
  gl_Position = uViewProj * vec4(world, 1.0);

  vColor = vec3(0.0);
  if (k == 1 || k == 3) {
    vec3 nose = corner(0, fwd, side, up, flap);
    vec3 tail = corner(2, fwd, side, up, flap);
    vec3 n = normalize(cross(nose - c, tail - c));
    vColor = light(base, n, world);
  }
}

// past the last bird, collapse to a point so nothing draws
bool skipBird(uint i) {
  if (i < uBirds) {
    return false;
  }
  gl_Position = vec4(0.0);
  vColor = vec3(0.0);
  return true;
}
