// Microbenchmark escalar (float, -O2, sem -march=native) dos laços por vértice.
// Saída: ns/vértice para (a) campo de contato completo (afim + canal + bojo + normal),
// (b) estimativa de volume na CPU (produto escalar no conjunto da costura),
// (c) skinning implícito (DQS + 3 iterações de Newton no smin), (d) LBS de 2 ossos.
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

typedef struct { float x, y, z; } v3;
static inline v3 add(v3 a, v3 b) { return (v3){a.x+b.x, a.y+b.y, a.z+b.z}; }
static inline v3 sub(v3 a, v3 b) { return (v3){a.x-b.x, a.y-b.y, a.z-b.z}; }
static inline v3 mul(v3 a, float s) { return (v3){a.x*s, a.y*s, a.z*s}; }
static inline float dot(v3 a, v3 b) { return a.x*b.x + a.y*b.y + a.z*b.z; }
static inline float clampf(float x, float a, float b) { return x < a ? a : (x > b ? b : x); }
static inline float sstep(float e0, float e1, float x) { float t = clampf((x-e0)/(e1-e0), 0, 1); return t*t*(3-2*t); }
static double now(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return t.tv_sec + t.tv_nsec*1e-9; }

int main(void) {
  const int N = 642, REPS = 20000;
  v3 *P = malloc(N*sizeof(v3)), *Nn = malloc(N*sizeof(v3)), *O = malloc(N*sizeof(v3)), *AV = malloc(N*sizeof(v3));
  float *beta = malloc(N*sizeof(float));
  for (int i = 0; i < N; i++) { float a = i*0.37f, b = i*0.11f; P[i] = (v3){0.16f*cosf(a)*cosf(b)-0.162f, 0.17f*sinf(b), 0.15f*sinf(a)*cosf(b)};
    Nn[i] = (v3){cosf(a)*cosf(b), sinf(b), sinf(a)*cosf(b)}; AV[i] = mul(Nn[i], 1e-4f); beta[i] = (i%3)*0.3f; }
  v3 S0 = {0, 0, 0.3f}, ax = {0, 1, 0}, ph = {0, 0, -1}, n = {-1, 0, 0}, root = {0.01f, 0.02f, 0}, off = {0.001f, 0.003f, 0};
  float act = 0.9f; float h = 0.25f, Lp = 0.3f, w = 0.033f, k = 0.0165f, Le = 0.066f, sgn = 1, amp = 0.002f, sx = 0.97f, sy = 1.06f;
  volatile float sink = 0;
  // (a) campo de contato completo
  double t0 = now();
  for (int r = 0; r < REPS; r++) {
    for (int i = 0; i < N; i++) {
      v3 p = P[i]; v3 c = {-0.162f, 0, 0};
      v3 q = sub(p, c); q = (v3){q.x*sx, q.y*sy, q.z*sx}; v3 pa = add(add(add(root, c), off), q);
      v3 na = (v3){Nn[i].x/sx, Nn[i].y/sy, Nn[i].z/sx}; float il = 1.0f/sqrtf(dot(na,na)); na = mul(na, il);
      v3 v = sub(pa, S0); float ur = dot(v, ax), u = clampf(ur, -h, h); float tr = dot(v, ph), t = clampf(tr, 0, Lp);
      float e = sqrtf((ur-u)*(ur-u) + (tr-t)*(tr-t)); float s = dot(v, n)*sgn;
      float xx = (w - s)/k; float sp = xx > 20 ? xx : log1pf(expf(xx));
      float m = k*sp*(1 - sstep(0, Le, e));
      float msk = 1 - sstep(0, 0.5f, dot(na, ph)); // R2: máscara direcional do bojo
      v3 d = mul(n, sgn*m*act); d = add(d, mul(na, amp*beta[i]*msk));
      O[i] = add(pa, d);
    }
    sink += O[r % N].x;
  }
  double ta = (now()-t0)/((double)REPS*N)*1e9;
  // (b) estimativa de volume (1a ordem) no conjunto da costura (~407 de 642 em L3)
  const int NS = 407; t0 = now();
  for (int r = 0; r < REPS; r++) { float acc = 0; for (int i = 0; i < NS; i++) {
      v3 v = sub(P[i], S0); float ur = dot(v, ax), u = clampf(ur, -h, h); float tr = dot(v, ph), t = clampf(tr, 0, Lp);
      float e = sqrtf((ur-u)*(ur-u) + (tr-t)*(tr-t)); float s = dot(v, n)*sgn; float xx = (w - s)/k; float sp = xx > 20 ? xx : log1pf(expf(xx));
      float m = k*sp*(1 - sstep(0, Le, e)); acc += m*sgn*dot(n, AV[i]); }
    sink += acc; }
  double tb = (now()-t0)/((double)REPS*NS)*1e9;
  // (e) R2C: laço de ativação por proximidade (distância ao eixo do objeto, conjunto da costura)
  v3 A0 = {0, -0.25f, 0.05f}, A1 = {0, 0.25f, 0.05f}; v3 dd = sub(A1, A0); float idd = 1.0f/dot(dd,dd);
  t0 = now();
  for (int r = 0; r < REPS; r++) { float g = 1e9f; for (int i = 0; i < NS; i++) {
      v3 q = sub(P[i], A0); float tt = clampf(dot(q, dd)*idd, 0, 1); v3 l = sub(q, mul(dd, tt)); float d2 = dot(l,l); g = d2 < g ? d2 : g; }
    sink += g; }
  double te = (now()-t0)/((double)REPS*NS)*1e9;
  // (f) R2C: amplitude cúbica (O(1), 4 Newton)
  t0 = now(); float aa = 0;
  for (int r = 0; r < REPS*100; r++) { float c1 = 0.0438f, c2 = 0.01f*(r&7), c3 = 0.001f, tg = 0.002f + 1e-7f*(r&15); float a = tg/c1;
    for (int it = 0; it < 4; it++) { float gg = c1*a + c2*a*a + c3*a*a*a - tg; a -= gg/(c1 + 2*c2*a + 3*c3*a*a); } aa += a; }
  sink += aa; double tf = (now()-t0)/((double)REPS*100)*1e9;
  // (c) implícito: DQS + 3 Newton com smin de 2 segmentos
  float th = 1.8f, R = 0.12f, L = 0.35f, kk = 0.8f*R*(1-cosf(th))/2; v3 d2 = {sinf(th), -cosf(th), 0};
  t0 = now();
  for (int r = 0; r < REPS; r++) {
    for (int i = 0; i < N; i++) {
      v3 p = P[i]; float wgt = 1 - sstep(-R, R, p.y);
      float phi = 2*atan2f(wgt*sinf(th/2), (1-wgt) + wgt*cosf(th/2)); float c = cosf(phi), sn = sinf(phi);
      v3 q = {c*p.x - sn*p.y, sn*p.x + c*p.y, p.z};
      for (int it = 0; it < 3; it++) {
        float t1 = clampf(q.y/L, 0, 1); v3 g1 = sub(q, (v3){0, t1*L, 0}); float a = sqrtf(dot(g1,g1));
        float t2 = clampf(dot(q, d2)/L, 0, 1); v3 g2 = sub(q, mul(d2, t2*L)); float b = sqrtf(dot(g2,g2));
        g1 = mul(g1, 1/fmaxf(a,1e-6f)); g2 = mul(g2, 1/fmaxf(b,1e-6f));
        float hh = fmaxf(kk - fabsf(a-b), 0)/kk; float F = fminf(a,b) - hh*hh*kk/4; float wa = a <= b ? 1 - hh/2 : hh/2;
        v3 g = add(mul(g1, wa), mul(g2, 1-wa)); float gg = fmaxf(dot(g,g), 1e-6f); q = sub(q, mul(g, (F - R)/gg));
      }
      O[i] = q;
    }
    sink += O[r % N].y;
  }
  double tc = (now()-t0)/((double)REPS*N)*1e9;
  // (d) LBS 2 ossos
  float cc = cosf(th), ss = sinf(th); t0 = now();
  for (int r = 0; r < REPS; r++) { for (int i = 0; i < N; i++) { v3 p = P[i]; float wgt = 1 - sstep(-R, R, p.y);
      v3 q = {cc*p.x - ss*p.y, ss*p.x + cc*p.y, p.z}; O[i] = add(mul(p, 1-wgt), mul(q, wgt)); } sink += O[r % N].z; }
  double td = (now()-t0)/((double)REPS*N)*1e9;
  printf("{\"activation_gap_ns_per_seam_vertex\": %.2f, \"cubic_amp_ns_per_region\": %.2f, \"contact_full_ns_per_vertex\": %.2f, \"volume_estimate_ns_per_seam_vertex\": %.2f, \"implicit_dqs_newton3_ns_per_vertex\": %.2f, \"lbs2_ns_per_vertex\": %.2f, \"sink\": %g}\n", te, tf, ta, tb, tc, td, (double)sink);
  return 0;
}
