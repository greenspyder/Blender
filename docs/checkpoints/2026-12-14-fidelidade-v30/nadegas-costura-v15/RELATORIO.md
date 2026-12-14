# Costura nádegas v15 — saia fairing da dobra + tom dos domos (scratch, sem commit/push/integração)

Frente Fidelidade V30 / Corpo Redondo, Godot 4.7.2, versão **0.0.10**
(não 0.1/0.2; baixa prioridade de render, `nice -n 10`). Scratch
`~/workspace/scratch/nadegas-costura-v15-2026-12-14/` nascido pelo
gerador checkpoint v3 (`gerar_frente_v3.py --nome
nadegas-costura-v15-2026-12-14 --tipo corpo --destino ... --raiz
~/workspace/scratch`, `--validar --estrito` ok, biblioteca única via
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`,
nunca fork; plan/run/mark, nunca editar checkpoint/DONE/BRIEF/front à
mão após olhar). A VM reiniciou no primeiro render: a retomada pulou
fontes/build por hash e refez só render/folha — checkpoint provado ao
vivo nesta frente. `game15/` cópia do `game14` (1229 arquivos), `.scn`
do `hibana.glb` 01:10 UTC mais novo que o GLB 00:56 UTC, sem reimport;
um Godot no projeto conferido via `/proc` cwd antes de cada render.
Base v14 fechada por hash (`scripts/passo_fontes.py`): RELATORIO
`0baa6439…`, folha `b8219f02…`, stats `00e75572…`, spec ass d55
`79a72e6d…`, MANIFEST `c2e8ebd7…`, checkpoint `06dbdd82…`, DONE
`db0a68b8…`. Coordenação pelve/panties/peça/unificado **por
receita/hash, sem empilhar**; H16 perfeito não iterado, tL
rejeitado/vestido ok preservados; protegidos intocados, nada
integrado/commitado/pushado, dose não decidida (sweep d40/d55/d70).

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma
pose/enquadramento do vídeo ou declarar sem equivalente direto; print
isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

V30 f077 na folha **sem equivalente direto de enquadramento** (rótulo
na célula); nada homologado no aparelho. Hide normativo somente
`dress_001*`+`panties_001*`, nunca `body_010*` fora do DIAG rotulado:
logs ass/ride v15
`hidden=["dress_001"] hide_counts={"dress_001*":1,"panties_001*":0,"body_010*":0}`,
renders DONE, 0 SCRIPT ERROR. **`panties_001*` ausente na cena
(probe = 0)** — declarado. DIAG separado (`body_010` oculto, rotulado)
só para identificar saia × shell.

## Diagnóstico (medido)

Tris restaurados v14: 71% centrais (|x|<35), normal posada mediana
nz=−0,16 (superfície interna) — é isso que lia facetado/jagged com
triângulos de lineart (outline de profundidade screen-space).

Referências: fairing Taubin λ/μ sem shrinkage
(https://cstopics.com/encyclopedia/graphics/geometry-processing/mesh-algorithms/mesh-smoothing-laplacian-taubin);
dobra glútea/loops e vertex-color albedo via v14 (Reallusion CC Body
Topology Guide; docs Godot SpatialMaterial).

## Método v15 (`canal_v15.py`; geometria do patch = v14 intacta)

1. **Saia de patch sobre a dobra:** grade suave 39×14 (546 verts, 988
   tris) x[−114,114], do underside dos domos (y≈84, z amostrado do
   patch +0,2mm) à dobra (y 16 centro → 40 lados, z amostrado do shell
   mantido +2mm), perfil côncavo (vinco perto da base), fairing Taubin
   24×(0,45/−0,48) com bordas pinadas. Teto de clearance: nenhum
   vértice entra no cilindro do canal (dist_eixo ≥ D/2+2 onde
   taper≥0,3). Saia igual base/aberto (delta 0 ⇒ `max_local` da saia
   0), shade feather até 0,88 na base/laterais, normais da grade
   suavizadas, rest resolvido por skinning inverso (erro máx 0,000mm).
2. **Filtro dos restaurados:** removidos os que furam a saia (qualquer
   vértice, v15c), centroide acima dela ou internos (nz<−0,2) no
   domínio: 315/357 (d40), 293/337 (d55), 285/334 (d70) removidos.
3. **Tom domos:** shade interior 0,85→0,79 (borda 1,0 exato via
   feather), sulco 0,46/15mm→0,52/17mm, AO dobra 0,18→0,22; normais
   bilaterais 16×0,35 (limiar 0,10) protegendo o sulco (|x|<22).
Rodadas: v15a banda pálida (shade saia 1,0) → v15b 0,88/offset
0,2/ponta mais baixa; v15c filtro por vértice (polígonos pálidos
ficaram ⇒ não eram restaurados furando).

## Números (`out/stats_v15.json`; patch inalterado ⇒ gates = v14)

| D | `max_local` patch/parede | gap | clearance | interpen. | saia clearance | restaurados removidos |
|---|---|---|---|---|---|---|
| 40 | 0,352 / 0,278 | 1,185×D | +0,21 | 0,0 | +2,00 | 315/357 |
| 55 | 0,259 / 0,259 | 1,185×D | +0,20 | 0,0 | +2,00 | 293/337 |
| 70 | 0,290 / 0,236 | 1,185×D | +0,24 | 0,0 | +2,00 | 285/334 |

Domos/sulco posados = v14 (geometria intocada). Shade mediana
0,786/0,779/0,765; normais med 3,0–3,3°/p95 9,8–11,1°. Ride spec
idêntica à v11C/v14 (sha256
`41b043a7eb6afa1769f874ee347b6cf94f25c540a98dcc25eb6806968b66cf5c`),
close diff média **0,0**. Ass diff média vs v14: close 8,86, costas
3,80 (mudou de verdade, só dobra/tom). Limite: rest específico da
pose ass; driver contínuo depois (futuro, não presumido).

## Leitura visual (folha `sheets/folha_costura_v15.png`, olhada)

- **Ass: avanço real, NÃO fecha.** Dobra central muito menos jagged
  (saia contínua com vinco), domos mais tan/lisos, sulco mais
  legível, sweep consistente, blend0 fechado legível, perfil sem
  regressão nova. Mas: (a) polígonos pálidos planos no centro
  inferior persistem (saia central achatada pelo teto de clearance
  e/ou shell mantido, claro contra os domos); (b) spike pequeno na
  ponta central e triângulos de lineart laterais na coxa (shell fora
  do domínio) permanecem; (c) domos ainda com brilho especular
  manchado vs tan liso do V30 f077 (sem equivalente direto).
- **Ride: preservada exata** (diff 0,0). Rosto sem regressão visível.
- **Veredito v15: dobra suavizada e tom melhor com gates verdes nos
  3 diâmetros e ride diff0 — mas o centro inferior ainda não lê
  dobra lisa do V30. Não integrar.** Próxima alavanca: shade/normal
  da saia central (AO do piso do canal, sem achatar pelo teto) ou
  saia seguindo superfície original amostrada em 2D; depois driver
  contínuo.

## Artefatos

Manifesto em `MANIFEST.sha256` (verificável com `sha256sum -c`, exclui
`game15/` cópia e caches). Reproduz: `python3 -u canal_v15.py`;
renders `./run_godot.sh`; folha `python3 folha_v15.py` sha256
`8ffa4d463eb81afdc9aa8403799d32b12ba65a01bfcdfc6c8c4650dd09bc9d7e`.
Stats sha256
`95a4c2c1adf0d3cdc76d77553502160d2f0bf649c3ce3dc3c965edc0f88dc2ea`;
spec ass d55 sha256
`8e3db45d2d98d6c3b515610f58069522a09e9dcdb9f4e45775a3bc9140948a25`.
Checkpoint: BRIEF/front validados estrito, plan/run/mark registrados
(incl. retomada pós-reinício da VM).

## Aprendizado

1. Saia fairing cobre a dobra facetada sem tocar domos/gap/clearance
   (teto de cilindro + delta 0) — fechar com superfície autorada
   suave lê melhor que restaurar topologia interna.
2. Shade da saia não pode ir a 1,0 na base: ela encara a luz e lê
   banda pálida mesmo com o shell em 1,0 — casar por leitura, não
   por valor.
3. Polígonos pálidos centrais não eram tris furando (filtro por
   vértice provou): o teto de clearance achata o piso central da
   saia e ele especulariza claro — próxima dose é AO/normal ali, não
   mais filtro.
4. Checkpoint kit v3 sobreviveu a reinício real da VM nesta frente
   (skip por hash, refez só o aberto).
