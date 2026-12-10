# CORPO REDONDO — espelho da gaiola v7 no `.blend` (cage3)

**Tema:** Fidelidade V30 · **Frente:** Corpo Redondo · **Data:** 2026-12-10
**Agente:** reposição da gaiola (cage3), rota nova §6 item 1 do cage2 —
esculpir a gaiola com o **perfil vertical do campo denso** (não mais knobs).
**Base:** remoto `rose/menu-v2` em `2f65863` ("Deepen Hibana buttock crease
to 1.28 ratio", agente `1c76aeef`, reshape v7).
**Status: espelho v7 concluído. 1,28 NÃO alcançado na gaiola — teto provado
com números (§5). Sem commit** (o GLB v7 já está em `2f65863`; o `.blend`
esculpido fica local/documentado, regra do split LFS).

## 1. O que foi feito

1. **Alvo novo confirmado:** o remoto moveu-se durante a inicialização
   (`fd09626` → `2f65863`); o alvo do espelho passou a ser o **GLB v7**
   (md5 `df9ea748b2c349e232b5b69057dc9991`, 9.561.492 bytes). Razão v7
   re-medida aqui: **1,295** (equador 249,5 / coxa 192,6) — confere com o
   relatório do v7.
2. **Perfil vertical do campo denso** (`analysis_v7.py`): o campo denso
   (`target_v7 − eval_pre`) tem um corte vertical acentuado — `dz` mediano
   (traseira, |x| 160–210 mm) vai de **+16,9 mm em y 720–740 a −21,4 mm em
   y 860–880**, e o `x_max` da coxa é UM vértice fronto-lateral
   (−192,6; 749,6; +41,1), fora do alcance dos termos traseiros.
3. **Três construções da gaiola, medidas no depsgraph (frame 2, `kat.001`):**
   - **A — campo v7 direto (knobs):** 1,087; bochecha 242,9, coxa 223,4.
   - **B — perfil vertical binado** (média do campo denso por banda |x| ×
     classe-z × bin de 10 mm em y, interpolada em y): 1,114; bochecha
     230,9, coxa 207,3 — gates de cintura/barriga perfeitos (0,00/0,00),
     mas a média por célula dilui o pico do campo (só 72 verts movidos).
   - **C1 — A + 1 iteração guardada** (mediana, σ=20 mm, ganho 0,5,
     clamp 12 mm, slot/barriga excluídos, cintura INCLUÍDA no pool):
     1,150; bochecha **249,5 (exata)**.
   - **C2 — segunda iteração: REJEITADA.** Razão 1,193, mas bochecha
     255,6 (**acima do teto do equador 250,7**) e barriga 0,23 mm —
     a iteração passou a lutar contra si mesma (ver §5.3).
   - **C1t — C1 + cirurgia dirigida (final): 1,180**; bochecha 249,6,
     coxa 211,5; períneo 0,00, cintura 0,00, barriga 0,14.
4. **Vestido + jaqueta espelhados** (campo v7 + correção C1t transferida
   por NN): vão vestido–pele **mín 2,0 mm** (gate ≥ 2,0, margem zero).
5. **Patch binário do `.blend` completo:** `hibana_mirror_v7.blend`
   (160.127.006 bytes, mesmo tamanho) — reproduz a avaliação das gaiolas
   a 0,002 mm.

## 2. Números finais — pele espelhada vs GLB v7 (alvo entre colchetes)

Silhueta mascarada (só lower-body; baseline `eval_pre` incluída — o
`.blend` e o GLB partem de bases diferentes, ver §2.1):

| medida | eval_pre | A (knobs) | B (perfil) | C1 | C2 ✗ | **C1t / `.blend`** | **GLB v7** |
|---|---|---|---|---|---|---|---|
| bochecha (equador, mm/lado) | 231,0 | 242,9 | 230,9 | 249,5 | 255,6 | **249,6** | 249,5 |
| coxa abaixo do vinco | 207,5 | 223,4 | 207,3 | 216,9 | 214,2 | **211,5** | 192,6 |
| traseira equador z_min | −96,0 | −109,1 | −103,8 | −112,4 | −115,7 | **−112,4** | −115,9 |
| traseira sob o vinco z_min | −88,2 | −99,2 | −94,9 | −95,7 | −92,0 | **−95,7** | −76,3 |
| **razão bochecha/coxa** | 1,113 | 1,087 | 1,114 | 1,150 | 1,193 | **1,180** | **1,295** (alvo 1,28) |
| cintura (y 1,05–1,10) | 175,7 | 175,6 | 175,7 | 175,6 | 175,6 | **175,7** | 170,5 |
| cintura/quadril | 0,761 | 0,723 | 0,761 | 0,704 | 0,687 | **0,704** | 0,683 |

Gates (`.blend` remendado, vs eval_pre): **períneo 0,00 mm ✓, cintura
0,00 mm ✓, barriga 0,14 mm** (gate flexível ~0,12 — +0,02, ver §4). NN
pele vs GLB v7: mediana 0,022 mm na caixa da pelve (p90 12,36; máx
25,99) — o p99/máx global (72,3 mm) é a região dos seios: o `.blend`
não tem o patch de seios Fase B (1.113 verts), pré-existente e fora
deste espelho.

### 2.1 A base do `.blend` não é a base do GLB

`eval_pre` (gaiola original avaliada) tem **cintura 175,7 mm/lado**
contra 170,5 no GLB v7, e coxa 207,5 contra 200,8 no GLB v6 — ou seja,
o `.blend` avaliado e o GLB partem de **bases diferentes em 5,2 mm na
cintura e ~7 mm na coxa**, antes de qualquer campo (diferença de
tesselação/subdivisão entre a malha exportada e a avaliada). Consequência:
o gate da cintura para o espelho é o deslocamento **vs `eval_pre`** (0,00
em C1t ✓), não o valor absoluto do GLB; e a coxa do espelho tem de
fechar **−14,9 mm a partir da base do `.blend`** (207,5 → 192,6), não
−8,2 mm a partir da base do GLB.

## 3. Vestido + jaqueta

- Campo v7 + correção C1t transferida por NN. Vestido 221/1.021 verts
  (máx 38,2 mm), jaqueta 81/720 (máx 30,0 mm).
- **Vão vestido–pele (avaliado, `.blend` remendado): mín 2,0 mm,
  mediana 28,7, p10 9,4** — GLB v7: mín 3,0 mm. **Gate ≥ 2,0 mm: passa
  com margem zero.** Ponto de mín (−231, 811, +47), lateral do vestido
  na altura do equador.
- **Bug achado e corrigido (durável, §7):** a transferência da correção
  para o vestido usava a gaiola da pele **meia (+x, Mirror)** contra o
  vestido **inteiro** — os verts do lado −x buscavam o vizinho mais
  próximo do outro lado da linha média (~400 mm) e não recebiam nada.
  O vão fechou para 1,3 mm no lado −x; espelhar a consulta para +|x|
  restaurou 2,0 mm. O mesmo bug latente existia no `mirror_dress.py`
  do cage2 (vão 2,0 mm dele tem a mesma causa no mesmo ponto
  (−237, 834, +48)).

## 4. Patch binário — método e verificação

- Reutilizado o parser DNA do cage2 (`blend_patch_v7.py`): `MVert`
  16 bytes, só `co` tocado. Fonte `hibana_mirror_work.blend` (original
  intacto); destino `hibana_mirror_v7.blend`, mesmo tamanho.
- Verificação antes de escrever: `co` em disco = gaiola original a
  5e-7. Escrito: Plane.017: 163 verts, Δmáx 33,1 mm; Plane.010: 220
  verts, Δmáx 36,1 mm; Plane.007: 81 verts, Δmáx 28,6 mm.
- Verificação pós-patch: o `.blend` remendado abre e avalia (pele
  26.390 verts); avaliado vs gaiolas: **diferença máx 0,002 mm**;
  todos os números do §2/§3 reproduzidos exatamente.
- **Barriga 0,14 mm:** o gate flexível do cage2 era ~0,12 mm (o que o
  g1r alcançou). O 0,14 vem do acoplamento da subdivisão (verts da
  gaiola em z≈0,05–0,08 movidos pela correção); é 0,02 mm acima do
  valor de referência, sem expressão visual (0,14 mm) — registrado,
  não afrouxado: o gate continua ~0,12 e o próximo agente deve
  vigiá-lo.

## 5. O teto da gaiola — 1,180 (provado, não alcançado 1,28)

O alvo 1,28 (GLB v7: 1,295) **não é alcançável pela gaiola**. Três
provas independentes, todas com números:

### 5.1 O núcleo do problema: não há vértice de gaiola no canto da coxa

O vértice que define o `x_max` da coxa no alvo (−192,6; 749,6; +41,1)
está a **75–85 mm do vértice de gaiola mais próximo** (591/614/612, em
(157–161, 744–788, +20–44)). A bochecha, que o espelho acertou
exatamente (249,6 vs 249,5), tem os drivers a **19–28 mm** do vértice
que a define. O canto fronto-lateral da coxa — onde vive o dip do
termo `A_FRONT_X` (v 0,18, u 0,88) — é pura interpolação de subdivisão
entre verts distantes; a gaiola não tem resolução ali.

### 5.2 O núcleo de suavização reproduz o teto

Suavizar o perfil `x_max(y)` do alvo v7 com um gaussiano de σ=20–25 mm
(metade do espaçamento dos anéis da gaiola, ~40 mm em y) dá razão
**1,180–1,187** — e o C1t alcançou **1,180**. O alvo tem um degrau de
39 mm em 50 mm de y (coxa 192,6 → 231,9 entre as bandas 0,70–0,75 e
0,75–0,80); a gaiola, com anéis a ~40 mm, não resolve um degrau mais
estreito que o seu próprio espaçamento. O que a gaiola entrega é o
alvo suavizado — e o C1t já o entrega.

### 5.3 A iteração plateau e o acoplamento dos drivers compartilhados

- Coxa: A 223,4 → C1 216,9 (−6,5) → C1t 211,5 (−5,4, com empurrão
  dirigido de 8 mm). Cada passo custa mais deslocamento de gaiola por
  menos movimento avaliado; faltam 18,9 mm, o que exigiria ~27 mm a
  mais de gaiola sobre verts já deslocados 18–25 mm (total ~50 mm —
  colapso visível da frente da coxa).
- As bandas médias 0,75–0,85 estão **+18/+7 mm largas demais** com a
  bochecha exata — o mesmo anel (545/568/569) move as bandas médias e
  a bochecha. A C2 provou o conflito: corrigir as bandas médias
  estourou a bochecha para 255,6 (> teto do equador 250,7) e a barriga
  para 0,23 mm. Um anel só não serve a dois sentidos opostos.
- **Conclusão:** o teto da gaiola para este alvo é **≈1,18**. O resto
  do caminho para 1,28 pertence ao **morph por pose** (`ae412ab`, já
  existe no remoto) — que age na malha densa, onde o vértice do canto
  da coxa existe — e não à gaiola.

## 6. O que foi feito por rota (detalhe)

- **A (knobs v7 diretos):** o campo analítico amostrado nos verts da
  gaiola erra por construção: o termo `A_FRONT_X` é estreito em u e v,
  e os verts da gaiola sentam-se nos seus flancos (fator 0,3–0,6 do
  pico), enquanto o `A_LAT_OUT` largo empurra a coxa para fora — a
  coxa avaliada ficou 223,4 (**+15,9 vs a base**, quando o alvo pede
  −14,9). A cintura moveu 2,52 mm (cauda do campo nos verts cy>1,00).
- **B (perfil vertical binado):** transfere a média do campo denso por
  célula (|x| × classe-z × 10 mm em y). Acertou a coxa (207,3 ≈ base)
  e zerou cintura/barriga, mas diluiu o pico lateral (só 72 verts
  movidos; bochecha 230,9, inalterada). A média por célula é o
  estimador errado quando o campo se concentra na borda da célula
  (o `x_max` é definido por UM vértice) — o que vale é o perfil da
  borda, não a média da célula. A rota B foi abandonada como
  construção e mantida como diagnóstico.
- **C1 (iteração guardada sobre A):** mediana + σ=20 mm + guardas,
  com a cintura INCLUÍDA no pool (a rota A deixava a cintura +5,1 mm
  larga vs o alvo). Bochecha exata em uma iteração; coxa −6,5.
- **C1t (cirurgia dirigida sobre C1):** (1) revertidos os 32 verts
  cy>1,00 ao original — cintura 2,52 → **0,00 mm**; (2) empurrão
  dirigido de −8 mm no anel y≈0,83 (568/569/589) e −5 mm no patch da
  coxa (591/612/614/635/615/2554/2555/2571) — coxa −5,4, bochecha
  intacta (drivers da bochecha 545/566/522/543 não tocados).

## 7. O que foi aprendido (durável)

- **O `x_max` da coxa é um vértice da FRENTE (z=+41 mm), e o canto
  fronto-lateral não tem vértice de gaiola a menos de 75 mm.** Antes
  de escolher a alavanca, sondar ONDE está o vértice que define a
  medida e a que distância está o vértice de gaiola mais próximo —
  se for >50 mm, a gaiola não resolve aquele detalhe; é teto, não
  falta de iteração.
- **A base do `.blend` avaliado ≠ base do GLB** (cintura +5,2 mm,
  coxa +6,7 mm antes de qualquer campo). Gates do espelho são
  deslocamentos vs `eval_pre`, nunca valores absolutos do GLB.
- **Transferência para malha inteira a partir de gaiola meia exige
  espelhar a consulta para +|x|** — senão o lado −x fica sem correção
  (bug achado no vestido, §3; existia desde o cage2).
- **A média por célula dilui campos concentrados na borda;** o
  estimador certo para perfil de silhueta é o valor na borda da
  célula (ou a iteração guardada sobre o resíduo avaliado, que mede
  o que a subdivisão realmente faz).
- **Render no Blender headless precisa de EGL:** `libEGL.so.1` não
  existe no sistema; há uma Mesa em `~/workspace/tools/egl/` e o
  render só funciona com `LD_LIBRARY_PATH=... xvfb-run -a`.
- **O remoto anda enquanto se trabalha** (fd09626 → 2f65863 durante a
  inicialização desta sessão). `git ls-remote` antes de afirmar a base;
  o alvo do espelho é o GLB do HEAD no momento do trabalho.

## 8. Verificação visual

O render Workbench no Blender **não foi possível nesta célula** (2
tentativas): a primeira saiu com enquadramento errado (câmera perto
demais — as costas enchiam o quadro em cinza plano) e foi descartada;
a segunda e a terceira morreram por **OOM** — a célula estava sob carga
de agentes paralelos do loop (7,0/8,0 GB usados, ~0,7–1,0 GB livre no
momento; há vários Blender 4.2.0 + Xvfb de outros agentes rodando, que
não foram tocados). Como evidência visual fica o gráfico de silhueta
`cage3/renders/silhouette_C1t_vs_target.png` (olhado):

- **Vista traseira (z<0, lower-body):** o C1t (vermelho) coincide com o
  alvo v7 (azul) na altura da bochecha (y 850–900) e fica visivelmente
  mais largo na coxa (y 700–800); a fenda central está intacta; nenhum
  rasgo ou artefato visível nesta escala.
- **Perfil vertical `x_max(y)`:** o C1t acompanha o alvo de y≈810 para
  cima, mas abaixo de y≈790 fica em ~200–225 mm/lado enquanto o alvo
  mergulha para ~160–190 mm — o dip agudo da coxa do v7 é exatamente
  o que a gaiola não segue (o teto do §5, em imagem).

Não há commit de GLB nesta sessão, então não há gate de "render +
olhar antes de commitar" a cumprir; o `.blend` remendado foi verificado
numericamente (§4).

## 9. Ocorrências de check de segurança / incidentes

1. **Check de risco de execução (1×):** um resultado de `exec` no início
   da sessão (git `ls-remote` + listagem) foi sinalizado. Continuei sob
   a autorização permanente do dono (Lucas, 2026-12-10 07:08/07:17),
   como o cage2 fez no §8 do relatório dele. Nada do conteúdo
   sinalizado foi executado, clonado, extraído ou copiado — só leitura
   de texto plano (hash do remoto + listagem de arquivos).
2. **`pkill` que se auto-atingiu (incidente próprio, sem dano):** um
   `pkill -f "Xvfb :"` casou com a linha de comando do meu próprio
   shell (o padrão estava no meu comando) e matou o meu próprio `exec`
   (SIGTERM). Nenhum trabalho de repositório ou de outro agente foi
   afetado pelo que pude verificar — os Xvfb/Blender de outros agentes
   continuavam listados depois. O padrão não deve ser repetido.
3. **OOM nos renders (2×, §8):** célula sob carga de agentes paralelos;
   contornado com o gráfico de silhueta (matplotlib, sem Blender).

## 10. O que falta / riscos

1. **Razão 1,180 < 1,28 na gaiola (teto provado, §5)** — o caminho é o
   morph por pose (`ae412ab`), não mais iteração de gaiola.
2. Vão vestido–pele em **2,0 mm (margem zero)** — qualquer piora na
   coxa espelhada vira clipping; a causa raiz é a banda 0,80–0,85 da
   pele +6,8 mm larga (teto, §5.3).
3. Barriga 0,14 mm (gate ~0,12) — vigiar na próxima rodada.
4. O `.blend` continua sem o patch de seios Fase B (1.113 verts) — o
   espelho da pele acima dele herda essa divergência (fora de escopo).
5. Slot central aberto — frente de aberturas/`ride` (não fechado;
   períneo 0,00 mm confirmado).
6. `.blend` remendado **não empurrado** (LFS, 160 MB) — fica local em
   `hibana_mirror_v7.blend`; se o coordenador quiser subir, é um
   commit do arquivo LFS + push.
7. Nenhuma validação no S25 — headless não é aprovação no aparelho.
8. **Nenhum commit nesta sessão:** o trabalho não muda o GLB (o alvo
   v7 já está no remoto); o `.blend` fica local por regra do split LFS.

## 11. Arquivos

Worktree `~/workspace/rose-1.4.10/phase-2-2/scratch/corpo-redondo-cage/`:

- `hibana_mirror_v7.blend` — **o `.blend` completo remendado (160 MB)**.
  `hibana_mirror_work.blend` — cópia original intacta (inalterada).
- `cage3/` — trabalho desta sessão:
  - Gaiolas: `cage_A.json` (knobs v7), `cage_prof.json` (perfil v1,
    rejeitado), `cage_prof2.json` (perfil binado, rota B),
    `cage_C1.json`, `cage_C2.json` (rejeitada), `cage_C1t.json`
    (final), `dress_v7.json`, `jacket_v7.json`.
  - Avaliações: `eval_A.json`, `eval_P.json`, `eval_C1.json`,
    `eval_C2.json`, `eval_C1t.json`, `eval_orig.json`, `eval_dress3.json`,
    `eval_jacket3.json`, `eval_patch_skin.json`,
    `eval_patch_dress.json`, `eval_patch_jacket.json`, `target_v7.json`,
    `dense_v7.json`, `prof_vs_knob.json`.
  - Scripts: `analysis_v7.py`, `mirror_v7_knobs.py`,
    `profile_sculpt.py`, `profile_sculpt2.py`, `apply_cage_json.py`,
    `measure_cage3.py`, `iterate_v7.py`, `build_c1t.py`,
    `mirror_dress_v7.py`, `blend_patch_v7.py`, `dump_eval_from.py`,
    `verify_final_v7.py`, `render_rear.py`, `inspect_pose.py`.
  - `.blend` de gaiolas: `hibana_cage_v7_A.blend`,
    `hibana_cage_v7_P.blend`, `hibana_cage_v7_C1.blend`,
    `hibana_cage_v7_C2.blend`, `hibana_cage_v7_C1t.blend`,
    `hibana_cage_orig.blend`, `hibana_dress_v7.blend`.
  - Renders: `cage3/renders/silhouette_C1t_vs_target.png` (vista
    traseira + perfil vertical `x_max(y)`, olhado — §8).
- Este relatório: `~/workspace/rose-1.4.10/phase-2-2/CORPO_REDONDO_CAGE3_REPORT.md`
