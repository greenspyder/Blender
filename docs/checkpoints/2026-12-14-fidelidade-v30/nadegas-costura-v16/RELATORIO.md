# Costura nádegas v16 — AO/normal saia central + apron + spike (scratch, sem commit/push/integração)

Frente Fidelidade V30 / Corpo Redondo, Godot 4.7.2, versão **0.0.10**
(não 0.1/0.2; baixa prioridade de render, `nice -n 10`, 2 rodadas).
Scratch `~/workspace/scratch/nadegas-costura-v16-2026-12-14/` nascido
pelo gerador checkpoint v3 (`gerar_frente_v3.py --nome
nadegas-costura-v16-2026-12-14 --tipo corpo --destino ... --raiz
~/workspace/scratch`, `--validar --estrito` ok, biblioteca única via
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`,
nunca fork; plan/run/mark, nunca editar checkpoint/DONE/BRIEF/front à
mão após olhar). `game16/` cópia do `game15` (1229 arquivos, harness
+`shell_shade`), `.scn` do `hibana.glb` 01:10 UTC mais novo que o GLB
00:56 UTC, sem reimport; render 19:14 UTC mais novo que spec 19:13
UTC; um Godot no projeto conferido via `/proc` cwd antes de cada
render, nunca `pkill` amplo. Base v15 fechada por hash
(`scripts/passo_fontes.py`, DONE corrigido
`118f02116a9b037df90475b3fa646902e13e1ab10693d9070e0a2f11841c37bb`):
RELATORIO `d26cf697…`, folha `8ffa4d46…`, stats `95a4c2c1…`,
julgamento `a47fec73…`, MANIFEST `6bb91a6d…`, checkpoint
`03612911…`. Coordenação pelve/panties/peça/unificado **por
receita/hash, sem empilhar**; H16 perfeito não iterado, cap/bico tL
rejeitado/vestido ok preservados; protegidos/`proj-hibana` suja HEAD
`f483e6f975da6eca880dbb3de73fb5395dd85051` intocados, nada
integrado/commitado/pushado, dose não decidida (sweep d40/d55/d70).

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma
pose/enquadramento do vídeo ou declarar sem equivalente direto; print
isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

V30 f077 na folha **sem equivalente direto de enquadramento** (rótulo
na célula); nada homologado no aparelho. Hide normativo somente
`dress_001*`+`panties_001*`, nunca `body_010*` fora do DIAG rotulado:
logs ass/ride v16
`hidden=["dress_001"] hide_counts={"dress_001*":1,"panties_001*":0,"body_010*":0}`,
renders DONE, 0 SCRIPT ERROR. **`panties_001*` ausente na cena
(probe = 0)** — declarado. DIAG separado (`body_010` oculto, rotulado)
só diagnóstico.

## Diagnóstico separado (medido offline sobre spec v15, d55)

1. **Polígonos pálidos:** não é shell furando a saia (kept_orig no
   domínio furando dz>−1: **0** no d55; 2 laterais d40/d70) nem a
   saia (shade central mediana 0,49, teto de clearance achata mas
   escurece). É o **apron central shade=1,0** forçado na v15 (21
   verts |x|<40, y30–110, z med 130,5; 44 tris apron_patch centrais,
   shade med 0,988, normal fn_z med −0,56) + **borda inferior do
   patch core** feather→1,0 (verts |x|<40, y50–70 shade med 0,941,
   z~138 protrudindo posterior à saia z~125–129).
2. **Spike:** restaurados mantidos abaixo da saia (centroide y<10,
   |x|~0, z 33–102, 10 tris d55), fora do domínio do filtro v15.
   Atrás: shell original baixo (85 tris) + vestido.
3. **Lineart lateral:** restaurados fora da saia (|x| 116–127,
   y55–69, 8 tris) + tris grandes do shell da dobra da coxa
   (fn_z~−0,9). Outline de profundidade: AO/normal não apaga;
   remover restaurado lateral abriria buraco na coxa.

## Método v16 (`canal_v16.py`; geometria patch/saia = v15 intacta)

AO apron central gaussiano (v16a 0,42 → v16b **0,55**, shade mín
0,468, feather p/ 1,0 lateral/alto) + normal apron inclinada p/
baixo-posterior 0,5; teto de shade da borda inferior do core
0,58→0,92 subindo com y (16 verts d55, domos/sulco y≥85 intactos,
bn do core **exato v15** na v16b); saia piso central 0,24→0,40,
borda 0,88→0,80, normal central inclinada p/ posterior 0,35 onde
achatada pelo teto de clearance; spike removido (11 restaurados
y<22, |x|<35, nos 3 D); `shell_shade` 0,90 em 15 verts laterais
(harness game16). Ride = spec v15 intacta. Driver contínuo só
depois, como desenho medido — não nesta frente.

## Números (`out/stats_v16.json`; geometria intacta ⇒ gates = v15)

| D | `max_local` patch/parede | gap | clearance | interpen. | spike remov. | lateral mantidos |
|---|---|---|---|---|---|---|
| 40 | 0,352 / 0,278 | 1,185×D | +0,21 | 0,0 | 11 | 8 |
| 55 | 0,259 / 0,259 | 1,185×D | +0,20 | 0,0 | 11 | 8 |
| 70 | 0,290 / 0,236 | 1,185×D | +0,24 | 0,0 | 11 | 8 |

Luminância close d55 (região slab × saia): v15 149,7 × 106,0
(gap 43,7) → v16a 131,1 × 118,3 → **v16b 125,2 × 118,1 (gap 7,1)**.
Ass diff média vs v15: close 2,70, costas 0,97. Ride spec idêntica
à v11C/v15 (sha256
`41b043a7eb6afa1769f874ee347b6cf94f25c540a98dcc25eb6806968b66cf5c`),
close diff média **0,0**.

## Leitura visual (folha `sheets/folha_costura_v16.png`, olhada, 2 rodadas)

- **Ass: avanço real, NÃO fecha.** Slabs casaram o tom da saia
  (não mais pêssego-pálido), spike grande sumiu sem buraco, domos/
  sulco/sweep/blend0/perfil preservados. Mas: (a) slabs ainda leem
  placas planas com aresta — forma geométrica do apron/borda, AO
  esgotou; (b) notch pequeno com outline no centro inferior;
  (c) diamantes de lineart laterais inalterados; (d) especular
  manchado dos domos vs V30 f077 (sem equivalente direto).
- **Ride: preservada exata** (diff 0,0). Rosto sem regressão visível.
- **Veredito v16: AO/normal fechou o tom e o spike com gates verdes
  nos 3 diâmetros e ride diff0 — mas o piso central ainda não lê
  dobra lisa do V30. Não integrar.** Próxima alavanca geométrica:
  apron central recolhido atrás da saia / saia subindo sobre a borda
  do patch (sem reabrir flap/buraco), extensão lateral da saia p/
  diamantes, depois driver contínuo. Decisão pendente: dose/forma
  dessa geometria e julgamento Lucas/PC/S25 (portão final).

## Artefatos

Manifesto em `MANIFEST.sha256` (verificável com `sha256sum -c`,
exclui `game16/` cópia e caches). Reproduz: `python3 -u canal_v16.py`;
renders `./run_godot.sh`; folha `python3 folha_v16.py` sha256
`63aeb527a52ff8fe8947caa1d9274b0e48a8a6affd58212b117973477f5285aa`.
Stats sha256
`7a817d5a7e1824e3d13215b323377051b081bfe16a2fde957447cc4b7200786a`;
spec ass d55 sha256
`1e92554fa7386faf6a4c6533653e177a4be2a34df0aa3faeeede4800a1134b70`;
julgamento sha256
`f62f5c6f244b88e9c37e3b56b5596d73104c142ad5d8e4f6588e6d1b7a6e13b9`.
Checkpoint: BRIEF/front validados estrito, plan/run/mark registrados
(2 rodadas build/render/folha; retomada por hash provada).

## Aprendizado

1. Slab pálido não era a saia achatada pelo teto de clearance: era
   apron shade 1,0 + feather da borda — diagnosticar por categoria
   de tri/shade antes de dosar AO na superfície errada.
2. AO casa tom (gap de luminância 43,7→7,1) mas não apaga aresta
   geométrica nem outline de profundidade: slab e diamante lateral
   são geometria/depth, próxima dose é forma, não shade.
3. Recalcular bn de todos os verts via A não-ortogonal deriva o
   especular dos domos (v16a lum +11,7): preservar bn exato fora da
   região editada.
4. Filtro de restaurados precisa cobrir abaixo da saia (spike) sem
   tocar lateral (buraco na coxa): critério por zona, não global.
