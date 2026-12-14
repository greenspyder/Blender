/* Porta de referência (C, double) de scripts/body_rig.gd + scripts/hair_sim.gd.
 * Serve para medir o algoritmo quando não há Godot. NÃO substitui o veredito no Godot:
 * Godot usa float32 em Vector3 e GDScript tem custo de CPU muito diferente.
 * Lê um arquivo de parâmetros gerado por run_reference_port.py e grava o MESMO formato de CSV.
 * Compilar: gcc -O2 -o hairref hairref.c -lm
 */
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

typedef struct { double x, y, z; } V;
static V v3(double x, double y, double z) { V r = {x, y, z}; return r; }
static V add(V a, V b) { return v3(a.x + b.x, a.y + b.y, a.z + b.z); }
static V sub(V a, V b) { return v3(a.x - b.x, a.y - b.y, a.z - b.z); }
static V mul(V a, double s) { return v3(a.x * s, a.y * s, a.z * s); }
static double dot(V a, V b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
static V cross(V a, V b) { return v3(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x); }
static double len(V a) { return sqrt(dot(a, a)); }
static V norm(V a) { double l = len(a); return l > 0 ? mul(a, 1.0 / l) : a; }
static V lerpv(V a, V b, double w) { return add(a, mul(sub(b, a), w)); }

typedef struct { V c0, c1, c2; } M; /* colunas */
static V mv(M m, V v) { return add(add(mul(m.c0, v.x), mul(m.c1, v.y)), mul(m.c2, v.z)); }
static M mm(M a, M b) { M r = {mv(a, b.c0), mv(a, b.c1), mv(a, b.c2)}; return r; }
static M tr(M a) { M r = {v3(a.c0.x, a.c1.x, a.c2.x), v3(a.c0.y, a.c1.y, a.c2.y), v3(a.c0.z, a.c1.z, a.c2.z)}; return r; }
static M rotx(double a) { double c = cos(a), s = sin(a); M r = {v3(1, 0, 0), v3(0, c, s), v3(0, -s, c)}; return r; }
static M roty(double a) { double c = cos(a), s = sin(a); M r = {v3(c, 0, -s), v3(0, 1, 0), v3(s, 0, c)}; return r; }
static double D2R(double d) { return d * M_PI / 180.0; }
static double clampd(double v, double a, double b) { return v < a ? a : (v > b ? b : v); }

/* ---------------- corpo ---------------- */
#define NKEY 64
static int nkeys; static double key_time[NKEY], key_torso[NKEY], key_head[NKEY], key_hip[NKEY];
static double sh_start, sh_end, sh_yaw, sh_hz, sh_ramp, duration;
static V hipP, neck, H; static M Rt, Rh, Rhinv;
#define NCOL 9
static int col_type[NCOL]; static V col_a[NCOL], col_b[NCOL]; static double col_r[NCOL];
static int fillers_on = 0; /* v5: colisores de preenchimento de vinco */

static double smooth01(double u) { u = clampd(u, 0, 1); return u * u * (3 - 2 * u); }

static void set_pose(double torso, double head, double yaw, double hy) {
  hipP = v3(0, hy, 0);
  Rt = rotx(D2R(torso));
  M Rn = mm(Rt, rotx(D2R(head)));
  Rh = mm(Rn, roty(D2R(yaw)));
  Rhinv = tr(Rh);
  neck = add(hipP, mv(Rt, v3(0, 0.50, 0)));
  H = add(neck, mv(Rn, v3(0, 0.17, 0)));
  col_type[0] = 0; col_a[0] = H; col_b[0] = H; col_r[0] = 0.105;
  col_type[1] = 1; col_a[1] = neck; col_b[1] = add(neck, mv(Rn, v3(0, 0.09, 0))); col_r[1] = 0.05;
  col_type[2] = 1; col_a[2] = add(hipP, mv(Rt, v3(0, 0.05, 0))); col_b[2] = add(neck, mv(Rt, v3(0, -0.06, 0))); col_r[2] = 0.13;
  col_type[3] = 1; col_a[3] = add(neck, mv(Rt, v3(-0.17, -0.03, 0))); col_b[3] = add(neck, mv(Rt, v3(0.17, -0.03, 0))); col_r[3] = 0.06;
  col_type[4] = 0; col_a[4] = H; col_b[4] = H; col_r[4] = 0.0;
  double fr = fillers_on ? 1.0 : 0.0;
  col_type[5] = 0; col_a[5] = add(neck, mv(Rn, v3(0, 0.06, -0.035))); col_b[5] = col_a[5]; col_r[5] = 0.07 * fr;
  col_type[6] = 0; col_a[6] = add(neck, mv(Rt, v3(0, 0.0, -0.04))); col_b[6] = col_a[6]; col_r[6] = 0.09 * fr;
  col_type[7] = 1; col_a[7] = add(neck, mv(Rt, v3(-0.05, 0.08, -0.01))); col_b[7] = add(neck, mv(Rt, v3(-0.17, 0.0, 0.0))); col_r[7] = 0.045 * fr;
  col_type[8] = 1; col_a[8] = add(neck, mv(Rt, v3(0.05, 0.08, -0.01))); col_b[8] = add(neck, mv(Rt, v3(0.17, 0.0, 0.0))); col_r[8] = 0.045 * fr;
}

static void set_time(double t) {
  double torso, head, hy, u = 0; int a = 0, b = 0;
  if (t >= key_time[nkeys - 1]) { a = b = nkeys - 1; }
  else {
    for (int i = 0; i < nkeys - 1; i++)
      if (t >= key_time[i] && t < key_time[i + 1]) { a = i; b = i + 1; u = smooth01((t - key_time[i]) / (key_time[i + 1] - key_time[i])); break; }
  }
  torso = key_torso[a] + (key_torso[b] - key_torso[a]) * u;
  head = key_head[a] + (key_head[b] - key_head[a]) * u;
  hy = key_hip[a] + (key_hip[b] - key_hip[a]) * u;
  double yaw = 0;
  if (t > sh_start && t < sh_end) {
    double env = fmin(smooth01((t - sh_start) / sh_ramp), smooth01((sh_end - t) / sh_ramp));
    yaw = sh_yaw * sin(2 * M_PI * sh_hz * (t - sh_start)) * env;
  }
  set_pose(torso, head, yaw, hy);
}

static V closest(int i, V p) {
  if (col_type[i] == 0) return col_a[i];
  V ab = sub(col_b[i], col_a[i]);
  double t = clampd(dot(sub(p, col_a[i]), ab) / dot(ab, ab), 0, 1);
  return add(col_a[i], mul(ab, t));
}
static V push_out(V p, double rh) {
  for (int i = 0; i < NCOL; i++) {
    if (col_r[i] <= 0) continue;
    V c = closest(i, p), d = sub(p, c);
    double dist = len(d), rr = col_r[i] + rh;
    if (dist < rr) { if (dist < 1e-9) { d = mv(Rh, v3(0, 1, 0)); dist = 1; } p = add(c, mul(d, rr / dist)); }
  }
  return p;
}
static double penetration(V p, double rv) {
  double w = 0;
  for (int i = 0; i < NCOL; i++) { if (col_r[i] <= 0) continue; double pen = col_r[i] + rv - len(sub(p, closest(i, p))); if (pen > w) w = pen; }
  return w;
}
static double min_gap(V p) {
  double g = 1e9;
  for (int i = 0; i < NCOL; i++) { if (col_r[i] <= 0) continue; double gap = len(sub(p, closest(i, p))) - col_r[i]; if (gap < g) g = gap; }
  return g;
}

/* ---------------- cabelo ---------------- */
typedef struct { int model; double f_root, f_tip; int spring_segments; double zeta, drag; int collide; double cone_deg, asym; int guard; double vst, vdr, vgp; int slide_iters; double kink_deg; int damp_root; int inelastic; int kink_in_slide; int rest_predrape; int crease_fillers; double inertia_alpha; } Model;
#define MAXP 20000
#define MAXS 2000
static V x[MAXP], vv[MAXP], xs[MAXP], vs[MAXP], xprev[MAXP], rest[MAXP];
static double seg_len[MAXP], omega[MAXP];
static int starts[MAXS], counts[MAXS], is_bang[MAXS], s_model[MAXS], s_cone_on[MAXS], s_guard[MAXS], s_collide[MAXS];
static V root_local[MAXS];
static double s_zeta[MAXS], s_drag[MAXS], s_cc[MAXS], s_cs[MAXS], s_asym[MAXS], s_vst[MAXS], s_vdr[MAXS], s_vgp[MAXS];
static int s_slide[MAXS], s_kink_on[MAXS], s_damp_root[MAXS], s_inel[MAXS], s_kis[MAXS], s_predrape[MAXS]; static double s_alpha[MAXS]; static V prevH; static M prevR; static V cn[MAXP]; static double s_kc[MAXS], s_ks[MAXS];
static int ns, np, substeps;
static double grav, r_hit, r_vis, guard_x, guard_y, guard_z, contact_gap = 0.013;

static void build(Model *lm, Model *bm, int scale) {
  double rows[3][4] = {{15, 11, 75, 285}, {40, 9, 90, 270}, {65, 7, 105, 255}};
  double lay[MAXS][5]; int nl = 0;
  for (int r = 0; r < 3; r++) {
    int n = (int)rows[r][1] * scale;
    for (int i = 0; i < n; i++) {
      double az = rows[r][2] + (rows[r][3] - rows[r][2]) * i / (double)(n - 1);
      double L = fabs(az - 180) <= 60 ? 0.45 : 0.32;
      lay[nl][0] = rows[r][0]; lay[nl][1] = az; lay[nl][2] = L; lay[nl][3] = 9; lay[nl][4] = 0; nl++;
    }
  }
  double baz[4] = {-40, -20, 20, 40}; int nb = 4 * scale;
  for (int i = 0; i < nb; i++) {
    double az;
    if (scale == 1) az = baz[i];
    else { az = -40 + 80.0 * i / (double)(nb - 1); if (fabs(az) < 10) az = az >= 0 ? 10 : -10; }
    lay[nl][0] = 40; lay[nl][1] = az; lay[nl][2] = 0.07; lay[nl][3] = 3; lay[nl][4] = 1; nl++;
  }
  ns = nl; np = 0;
  for (int s = 0; s < ns; s++) {
    double el = lay[s][0], az = lay[s][1], L = lay[s][2]; int nseg = (int)lay[s][3], bang = (int)lay[s][4];
    Model *m = bang ? bm : lm;
    double elr = D2R(el), azr = D2R(az);
    V rl = mul(v3(sin(azr) * cos(elr), sin(elr), cos(azr) * cos(elr)), 0.115);
    starts[s] = np; counts[s] = nseg + 1; is_bang[s] = bang; root_local[s] = rl;
    s_model[s] = m->model; s_zeta[s] = m->zeta; s_drag[s] = m->drag;
    double cone = D2R(m->cone_deg); s_cone_on[s] = cone > 0; s_cc[s] = cos(cone); s_cs[s] = sin(cone);
    s_asym[s] = m->asym; s_guard[s] = m->guard; s_collide[s] = m->collide;
    s_vst[s] = m->vst; s_vdr[s] = m->vdr; s_vgp[s] = m->vgp;
    s_slide[s] = m->slide_iters; s_damp_root[s] = m->damp_root; s_inel[s] = m->inelastic; s_kis[s] = m->kink_in_slide; s_predrape[s] = m->rest_predrape; s_alpha[s] = m->inertia_alpha;
    double kk = D2R(m->kink_deg); s_kink_on[s] = kk > 0; s_kc[s] = cos(kk); s_ks[s] = sin(kk);
    V t1 = v3(sin(azr) * sin(elr), -cos(elr), cos(azr) * sin(elr));
    V D = bang ? norm(v3((az > 0) - (az < 0), -0.7, 0.5)) : norm(v3(0.35 * sin(azr), -1, 0.35 * cos(azr)));
    double seg = L / nseg;
    V p = add(H, mv(Rh, rl));
    x[np] = p; vv[np] = v3(0, 0, 0); rest[np] = v3(0, 0, 0); seg_len[np] = 0; omega[np] = 0; np++;
    for (int k = 1; k <= nseg; k++) {
      double w = fmin(1.0, (k - 1) / 2.0);
      V dk = norm(lerpv(t1, D, w));
      p = add(p, mul(mv(Rh, dk), seg));
      x[np] = p; vv[np] = v3(0, 0, 0); rest[np] = dk; seg_len[np] = seg;
      double f = m->f_root + (m->f_tip - m->f_root) * (k - 1) / (double)(nseg - 1 > 1 ? nseg - 1 : 1);
      if (m->spring_segments >= 0 && k > m->spring_segments) f = 0;
      omega[np] = 2 * M_PI * f; np++;
    }
    /* v5: repouso pré-assentado — re-anda a cadeia na pose inicial tirando-a dos colisores */
    if (s_predrape[s]) {
      int st = starts[s];
      for (int k = 1; k <= nseg; k++) {
        int i = st + k;
        V q = add(x[i - 1], mul(mv(Rh, rest[i]), seg_len[i]));
        for (int it = 0; it < 4; it++) {
          q = push_out(q, r_hit + 0.002);
          V dd = sub(q, x[i - 1]); double dl = len(dd);
          if (dl > 1e-9) q = add(x[i - 1], mul(dd, seg_len[i] / dl));
        }
        rest[i] = mv(Rhinv, norm(sub(q, x[i - 1])));
        x[i] = q;
      }
    }
  }
  prevH = H; prevR = Rh;
  memcpy(xs, x, sizeof(V) * np); memcpy(vs, vv, sizeof(V) * np); memcpy(xprev, x, sizeof(V) * np);
}

static V arc_rotate(V from, V to, V vec) {
  double c = dot(from, to);
  if (c > 0.9999999) return vec;
  V axis = cross(from, to); double s = len(axis);
  if (s < 1e-7) {
    V pp = cross(from, v3(1, 0, 0));
    if (dot(pp, pp) < 1e-8) pp = cross(from, v3(0, 0, 1));
    pp = norm(pp);
    return add(mul(vec, -1), mul(pp, 2 * dot(pp, vec)));
  }
  axis = mul(axis, 1.0 / s);
  return add(add(mul(vec, c), mul(cross(axis, vec), s)), mul(axis, dot(axis, vec) * (1 - c)));
}
static V local_rest(V *P, int i, int k) {
  V rw = mv(Rh, rest[i]);
  if (k == 1) return rw;
  V pr = mv(Rh, rest[i - 1]); V pc = sub(P[i - 1], P[i - 2]); double pl = len(pc);
  if (pl < 1e-9) return rw;
  return arc_rotate(pr, mul(pc, 1.0 / pl), rw);
}
static V clamp_cone(V dir, V r, double cc, double cs) {
  double c = dot(dir, r);
  if (c >= cc) return dir;
  V perp = sub(dir, mul(r, c)); double pl = len(perp);
  if (pl < 1e-7) { perp = cross(r, v3(1, 0, 0)); if (dot(perp, perp) < 1e-8) perp = cross(r, v3(0, 0, 1)); perp = norm(perp); }
  else perp = mul(perp, 1.0 / pl);
  return add(mul(r, cc), mul(perp, cs));
}
static V guard(V p) {
  V l = mv(Rhinv, sub(p, H));
  if (l.z > guard_z && fabs(l.x) < guard_x && l.y < guard_y) { l.y = guard_y; return add(H, mv(Rh, l)); }
  return p;
}

static void substep_spring(double h) {
  V up = mv(Rh, v3(0, 1, 0)); V g = v3(0, -grav, 0);
  for (int s = 0; s < ns; s++) {
    if (s_model[s] != 1) continue;
    int st = starts[s], n = counts[s];
    for (int k = 0; k < n; k++) { xs[st + k] = x[st + k]; vs[st + k] = vv[st + k]; }
    double alpha = s_alpha[s];
    if (alpha > 0) { /* v5: escala de inércia — leva a fração alfa do movimento rígido da cabeça, sem virar velocidade */
      M dR = mm(Rh, tr(prevR));
      for (int k = 1; k < n; k++) {
        V c = add(H, mv(dR, sub(xs[st + k], prevH)));
        xs[st + k] = add(xs[st + k], mul(sub(c, xs[st + k]), alpha));
      }
    }
    V root_new = add(H, mv(Rh, root_local[s]));
    vv[st] = mul(sub(root_new, xs[st]), 1.0 / h); x[st] = root_new;
    for (int k = 1; k < n; k++) {
      int i = st + k;
      V d = local_rest(xs, i, k);
      V target = add(xs[i - 1], mul(d, seg_len[i]));
      V e = sub(target, xs[i]);
      double w = omega[i]; V a = g;
      if (w > 0) {
        double eu = dot(e, up);
        if (s_asym[s] > 1 && eu > 0) e = add(e, mul(up, eu * (s_asym[s] - 1)));
        a = add(a, mul(e, w * w));
      }
      V vpar = (k == 1 || s_damp_root[s]) ? mul(vv[st], 1.0 - alpha) : vs[i - 1];
      a = sub(a, mul(sub(vs[i], vpar), 2 * s_zeta[s] * w + s_drag[s]));
      V vi = add(vs[i], mul(a, h));
      x[i] = add(xs[i], mul(vi, h));
    }
    for (int k = 1; k < n; k++) {
      int i = st + k;
      V dc = sub(x[i], x[i - 1]); double L = len(dc);
      V r = local_rest(x, i, k);
      V dir = L > 1e-9 ? mul(dc, 1.0 / L) : r;
      if (s_cone_on[s]) dir = clamp_cone(dir, r, s_cc[s], s_cs[s]);
      V pd = k >= 2 ? norm(sub(x[i - 1], x[i - 2])) : r;
      if (s_kink_on[s] && k >= 2) dir = clamp_cone(dir, pd, s_kc[s], s_ks[s]);
      V p = add(x[i - 1], mul(dir, seg_len[i]));
      V p_free = p;
      if (s_collide[s]) {
        for (int it = 0; it < s_slide[s]; it++) {
          p = push_out(p, r_hit);
          V dd = sub(p, x[i - 1]); double dl = len(dd);
          if (dl > 1e-9) {
            V d2 = mul(dd, 1.0 / dl);
            if (s_kis[s] && s_kink_on[s] && k >= 2) d2 = clamp_cone(d2, pd, s_kc[s], s_ks[s]);
            p = add(x[i - 1], mul(d2, seg_len[i]));
          }
        }
        p = push_out(p, r_hit);
      }
      if (s_guard[s]) p = guard(p);
      cn[i] = sub(p, p_free);
      x[i] = p;
    }
    for (int k = 1; k < n; k++) {
      int i = st + k;
      vv[i] = mul(sub(x[i], xs[i]), 1.0 / h);
      if (s_inel[s]) { double cl = len(cn[i]); if (cl > 1e-9) { V nn = mul(cn[i], 1.0 / cl); double vn = dot(vv[i], nn); if (vn > 0) vv[i] = sub(vv[i], mul(nn, vn)); } }
    }
  }
}

static void step_vrm(double dt) {
  V gdir = v3(0, -1, 0);
  for (int s = 0; s < ns; s++) {
    if (s_model[s] != 0) continue;
    int st = starts[s], n = counts[s];
    x[st] = add(H, mv(Rh, root_local[s]));
    for (int k = 1; k < n; k++) {
      int i = st + k;
      V d = local_rest(x, i, k);
      V inertia = mul(sub(x[i], xprev[i]), 1 - s_vdr[s]);
      V nxt = add(add(add(x[i], inertia), mul(d, s_vst[s] * dt)), mul(gdir, s_vgp[s] * dt));
      V dd = sub(nxt, x[i - 1]); double dl = len(dd);
      if (dl > 1e-9) nxt = add(x[i - 1], mul(dd, seg_len[i] / dl));
      if (s_collide[s]) nxt = push_out(nxt, r_hit);
      xprev[i] = x[i]; x[i] = nxt;
    }
  }
}

static void tick(double t0, double dt) {
  double h = dt / substeps;
  for (int si = 0; si < substeps; si++) { set_time(t0 + h * (si + 1)); substep_spring(h); prevH = H; prevR = Rh; }
  step_vrm(dt);
}

static int in_eye(V l) { return l.x > -0.065 && l.x < 0.065 && l.y > -0.025 && l.y < 0.020 && l.z > 0.080 && l.z < 0.170; }

static double m_pen, m_kink, m_free, m_dist, m_str; static int m_eye;
static void metrics(V *tips) {
  m_pen = m_kink = m_free = m_dist = m_str = 0; m_eye = 0;
  V down = v3(0, -1, 0);
  for (int s = 0; s < ns; s++) {
    int st = starts[s], n = counts[s];
    for (int k = 1; k < n; k++) {
      int i = st + k; V p = x[i];
      if (isnan(p.x) || isnan(p.y) || isnan(p.z)) { m_dist = 1e9; continue; }
      double dist = len(sub(p, H)); if (dist > m_dist) m_dist = dist;
      V mid = mul(add(p, x[i - 1]), 0.5);
      double pen = penetration(p, r_vis);
      if (k >= 2) pen = fmax(pen, penetration(mid, r_vis));
      if (pen > m_pen) m_pen = pen;
      V seg = sub(p, x[i - 1]); double sl = len(seg);
      double sp = fabs(sl / seg_len[i] - 1) * 100; if (sp > m_str) m_str = sp;
      if (k >= 2) {
        V prev = sub(x[i - 1], x[i - 2]); double pl = len(prev);
        if (sl > 1e-9 && pl > 1e-9) { double ang = acos(clampd(dot(seg, prev) / (sl * pl), -1, 1)) * 180 / M_PI; if (ang > m_kink) m_kink = ang; }
      }
      if (in_eye(mv(Rhinv, sub(p, H)))) m_eye++;
      if (in_eye(mv(Rhinv, sub(mid, H)))) m_eye++;
    }
    int last = st + n - 1;
    if (!is_bang[s]) {
      V a = x[last], b = x[last - 1];
      if (min_gap(a) > contact_gap && min_gap(b) > contact_gap) {
        V sd = sub(a, b); double sdl = len(sd);
        if (sdl > 1e-9) { double ft = acos(clampd(dot(sd, down) / sdl, -1, 1)) * 180 / M_PI; if (ft > m_free) m_free = ft; }
      }
    }
    tips[s] = mv(Rhinv, sub(x[last], H));
  }
}

static void read_model(char *line, Model *m) {
  sscanf(line, "%*s %*s %d %lf %lf %d %lf %lf %d %lf %lf %d %lf %lf %lf %d %lf %d %d %d %d %d %lf", &m->model, &m->f_root, &m->f_tip, &m->spring_segments,
         &m->zeta, &m->drag, &m->collide, &m->cone_deg, &m->asym, &m->guard, &m->vst, &m->vdr, &m->vgp,
         &m->slide_iters, &m->kink_deg, &m->damp_root, &m->inelastic, &m->kink_in_slide, &m->rest_predrape, &m->crease_fillers, &m->inertia_alpha);
}

int main(int argc, char **argv) {
  if (argc < 2) { fprintf(stderr, "uso: hairref params.txt\n"); return 1; }
  FILE *f = fopen(argv[1], "r"); if (!f) return 1;
  char line[1024], out[512] = ""; Model lm = {0}, bm = {0};
  int loop = 0, rate = 60, scale = 1, physics_hz = 60;
  while (fgets(line, sizeof line, f)) {
    char tag[32]; if (sscanf(line, "%31s", tag) != 1) continue;
    if (!strcmp(tag, "common")) sscanf(line, "%*s %d %lf %lf %lf %lf %lf %lf %d", &substeps, &grav, &r_hit, &r_vis, &guard_x, &guard_y, &guard_z, &physics_hz);
    else if (!strcmp(tag, "model")) { char which[16]; sscanf(line, "%*s %15s", which); read_model(line, !strcmp(which, "long") ? &lm : &bm); }
    else if (!strcmp(tag, "duration")) sscanf(line, "%*s %lf", &duration);
    else if (!strcmp(tag, "key")) { sscanf(line, "%*s %lf %lf %lf %lf", &key_time[nkeys], &key_torso[nkeys], &key_head[nkeys], &key_hip[nkeys]); nkeys++; }
    else if (!strcmp(tag, "shake")) sscanf(line, "%*s %lf %lf %lf %lf %lf", &sh_start, &sh_end, &sh_yaw, &sh_hz, &sh_ramp);
    else if (!strcmp(tag, "run")) sscanf(line, "%*s %d %d %d %511s", &loop, &rate, &scale, out);
  }
  fclose(f);
  fillers_on = lm.crease_fillers;
  set_time(0);
  build(&lm, &bm, scale);
  FILE *o = fopen(out, "w"); if (!o) { fprintf(stderr, "nao abriu %s\n", out); return 1; }
  fprintf(o, "t,dt,solve_us,max_pen_mm,max_kink_deg,max_free_tip_deg,eye_samples,max_dist_m,max_stretch_pct");
  for (int s = 0; s < ns; s++) { const char *tg = is_bang[s] ? "b" : "l"; fprintf(o, ",tip%d_%s_x,tip%d_%s_y,tip%d_%s_z", s, tg, s, tg, s, tg); }
  fprintf(o, "\n");
  static V tips[MAXS];
  double dt = loop == 0 ? 1.0 / physics_hz : 1.0 / rate;
  long nt = (long)llround(duration / dt);
  for (long tk = 0; tk < nt; tk++) {
    double t0 = tk * dt;
    struct timespec a, b; clock_gettime(CLOCK_MONOTONIC, &a);
    tick(t0, dt);
    clock_gettime(CLOCK_MONOTONIC, &b);
    long us = (b.tv_sec - a.tv_sec) * 1000000L + (b.tv_nsec - a.tv_nsec) / 1000;
    metrics(tips);
    fprintf(o, "%.6f,%.6f,%ld,%.4f,%.3f,%.3f,%d,%.5f,%.4f", (tk + 1) * dt, dt, us, m_pen * 1000, m_kink, m_free, m_eye, m_dist, m_str);
    for (int s = 0; s < ns; s++) fprintf(o, ",%.6f,%.6f,%.6f", tips[s].x, tips[s].y, tips[s].z);
    fprintf(o, "\n");
  }
  fclose(o);
  printf("OK %s strands=%d particles=%d ticks=%ld\n", out, ns, np, nt);
  return 0;
}
