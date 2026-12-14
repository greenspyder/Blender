// Rasterizador mínimo (z-buffer, interpolação linear de atributos) para o sandbox.
// Projeção ortográfica feita fora (Python): aqui chegam x,y em pixels e z = profundidade (menor = mais perto).
// cull: 0 = nenhum, 1 = descarta triângulos com área assinada <= 0 (CW na tela).
#include <math.h>
#include <float.h>

void rasterize(const float *v, int nv, const float *attr, int k,
               const int *tris, int nt, int W, int H, int cull,
               float *depth, float *out, int *triid)
{
    (void)nv;
    for (int i = 0; i < W * H; i++) { depth[i] = FLT_MAX; triid[i] = -1; }
    for (int t = 0; t < nt; t++) {
        int i0 = tris[3*t], i1 = tris[3*t+1], i2 = tris[3*t+2];
        float x0 = v[3*i0], y0 = v[3*i0+1], z0 = v[3*i0+2];
        float x1 = v[3*i1], y1 = v[3*i1+1], z1 = v[3*i1+2];
        float x2 = v[3*i2], y2 = v[3*i2+1], z2 = v[3*i2+2];
        float area = (x1 - x0) * (y2 - y0) - (x2 - x0) * (y1 - y0);
        if (area == 0.0f) continue;
        if (cull && area <= 0.0f) continue;
        float inv = 1.0f / area;
        int minx = (int)floorf(fminf(x0, fminf(x1, x2)));
        int maxx = (int)ceilf (fmaxf(x0, fmaxf(x1, x2)));
        int miny = (int)floorf(fminf(y0, fminf(y1, y2)));
        int maxy = (int)ceilf (fmaxf(y0, fmaxf(y1, y2)));
        if (minx < 0) minx = 0; if (miny < 0) miny = 0;
        if (maxx > W - 1) maxx = W - 1; if (maxy > H - 1) maxy = H - 1;
        for (int py = miny; py <= maxy; py++) {
            float sy = py + 0.5f;
            for (int px = minx; px <= maxx; px++) {
                float sx = px + 0.5f;
                float w0 = ((x1 - sx) * (y2 - sy) - (x2 - sx) * (y1 - sy)) * inv;
                float w1 = ((x2 - sx) * (y0 - sy) - (x0 - sx) * (y2 - sy)) * inv;
                float w2 = 1.0f - w0 - w1;
                const float e = -1e-6f;
                if (w0 < e || w1 < e || w2 < e) continue;
                float z = w0 * z0 + w1 * z1 + w2 * z2;
                int idx = py * W + px;
                if (z >= depth[idx]) continue;
                depth[idx] = z;
                triid[idx] = t;
                const float *a0 = attr + (long)i0 * k, *a1 = attr + (long)i1 * k, *a2 = attr + (long)i2 * k;
                float *o = out + (long)idx * k;
                for (int c = 0; c < k; c++) o[c] = w0 * a0[c] + w1 * a1[c] + w2 * a2[c];
            }
        }
    }
}
