// Shared by the boid shaders: buffers, the grid and the settings.
// Boids live in a box from -uBox to +uBox; the grid's cells are uRadius wide,
// so a boid's neighbours are all in its own cell or the 26 around it.
layout(std430, binding = 0) buffer PosA { vec4 posA[]; };
layout(std430, binding = 1) buffer VelA { vec4 velA[]; };
layout(std430, binding = 2) buffer PosB { vec4 posB[]; };
layout(std430, binding = 3) buffer VelB { vec4 velB[]; };
layout(std430, binding = 4) buffer CellCount { uint cellCount[]; };
layout(std430, binding = 5) buffer CellStart { uint cellStart[]; };
layout(std430, binding = 6) buffer BoidCell { uint boidCell[]; };
layout(std430, binding = 7) buffer BoidRank { uint boidRank[]; };

uniform uint uCount;      // number of boids
uniform float uBox;       // half size of the box
uniform float uRadius;    // how far a boid sees
uniform int uGrid;        // cells along one side

ivec3 cellOf(vec3 p) {
  return clamp(ivec3((p + uBox) / uRadius), ivec3(0), ivec3(uGrid - 1));
}

uint cellIndex(ivec3 c) { return uint((c.z * uGrid + c.y) * uGrid + c.x); }

// Per-cell sums, written by cellsum.comp: the positions and velocities of the
// boids in each cell added up, in fixed point (SUM_SCALE steps per unit) so
// threads can add their parts with integer atomics.
layout(std430, binding = 8) buffer CellPos { ivec4 cellPos[]; };
layout(std430, binding = 9) buffer CellVel { ivec4 cellVel[]; };
const float SUM_SCALE = 256.0;

// The falcons, written by hunt.comp: for falcon f, hunt[3f] = position,
// hunt[3f+1] = velocity, hunt[3f+2] = (boid it chases, seconds chased, -, -).
layout(std430, binding = 10) buffer Hunt { vec4 hunt[]; };
uniform uint uFalcons;

// Genes, sorted with the boids like the positions: x separation, y alignment,
// z cohesion, w how early the boid flees. The fifth gene, speed, rides in
// posA.w. Each gene is 0..1, kept in 8 bits (packUnorm4x8), so copying them
// while sorting costs 4 bytes a boid. traitsOf turns them into the numbers the
// rules use.
layout(std430, binding = 11) buffer GeneA { uint geneA[]; };
layout(std430, binding = 12) buffer GeneB { uint geneB[]; };

// Counters the CPU reads now and then: [0] birds caught so far,
// [1..5] gene sums over a sample (x1000), [6..8] position sums over the sample
// (x16, divided by uScale), [9] sample size, [10] feather puffs made so far.
layout(std430, binding = 13) buffer Stats { int stats[]; };
// Where birds were caught: xyz, and w = the time, for the feather puffs.
layout(std430, binding = 14) buffer Puffs { vec4 puff[]; };
const uint PUFFS = 512u;

uniform float uScale;     // world size against the 131,072 boid world

struct Traits {
  float sep; float ali; float coh;
  float fear;             // distance at which the boid starts to flee a falcon
  float maxSpeed; float minSpeed;
  float maxAcc;           // fast boids turn worse: speed costs agility
};

Traits traitsOf(vec4 g, float s) {
  Traits t;
  t.sep = (4.0 + 14.0 * g.x) * uScale * uScale;
  t.ali = 0.6 + 3.4 * g.y;
  t.coh = 0.2 + 2.0 * g.z;
  t.fear = (1.5 + 3.5 * g.w) * uRadius;
  t.maxSpeed = (16.0 + 14.0 * s) * uScale;
  t.minSpeed = t.maxSpeed * 0.45;
  t.maxAcc = (150.0 - 95.0 * s) * uScale;
  return t;
}

uint hash(uint x) {
  x ^= x >> 16; x *= 0x7feb352du;
  x ^= x >> 15; x *= 0x846ca68bu;
  x ^= x >> 16;
  return x;
}
float hashf(uint x) { return float(hash(x) >> 8) / 16777216.0; }
