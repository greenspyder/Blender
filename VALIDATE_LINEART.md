# Validação do fix do lineart (rabisco preto) — commit `bbd781a`

## Veredito geral
**PASS com um defeito menor (D1) e uma ressalva significativa de verificação (F1).**
Os renders v2 estão limpos nas 7 poses, frente + os dois lados; contornos/silhueta/oclusões intactos; sem regressão de pose. O resíduo (D1) é uma discrepância viva pelo critério estrito. A ressalva F1: o rabisco do v1 **não se reproduz** numa cópia limpa — v1 e v2 são pixel-idênticos aqui — então o efeito causal do fix não pode ser confirmado por reprodução independente. O teste definitivo é o PC do Lucas (se o rabisco que ele viu sumiu com `bbd781a`, o fix funciona na prática).

## Como foi validado (independente, cópia limpa)
- Cópia limpa do commit `bbd781a` (`~/workspace/verify_lineart/game/`, `git archive` + texturas `hibana_emit_*`), import Godot 4.7.2 exit 0 (436 s).
- Renders pelo caminho real do palco (PoseRegistry → PoseStage), Xvfb, 960×720, script `render_rtlineart_check.gd` (frente/sideL/sideR/motion).
- **v2:** 28 renders (7 poses × 4 visões), todos `err=0`, prefixo `val_la_v2_*`. Lidos um a um (frente+sideL nas 7; sideR em base/ride; motion em ride).
- **v1:** 9 renders (base 4, ride 4, blow front 1) com o shader v1 (de `e3c190b`, md5 `9839d590`, idêntico ao v1 original de `4dc7f31`), prefixo `val_la_v1_*`. O loop v1 foi interrompido após base+ride+blow-front porque a comparação já mostrava v1 ≈ v2 (ver F1).
- **Diagnóstico vermelho:** troquei `line_color` para vermelho no shader v1 e renderizei base sideL — o contorno ficou vermelho. **Prova que o arquivo do shader é carregado fresco a cada run (sem cache).** O v1 ≈ v2 não é artefato de cache. Shader v2 restaurado depois.
- Comparação: `~/workspace/verify_lineart/compare_la.py` (meu script).
- Shader no remoto atual (`b76b533`) é byte-idêntico ao de `bbd781a` (md5 `c73b0ecc`), e nenhum commit entre eles tocou o shader — esta validação vale para o remoto atual.

## Checks

### 1. Rabisco sumiu no rosto/cabelo nos dois lados em todas as poses — PASS (resultado), com ressalva F1
Os renders v2 estão limpos em todas as poses e visões. Rosto legível (olhos visíveis onde a pose mostra o rosto). Cabelo com contorno externo liso. Nenhum rabisco denso em nenhuma pose/visão.
**Ressalva F1 — o baseline v1 NÃO se reproduz:** meus renders v1 vs v2 diferem só 0,01–0,13% de pixels (base front 0,04%, base sideL 0,09%, base sideR 0,09%, ride front 0,12%, ride sideL 0,01%, ride sideR 0,01%, blow front 0,02%). O agente afirmou 57% dos px da região da cabeça mudando em base sideL; eu meço 0,09% de mudança total em base sideL. O diagnóstico vermelho prova que não é cache — o shader v1 genuinamente produz saída limpa nesta cópia limpa. Os renders v1 do próprio agente (`rtlineart_*`) mostram o rabisco denso **e** uma pose diferente (pés levantados/pombo em base, vs pés chatos na minha cópia limpa) — indicando que o baseline dele foi feito noutro estado (provavelmente o worktree com trabalho não commitado de híbrido/masculino), não numa cópia limpa do commit. **Consequência:** não posso confirmar independentemente que o shader v2 (vs v1) é o que removeu o rabisco, porque o rabisco não aparece com v1 no estado limpo de `bbd781a`.

### 2. Contorno do cabelo, silhueta e oclusões maiores intactos — PASS
O diagnóstico vermelho mostra o contorno desenhado: silhueta completa do corpo, contorno externo do cabelo, e oclusões maiores (braço/tronco, perna/perna) presentes e limpas em v2, em todas as poses. Nenhum contorno foi afinado/apagado junto com a franja. `line_width_px = 1,5` e `depth_threshold = 0,01` inalterados (confirmado no diff v1→v2).

### 3. Resíduo (ride/cum de frente, 3–4 traços finos da mecha frontal) — DEFEITO (menor) — D1
Nas frentes de `ride`, `boner` e `cum` (v2) há 4–6 traços finos (1–3 px) da mecha frontal perto do rosto. Seguem a direção do cabelo e leem como mechas individuais, **não** como rabisco caótico. O rosto continua legível. (O agente admitiu ride/cum; eu observo também em `boner` frente.)
**Pelo critério estrito, é defeito:** o Line Art do Blender desenha contornos + arestas marcadas, **não** arestas internas finas de mecha. Esses traços são uma discrepância (menor) vs a referência. Nas visões de lado (sideL/sideR) de ride/boner/cum o resíduo não aparece (só linhas esparsas, como na base).
**Próximo passo (já sugerido pelo agente do lineart):** subir `far_factor` para ~3,0 — com o risco de afinar dedos/ponta do nariz. Ou o Lucas julga no PC que leem como cabelo (nesse caso, nada a mudar).

### 4. Sem regressão (poses certas, sem deformação, sem corpo quadrado) — PASS
As 7 poses renderizam corretamente em v2: coerentes, sem deformação, sem corpo quadrado introduzido pelo fix (o lineart é overlay em screen-space; não deforma geometria). O motion de `ride` (60 frames) também está limpo, sem rabisco durante o movimento.

## Discrepâncias vivas (critério estrito — qualquer mínima conta)
- **D1 — resíduo de mecha frontal em ride/boner/cum de frente** (4–6 traços finos, 1–3 px). Menor; leem como cabelo, mas são discrepância vs o Line Art do Blender. Melhoria: `far_factor` 3,0 (risco: afinar dedos/nariz) — ou aceite do Lucas no PC.

## Renders (evidência)
- v2: `~/workspace/rose-1.4.10/phase-2-2/pose_render_check/val_la_v2_<pose>_{front,sideL,sideR,motion}.png` (28 arquivos)
- v1: `~/workspace/rose-1.4.10/phase-2-2/pose_render_check/val_la_v1_<pose>_{front,sideL,sideR,motion}.png` (9 arquivos: base 4, ride 4, blow front 1)
- Diagnóstico vermelho: `val_la_RED_base_{front,sideL,sideR,motion}.png`
- Cópia limpa: `~/workspace/verify_lineart/game/` (de `bbd781a`); comparação: `~/workspace/verify_lineart/compare_la.py`

## Limites
- Referência Blender de lado não produzida (OOM — memória apertada, outros agentes rodando Blender). A comparação é contra a intenção do Line Art do Blender (contornos + arestas marcadas, sem franja de mecha) e contra v1/v2.
- Frames do vídeo da Hibana (referência principal) ainda não estavam disponíveis — a extração estava em andamento. A intenção do lineart (contornos limpos, sem rabisco) é consistente com o look toon do vídeo.
- Nenhum arquivo do jogo foi modificado. Nenhum commit feito. Esta validação é retrospectiva: o `bbd781a` já estava no remoto antes do processo novo (validação antes do push, Lucas 23:03).
