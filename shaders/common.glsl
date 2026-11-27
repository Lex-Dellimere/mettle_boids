// shared by the compute shaders. a cell is as wide as a boid sees.

layout(std430, binding = 0) buffer PosA { vec4 posA[]; };
layout(std430, binding = 1) buffer VelA { vec4 velA[]; };
layout(std430, binding = 2) buffer PosB { vec4 posB[]; };
layout(std430, binding = 3) buffer VelB { vec4 velB[]; };
layout(std430, binding = 4) buffer CellCount { uint cellCount[]; };
layout(std430, binding = 5) buffer CellStart { uint cellStart[]; };
layout(std430, binding = 6) buffer BoidCell { uint boidCell[]; };
layout(std430, binding = 7) buffer BoidRank { uint boidRank[]; };

// fixed point so atomicAdd works
layout(std430, binding = 8) buffer CellPos { ivec4 cellPos[]; };
layout(std430, binding = 9) buffer CellVel { ivec4 cellVel[]; };
const float SUM_SCALE = 256.0;

// per falcon: position, velocity, (target, seconds chased)
layout(std430, binding = 10) buffer Hunt { vec4 hunt[]; };

// separation, alignment, cohesion, fear. speed is in posA.w
layout(std430, binding = 11) buffer GeneA { uint geneA[]; };
layout(std430, binding = 12) buffer GeneB { uint geneB[]; };

// caught, 5 gene sums, 3 position sums, sample size, puffs made
layout(std430, binding = 13) buffer Stats { int stats[]; };

// where and when birds got caught
layout(std430, binding = 14) buffer Puffs { vec4 puff[]; };
const uint PUFFS = 512u;

uniform uint uCount;
uniform uint uFalcons;
uniform float uBox;
uniform float uRadius;
uniform float uScale;
uniform int uGrid;

ivec3 cellOf(vec3 p) {
  return clamp(ivec3((p + uBox) / uRadius), ivec3(0), ivec3(uGrid - 1));
}

uint cellIndex(ivec3 c) {
  return uint((c.z * uGrid + c.y) * uGrid + c.x);
}

struct Traits {
  float sep;
  float ali;
  float coh;
  float fear;
  float maxSpeed;
  float minSpeed;
  float maxAcc;
};

// faster birds turn worse
Traits traitsOf(vec4 g, float speed) {
  Traits t;
  t.sep = (4.0 + 14.0 * g.x) * uScale * uScale;
  t.ali = 0.6 + 3.4 * g.y;
  t.coh = 0.2 + 2.0 * g.z;
  t.fear = (1.5 + 3.5 * g.w) * uRadius;
  t.maxSpeed = (16.0 + 14.0 * speed) * uScale;
  t.minSpeed = t.maxSpeed * 0.45;
  t.maxAcc = (150.0 - 95.0 * speed) * uScale;
  return t;
}

uint hash(uint x) {
  x ^= x >> 16;
  x *= 0x7feb352du;
  x ^= x >> 15;
  x *= 0x846ca68bu;
  x ^= x >> 16;
  return x;
}

float hashf(uint x) {
  return float(hash(x) >> 8) / 16777216.0;
}
