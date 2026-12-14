# RELATORIO — aplicação P0–P2 perna titjob (2026-12-14, recuperação pós-restart)

Estado: **scratch, não integrado, sem commit/push/fetch/clone.**
proj-hibana/protegidos intocados. H16 perfeito estacionado, bico pré-tL
(tL rejeitado) e vestido ok preservados (disp peito 0,0 mm; fora da
máscara 0,0 mm). Coordenação: base é o cage_V20_t10 fechado
(`7ccfebeb…`), **sem empilhar GLB de W nem da frente prioridade** —
aquela frente viva aplicou receita própria em paralelo
(`cage_perna_receita.glb` 1296f16e…, virilha max 4,654/p99 perna 1,878
no stack0 dela); esta entrega é a aplicação reconciliada na pasta
designada, para o coordenador escolher/fundir por interface de disco.
Parcial anterior desta pasta era só stub do gerador v3 (BRIEF/front/
passo_fontes) — retomado sem apagar, etapas reais no front.json,
validado `--validar . --estrito` ok, checkpoint kit v3 (biblioteca
única via PYTHONPATH, sem copiar/forkar).

Fontes pinadas (out/fontes.json): diagnóstico RELATORIO
`f7ff2ae33632b046e2803361afaea39f8a09276a3dd614581066fc177fe839f5`,
RECEITA `0eec8e593d88e4b4a479b3c2126ee0b917c810aaec80090de5120955ee6d1449`
(manifesto do diagnóstico 11/11 conferido), cage V20 t10, dict depoisO1
`368e74b4…`, V30 f080 `d8b89d76…`. Referências em REFERENCIAS.md.

## O que foi aplicado (build.py, só pesos body.011 na máscara)
- **P0 partilha linha média**: perfil simétrico suave em x/y — partilha
  central (DEF-spine fundindo pelvis.L/R; matrizes de skinning idênticas
  na pose, diff <1,5e-6, libera slot top-4) + ass mesmo-lado vs coxa
  L/R com split tanh(x/0,05), pelv_share 0,05→0,80 em y com bônus
  posterior. Achado: transferir para pelve pura piora (pelve posada fica
  13 cm atrás da coxa posada na linha média); o certo é a linha média
  acompanhar a média das coxas com fade largo.
- **P1 desempilhar**: render legstack=0 — 9 morphs de coxa a dose 0,
  `protoN_grointopo_a` mantido a 1 (segura a virilha). Pilha removida:
  mediana 25,8 mm / max 54,7 mm na coxa. Variantes stack0,5/1 medidas e
  stack0,5 renderizada para dose do Lucas (não presumida).
- **P2 suavização mascarada**: 25 it λ0,5 perna+virilha dilatada entre
  dois P0, blend 0,5 com o re-perfil, truncamento top-4 só na máscara
  (5.728 verts) e re-medido. Adam direto nos pesos divergiu 2× e foi
  descartado (registrado, não usado).

## Números (max_local, dict depoisO1; out/metricas.json)
| variante | virilha p99/max | perna p99/max |
|---|---|---|
| base stack1 (vigente) | 3,175 / 12,507 | 1,958 / 12,507 |
| base stack0 (só P1) | 3,328 / 9,118 | 2,144 / 9,118 |
| P0 stack0 | 2,367 / 3,008 | 1,979 / 3,008 |
| P0+P2 stack0 | 2,229 / 3,270 | 1,659 / 3,270 |
| **P0+P1+P2 blend stack0** | **2,146 / 2,579** | **1,656 / 3,035** |
| idem stack0,5 | 2,164 / 5,893 | 1,672 / 5,893 |
| idem stack1 | 2,161 / 2,889 | 1,702 / 3,235 |

Portões: virilha max 2,579 <3 ✓; nenhuma aresta da perna >6 ✓ (max
3,035); perna p99 1,656 vs ≤1,65 — **0,006 acima, declarado, não
maquiado**. Largura da perna inalterada 1,163 m (pose é P3, não P0–P2).
Disp vs base posada: perna mediana 3,2 mm, p95 32,0, max 80,5 (virilha).

## Print (Godot real, reimport, 1 Godot neste projeto via guard /proc)
36 renders, 0 SCRIPT ERROR; hide só dress_001*+panties_001* (probe
confere), body_010* nunca oculto. Folhas: V30 lado a lado + frontal/
quarter/perfil/groin/zoom. **V30 f080 sem equivalente direto de perna
inteira** (close de peito) — declarado na folha. Julgamento olhado em
out/julgamento.md: rasgo da virilha some, coxa stack0 mais cheia/redonda
e joelho mais definido; continuam pose larga/sapo, canela fina/pés
virados, centro da virilha fundido, linha rosa na coxa, braços atrás do
tronco. Círculo preto da barriga não aparece nestes prints — frente
própria, não declarar resolvido. Lucas/PC/S25 é o portão final.

## Limites / próximos
- p99 1,656 não fecha o portão 1,65; fechar de vez pede P4 (AUX-knee/
  rótula) ou corretivo de coxa único autorado (P1 completo), não mais
  suavização (40–80 it piora o top-4).
- Fusão pelvis→spine vale nesta pose/cage; em poses com sway de quadril
  pelvis.L/R podem divergir — re-medir antes de reusar fora da titjob.
- Dose final da pilha (0 / 0,5 / 1) é do Lucas no print; stack0,5 tem
  max 5,893 (um morph da pilha reabre a costura) — recomendo stack0.
- P3 estreitar pose e P5 canela/pé seguem abertos (receita).

## Aprendizado durável
A costura da virilha rasga frente-trás, não só L/R: a pelve posada fica
atrás e a coxa posada vai à frente; partilha simétrica precisa de fade
largo em y com a linha média seguindo a média das coxas, e o top-4 é o
gargalo real (partilha simétrica pede 6 ossos; fundir ossos de matriz
idêntica libera slot sem mudar a pose).

## Hashes integrais (saídas; manifesto confere)
```
45864990ceeb157ca68749f7ff461ec887c510ff24f8e41f2f5fe442c82b4a8c  BRIEF.json
5bd00780ef16fd5e9235ff4522e873aabeb362e9dc6697fcefa050510fa49516  front.json
d8bb4d39c33871b5f8662ca70dad12b0c4924a67985307a17422a3578120277f  REFERENCIAS.md
ba13c786ddaed16543c7a012d0b1002a4de362d9e017a201a614f540ccd09958  build.py
bb7a6002361ccaab3a9cd8e23934ebd834c8942776c7cdeb2c3c16d0ce52065b  run_godot.sh
cfaa3876a5115de9fc4352ca7a661ca2beb1d1af2e32dbcb9a4bac66995ea00f  make_sheets.py
f61ed037fbdebbf4a6998c125c23e2480289be10f3a6eec758a3b205a142c56a  scripts/passo_fontes.py
9e4ac67da20b948c6e621d0b121b059af05168d49647ea49e7872c02862b990c  out/fontes.json
6c49236e9b4abd563e50c3ba588078fbf5c0dcc530a404da452819de15260e21  out/metricas.json
5ed220983cede9c174ac68c1cee27e462b01466ca45da366852282d9d2de8b17  out/julgamento.md
92fb357367d6ae4250862702e88d8ce4af02954e606dd432a57cfdd9c3cee20b  proj/cage_perna_p012.glb
a2997240f67daf2528bd49992bfa0b72aa6844ac4eac53794527cd31bd9f543d  sheets/folha_perfil_virilha_aplicacao.png
0c6e3aa7bbabf08f026bac0081015a04574f147d8e4243d0f1d9e472360c78c5  sheets/folha_v30_perna_aplicacao.png
41d7a53067bd0c0bb6e71631757e9d8f57b0edda24fc9e2670a946f798dd3fff  sheets/folha_zoom_pernas_aplicacao.png
8c51c70c8ac0be01520c5eae25f8f2d94754712fe1f839450d3ad06e954b9a18  renders/A_p012_front.png
86e8effa01339ad3b162f6b7dc7411d3058ebca52a80bd969081b3f3b5817436  renders/A_p012_groin.png
```
RELATORIO.md/MANIFESTO.sha256: hash no manifesto (`sha256sum -c`).
Plano final do checkpoint no relato ao pai.
