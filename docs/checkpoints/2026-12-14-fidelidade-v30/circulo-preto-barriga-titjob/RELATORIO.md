# Círculo preto na barriga titjob — identificado e ajustado em scratch (Hibana 0.0.10 rumo 0.1, NÃO 0.2, dose NÃO decidida)

Scratch `~/workspace/scratch/circulo-preto-barriga-titjob-2026-12-14/`, sem integração/commit/push; proj-hibana/protegidos intocados. Checkpoint automático desde o nascimento (biblioteca única `infra-checkpoint-frentes`, sem copiar/forkar; `BRIEF.json` = brief, `front.json` = spec). Godot 4.7.2 Xvfb opengl3, projeto scratch próprio, janela livre conferida via `/proc` (load + nº de Godots), um Godot neste projeto, import exit 0, 27 renders DIAG + 24 renders fix, 0 SCRIPT ERROR.

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Pergunta (Lucas, 2026-12-14 13:45 BRT): “Entenda o que é esse círculo preto na frente da barriga dela na pose titjob tambem pra ajustar”. Peito H16 perfeito estacionado (não iterado; gate do ajuste fora dele, abaixo), cap/bico tL/tM rejeitados e bico pré-tL intocados, vestido ok/intocado.

## O que é

A mancha circular escura difusa no centro da barriga, abaixo das mãos, nas frontais titjob do squeeze v25/v26. **Causa provada: sombreamento direcional de um dent geométrico largo do umbigo modelado no cage** (`5d7bb3dd6a8bc3b2be8039f0752f485b3040c244ad47f5b708a1528229a41e62`), lendo como círculo preto na pose titjob. Eliminações medidas (mesma pose/câmera, DIAG rotulado):

- Não é objeto/decal/textura/vertex-color: pele `body.011` é prim única `skin.001`, sem textura e sem `COLOR_0`; imagens do GLB são só olhos/cílios/rosto.
- Não é sombra da peça/mãos dele nem AO do shader: presente no OFF do squeeze (peça/mãos ocultas, indent dose 0 ⇒ AO=0) e na baseline desta frente sem peça/mãos dele/cap.
- Não é morph, shelf, subdiv nem casaco: persiste em `morph_torso0`, `morphs0`, `shelf0`, `sem_shader`, `sem_subdiv` e `diag_sem_body010` (DIAG rotulado; normativo esconde só `dress.001*`+`panties.001*`, 11/pose, 0 `body.010`).
- **Some em `ambiente_so`** (sem luz direcional) — assinatura de sombreamento de geometria/normais.
- O termo `belly` do shelf (−6 mm) amplifica (frontal sem shader 1684 px escuros × base 2178), mas desligá-lo sozinho não resolve (`fix_sembelly`: 6634 px no zoom barriga × 6438 antes).
- `com_sombra` (sombra da key) gera acne/blobs e estoura exposição — artefato separado, já reprovado na v21 do squeeze; nas variantes limpas a sombra da key ficou desligada e isso está declarado.
- Não é o disco pálido do patch de umbigo da barriga v7 (eliminado no v8 zD/zE via patch 32×44 mm/ring0/blur/alpha BLEND): objeto e base diferentes. Barriga v9, unificado v11 e squeeze v26 estavam em curso no disco — não usados como fonte fechada nem empilhados; coordenação é re-medir a receita na base que fechar.

V30 f_080/f_083: parcial forte (close de torso; umbigo não visível no frame). Zoom de barriga e perfil: **sem equivalente direto** no V30, declarado nas folhas.

## Ajuste (antes × depois)

Receita em `proj/squeeze_fix.gdshader` (cópia do shader squeeze v26 + 3 uniforms): gaussiana centro (0, 0,440 m) sigma x42/y50 mm, gate z 20–60 mm, y<0,50–0,56 — peito/H16 fora do gate (`max_local` metade superior frontal vs antes = 0,0 nas variantes fill/flat; disp do fill em y≥0,56 é 0).

| variante | px escuros zoom barriga | px escuros frontal | max_local barriga/frontal vs antes |
|---|---|---|---|
| antes (base) | 6438 | 2178 | — |
| fill4 / fill7 / fill10 mm | 5548 / 4954 / 4345 | 2095 / 2032 / 1973 | 0,009–0,024 |
| fill10 + flat0,5 | **713 (−89%)** | 1949 | 0,100 / 0,077 |
| flat0,7 | 471 | 2021 | 0,122 / 0,091 |
| fill7 + flat0,7 | **245 (−96%)** | 2106 | 0,126 / 0,096 |

Preencher o dent (`navel_fill`) só reduz; **achatar a normal no dent (`navel_flat`, blend para (0; 0,18; 1)) é o que mata o círculo**, sem mover silhueta/perfil de forma visível. Ressalva: flat0,7 apaga o umbigo junto (barriga lisa no zoom); flat0,5 mantém sombra suave de dent. `max_local` é mudança localizada intencional abaixo do gate 0,30, não PASS de fidelidade.

**Decisão pendente do Lucas (não presumida):** dose flat0,5 × flat0,7 (× nenhuma) nesta receita de shader, ou caminho definitivo pelo patch/fenda da barriga v8/v9 incorporado ao unificado (dose zD/zM/zE e D2 abertos nas frentes donas), re-medindo lá. Lucas/PC/S25 portão final.

## Folhas (olhadas por mim)

- `sheets/folha_diag.png` sha256 `67c264c7ceeca4d5d98333a85d7b41df9278465f4006587b1a0cb2ed4864350d` — 9 variantes × barriga/frontal + perfil.
- `sheets/folha_v30_lado_a_lado.png` sha256 `4fa2775bbac6473d449b095017ddd7a59bd01eb30217132bca67d4a041bbe6de` — antes × V30 f_080/f_083 parcial.
- `sheets/folha_fix.png` sha256 `277cbf30f0762bdfe43d52cd56a339c0726b0f42b1305f4bff6da4efc7fc0bee` — antes × 8 ajustes barriga/frontal/perfil + V30.
- `sheets/crop_antes.png` sha256 `5b8d431f060d6c835001a0f2553b2606fdfc3f66ecd58200816a05d723a6616c`.

Hashes completos: `BRIEF.json` `6f030cb0a66092f92cf99f0abbb8b90355181f66c71da77ad6c90200c4ae338b`; `front.json` `d5660cc027943f686d467297e1ed3c12ce635624fd7954fb50a18bda63612fc5`; `out/diag_offline.json` `d2502aa9694da91ea5ed161c391ab9a78a965e69b0e5c553ac8455d2cb0b2a1d`; `out/metricas.json` `69de173023497a6f37bdfbdc6a1bb5a98f5069f3a5380fd72df8405688e8cc8f`; `out/metricas_fix.json` `b66d782edab3957e6f8838d4c02fd9166b812a256aaaf019e02e2fe46c6babef`; `out/julgamento.md` `c5476b1146ed20554881b35e86fe2098d17f02a9fb431e40dead11ff9f2da6f4`; `proj/squeeze_fix.gdshader` `14b87dab117d5e3ac56cf9025ee02a344c1eb146c026a3be42ef8c537caf2034`; antes frontal `b40c6bcc3a13a22e047acfd01246823007057e6ca2cb23a7cbf308f4aea4b492`; depois fill7+flat07 frontal `78ad4150353a8fd5bd8653c8ca4ef1932f5297d43baf28e2f7fc94cfea5d7e21`, barriga `679dc06abf50cdd9f27d137ae072c5d99f42a55e78103888f6d5e51816ecf706`. Manifesto completo em `MANIFESTO.sha256`.

Limites: baseline DIAG sem peça/mãos dele/cap de aréola (declarado; mancha replica igual e OFF do squeeze confirma); perfil normativo com casaco `body.010` visível (D2 aberto); receita em coordenadas posadas titjob — re-medir centro/sigma ao portar para unificado/H16 fechado; nada integrado, 0.1 não fecha por isto.

Aprendizado: círculo preto difuso sem textura/COLOR_0 e presente com dose/AO zero é dent de geometria lendo por normal — o teste decisivo é `ambiente_so` (some sem direcional); preencher profundidade não basta, achatar a normal local resolve o sombreamento sem tocar silhueta nem peito.
