# Julgamento visual — círculo preto barriga titjob (olhado por mim)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Folhas olhadas: `sheets/folha_diag.png`, `sheets/folha_v30_lado_a_lado.png`, `sheets/folha_fix.png`, `sheets/crop_antes.png`. Hide normativo somente `dress.001*`+`panties.001*` (11 ocultos/pose no probe); `body.010*` só na variante `diag_sem_body010`, rotulada DIAG. 0 SCRIPT ERROR nos renders DIAG e fix.

## O que é o círculo preto (causa provada por variante)

É a **mancha circular escura difusa no centro da barriga, abaixo das mãos**, nas frontais titjob do squeeze v25/v26. Não é objeto, decal, textura, AO de shader, morph, casaco nem sombra:

- presente no OFF do squeeze (peça e mãos dele ocultas, indent dose 0 ⇒ AO do shader = 0) e na minha baseline sem peça/mãos dele/cap;
- pele `body.011` do cage `5d7bb3dd…a41e62` é prim única `skin.001`, sem textura e sem `COLOR_0` — não há o que pintar um círculo;
- persiste em `shelf0`, `morph_torso0`, `morphs0`, `sem_shader`, `sem_subdiv` e `diag_sem_body010` (DIAG);
- **some em `ambiente_so`** (só luz ambiente, sem direcional): é **sombreamento direcional de um dent geométrico largo do umbigo modelado no cage**, lendo como círculo preto difuso na pose titjob;
- o termo `belly` do shelf no shader squeeze (−6 mm) amplifica um pouco (sem shader: 1684 px escuros frontal × 2178 base), mas não é a causa — `fix_sembelly` sozinho não resolve (6634 px no zoom, até pior);
- `com_sombra` gera acne/blobs e estoura a exposição — artefato separado, já conhecido (sombra da key reprovada na v21 do squeeze); não confundir com a mancha.
- Objeto diferente do disco pálido do patch de umbigo da barriga v7, eliminado no v8 (zD/zE, patch 32×44/ring0/alpha BLEND) — bases diferentes, não empilhar GLBs. No unificado v10 a mancha não lê (mãos dela cobrem o centro; base com sulco/COLOR_0).

V30 f_080/f_083 é parcial forte (close de torso, umbigo não visível no frame); zoom de barriga e perfil **sem equivalente direto** no V30 — declarado nas folhas.

## Ajuste (antes × depois, mesma câmera/pose)

Receita no shader squeeze (`proj/squeeze_fix.gdshader`): gaussiana centro (0, 0,440) sigma x42/y50 mm, gate z 20–60 mm e y<0,50–0,56 (peito/H16 fora: `max_local` metade superior frontal = 0,0 nas variantes flat/fill):

- só preencher o dent (`navel_fill` 4/7/10 mm): reduz, não elimina — px escuros zoom barriga 6438 → 5548/4954/4345;
- **achatar a normal no dent (`navel_flat`) é o que mata o círculo**: `fix_fill10_flat05` 713 px (−89%), `fix_flat07` 471 px, `fix_fill7_flat07` 245 px (−96%) no zoom; frontal e perfil sem quebra nova visível; `max_local` vs antes 0,077–0,126 (gate 0,30; mudança localizada intencional, não é PASS de fidelidade).
- Ressalva visual: flat07 apaga o umbigo junto (barriga lisa demais no zoom); flat05 mantém sombra suave de dent, mais natural. **Dose NÃO decidida** — Lucas julga flat05 × flat07 (× nenhuma) na folha; integração definitiva pode ser o patch/fenda da barriga v8/v9 no unificado (dose zD/zM/zE e D2 abertos, frentes donas), re-medindo lá. Nada integrado/commitado/pushado; scratch apenas.

Não confere / limites: baseline DIAG sem peça/mãos dele/cap de aréola (declarado; a mancha replica igual), perfil normativo com casaco `body.010` visível, barriga v9/unificado v11/squeeze v26 em curso no disco não foram empilhados nem usados como fonte fechada.
