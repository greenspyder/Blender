# Costura nádegas v13 — forma autorada no frame posado + inversão do skinning (scratch, sem commit/push/integração)

Frente Fidelidade V30 / Corpo Redondo, Godot 4.7.2, versão **0.0.10**
(não 0.1/0.2). Scratch `~/workspace/scratch/nadegas-costura-v13-2026-12-14/`
(`game13/` cópia do `game12`, `.scn` do `hibana.glb` 01:10 UTC mais novo
que o GLB 00:56 UTC, sem reimport; um Godot no projeto conferido via
`/proc` cwd antes de cada render, nunca pkill amplo). Base v12
RELATORIO sha256
`0b6d1d1e386d71ddb8f074f8ec4b7ff2f647ff4f9cf5302ee1277b135f4d32fc`,
folha v12 sha256
`0f112b3a3a1e35182f15e5401b86caca59b92325efd04a846817186c93332750`.
`proj-hibana`/protegidos intocados, nada integrado, checkpoint
commitável mas **não commitado**, dose não decidida (sweep d40/d55/d70).

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

V30 f077 na folha **sem equivalente direto de enquadramento** (rótulo
na célula; f077 = dois domos redondos separados por sulco curvo, pico
baixo-central); nada homologado no aparelho. Hide normativo somente
`dress_001*`+`panties_001*`, nunca `body_010*` fora do DIAG rotulado
separado: logs ass/ride v13
`hidden=["dress_001"] hide_counts={"dress_001*":1,"panties_001*":0,"body_010*":0}`,
renders exit 0 DONE, 0 SCRIPT ERROR. **`panties_001*` ausente na cena
(probe = 0)** — declarado, não é falha de hide.

## Diagnóstico que mudou a alavanca (medido)

Patch v12 posado (frame DEF-spine, mm): picos z 132,7/155,9 assimétricos,
sulco z 18,2, mediana z 93 — a superfície original posada tem z95
195–203 na região dos domos. Ou seja: o patch autorado em rest pousava
**~50 mm abaixo da superfície** (cratera), e o amassado era o skinning
da pose extrema dobrando a grade (laplaciano posado mediano 4,0 mm numa
grade de ~4 mm). Dosar rest não fecha isso; a v13 autora a forma já
posada, como a v12 recomendou.

Referências (pesquisa antes de construir): Blender Studio, pose shape
keys — esculpir o corretivo sobre a malha deformada, delta = bonito −
deformado (https://studio.blender.org/blog/rig-with-shape-keys-like-never-before/);
delta mush (Mancewicz et al. 2014) — suavizar o skinned e repor o
detalhe, regularização sem amassar (https://algorithm.tamnd.com/delta-mush/);
hyperspectral inverse skinning (Liu et al. 2020) — inversão de LBS como
problema regularizado (https://cragl.cs.gmu.edu/hyperskinning/).

## Método v13 (`canal_v13.py`, só ass; ride = v11C intacta)

Topologia/pesos v12 mantidos. Alvo posado (frame DEF-spine) sobre a
grade verdadeira (px,py) do v11 reconstruída: dois domos gaussianos
(picos x=±58, y=105, z≈200 calibrado no z95 original), sulco/canal
desenhado (gap 1,185×D, perfil U + arco do cilindro, abertura lateral
dx, lift anti-cratera), base fechada com preenchimento do sulco,
feather para a superfície original posada na borda, avental tuck.
ARAP-lite **no espaço posado** (cap de razão de aresta, smoothing
intercalado leve, enforcement de clearance, piso anti-cratera).
Inversão por vértice `rest = A⁻¹(alvo − t)`, `A = Σ w_b M_b`
(cond p50 1,79 / p95 4,13 / máx 4,35 — bem condicionada), com
regularização leve (suavizar só a alta frequência da correção) +
re-projeção iterada até erro posado p95 ≤0,04 mm. Normais do alvo
posado levadas ao rest por `Aᵀ`. Oclusores mantidos removidos contra
o patch v13 posado (138 tris no d55, incl. 71 do flap inferior).

Rodadas rejeitadas com números: (1) regularização forte (suavização
24×0,45) destruiu a correção de ~50 mm — erro posado p95 6,95 mm,
`max_local` 3,73, clearance −8,58; (2) coordenadas materiais tiradas
do frame do spec misturavam `z_base` no eixo y e ondulavam a grade —
laplaciano do alvo 4,23 mm antes do ARAP; (3) ARAP agressivo
(cap 1,18, move 26 mm, 4000 iter) amassou o alvo (lap 4,5 mm).

## Números (posados, re-skinning do rest invertido; `out13/stats_v13.json`)

| D | `max_local` patch/parede | gap | clearance | interpen. | min_dz domo | picos z | sulco z | lap posado |
|---|---|---|---|---|---|---|---|---|
| 40 | 0,352 / 0,278 | 1,185×D | +0,21 | 0,0 | +0,19 | 201,6/201,6 | 140,5 | 3,85→0,81 |
| 55 | 0,259 / 0,259 | 1,185×D | +0,20 | 0,0 | +0,19 | 203,8/203,8 | 148,4 | 4,00→0,84 |
| 70 | 0,290 / 0,236 | 1,185×D | +0,24 | 0,0 | +0,19 | 205,7/205,7 | 162,4 | 4,18→0,80 |

Base (blend0) d55: picos 198,2/198,2, sulco 166,3. Erro da inversão
(base e aberto, interior): p50 0,01 / p95 0,04 / máx 0,13 mm — a
inversão **não** é o limite. Limite honesto: o rest invertido fica
longe do rest v12 (deslocamento mediano 104 mm, p95 281 mm) — é um
corretivo específico desta pose; fora dela (outras poses/blend
intermediário sem driver de pose) a forma não está provada e tende a
quebrar. Integração exige driver/gating por pose ou a reconstrução
limpa; não presumir dose nem generalização.

## Leitura visual (folha `renders13/folha_costura_v13.png` 1920×2634, olhada)

- **Ass: avanço real, NÃO fecha.** Os dois domos agora sobem à
  superfície, leem separados com sulco sombreado no costas/close
  (diff média vs v12: close 11,05, costas 6,79 — mudou de verdade) e
  o centro não é mais a cratera amassada da v12. Mas: (a) flap
  inferior central com borda escalonada persiste abaixo dos domos
  (avental/costura expostos onde não há shell mantido por cima —
  DIAG confirma que não é `body_010*`); (b) patch mais claro e com
  manchas especulares vs domos mantidos tan — tom/material não fundem;
  (c) sulco ainda mais fraco que o do V30 f077 (sem equivalente
  direto) e domo esquerdo com mancha. Sweep d40/d70 consistente,
  perfil sem regressão visível nova, blend0 com sulco fechado legível.
- **Ride: preservada exata.** Spec v11C intacta (sha256
  `41b043a7eb6afa1769f874ee347b6cf94f25c540a98dcc25eb6806968b66cf5c`,
  idêntica à do v11); close diff média **0,0** vs v11C e costas 0,0
  vs v12.
- **Veredito v13: a direção posada+inversão funciona e é estável
  (erro ≤0,13 mm, gates todos verdes nos 3 diâmetros), os domos
  separam, mas o visual da ass ainda não fecha (flap inferior, tom,
  sulco). Não integrar.** Próxima alavanca: costura inferior de verdade
  (domínio do patch estendido até a dobra com topologia própria, sem
  avental exposto) + material/tom do patch casado ao corpo; depois
  driver de pose para o corretivo.

## Artefatos

Manifesto integral em `MANIFEST.sha256` (verificável com
`sha256sum -c`). Reproduz: `python3 -u canal_v13.py` (gera
`out13/spec_{ass,ride}_d{40,55,70}.json` + `stats_v13.json`);
renders `./run_godot.sh` (ass+ride v13, logs
`logs/render_{ass,ride}_v13.log`); folha `python3 folha_v13.py`
sha256 `87c298c1b83438692376d2aa7eb5dda2212908ee8ceecf260c14c2f84a3badba`.
Spec ass d55 sha256
`056794f5cc90a708249f90989b3c61d36e64ec1f31bd3109b334740c03a35229`.

## Aprendizado

1. Autorar em rest para pose extrema é o teto: o patch pousava 50 mm
   abaixo da superfície; alvo posado + inversão resolve a posição com
   erro de centésimos de mm porque A é bem condicionada (cond máx 4,35).
2. Regularização de inversão tem de ser leve e de alta frequência —
   suavizar a correção inteira apaga justamente o lift que importa.
3. Coordenada material tem de vir da grade autorada, não de um frame
   que mistura eixos (y contaminado por z ondulou tudo).
4. ARAP sem smoothing intercalado dobra a superfície mantendo
   comprimento de aresta — `max_local` verde não é superfície lisa;
   laplaciano posado é o termômetro (4,0 → 0,84 mm).
5. Avental tuck só esconde onde há shell mantido por cima; na borda
   inferior exposta ele vira o flap — costura inferior precisa de
   domínio/topologia, não de tuck mais fundo.
