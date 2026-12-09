# Desenho da pelve (ânus/vagina) — relatório de bloqueio

**Data:** 2026-12-09. **Agente:** desenho da pelve (Menu V2). **Veredito: BLOQUEADO — nenhum
caminho headless extrai o desenho sem inventá-lo. Nada commitado no jogo.**

## O que foi provado

### 1. O desenho NÃO está na saída de cor do `skin.001` (em repouso)

- **Bake Cycles EMIT** (material copiado, `ShaderToRGB` substituído por RGB 0.8 constante,
  saída ligada a Emission, 1024px): a pelve sai **sem escurecimento** — ânus lum **181,3**,
  vagina **184,3**, nádega **184,3** (iguais). O desenho não está na cor do material em repouso.
- **Bake Cycles DIFFUSE** (Sun original 5.0 + World 0.396, DIRECT+COLOR e DIRECT+INDIRECT):
  ânus lum **219,7** vs nádega **220,7** (iguais). O sombreamento difuso **não escurece** o ânus.
- **Rede do `skin.001` (traçada):** a cor final é `Mix.007(Mix.006, …)` com fatores
  `Mix.007=0`, `Mix.006=0.1`, `Mix.004=0.1`, `Mix.003=0`, `Mix.001=0`, `Mix.005=0`.
  Os gradientes (linear via `UVMap`, linear via `UVMap`, esférico via `UVMap.001`)
  contribuem **só 10% cada**. O termo dominante é `mix(RGB(0.704,0.467,0.306),
  ColorRamp(ShaderToRGB.Color), 0.6)` — ou seja, **o desenho (se existe) depende do
  sombreamento Eevee via `ShaderToRGB` → `ColorRamp` (0.0 → marrom-avermelhado escuro,
  0.4409 → branco)**, e não dos gradientes UV. Substituir o `ShaderToRGB` por constante
  destrói o desenho — foi o que o bake EMIT fez.
- **Pelvis usa só `skin.001`:** as 2122 faces da banda da pelve (852 traseiras) usam
  `skin.001`. Não há material separado de pelve.

### 2. O UV atual é inutilizável para textura convencional

- `UVMap` (ativo): **92% das faces** do `skin.001` têm centroide fora de `[0,1]`
  (2128/25978 dentro). `UVMap.001`: 1,6% dentro.
- **Degenerado:** coxa, barriga e peito mapeiam para o **mesmo ponto UV (1.093, 0.264)**;
  `UVMap.001` é constante (1.093, 0.264) em toda a pelve. Ilhas se sobrepõem.
- O bake do Blender **não faz wrap**: faces fora de `[0,1]` simplesmente não são bakadas.
  Mesmo que o desenho fosse extraível, seria preciso **novo UV map + edição cirúrgica
  do GLB** (trocar `TEXCOORD_0` + adicionar a textura), pois re-exportar o GLB do
  `.blend` quebraria o bake de forma do frame 2 (base do método delta).

### 3. Eevee não funciona headless aqui

- Render Eevee com as libs EGL de `~/workspace/tools/egl/`: **aborta (exit 134)**.
- Render Eevee da cena completa: **OOM-killed** (6 GB).
- Sem Eevee, não há como obter o sombreamento verdadeiro (`ShaderToRGB`) que cria o desenho.

### 4. O desenho NÃO é (principalmente) o lineart

- `body.011`: 21 faces com freestyle face mark, 78 arestas marcadas — uma faixa vertical
  na linha central do corpo. **Só 2 faces marcadas na banda da pelve.** O lineart não
  contorna especificamente o ânus/vagina.

### 5. Bake em pose (ride, frame 231) — inconclusivo

- O `hibana_ride.blend` tem cena 940–1024 e ação `kat.001` em -1..1072; o bake em 231
  saiu com a pelve quase preta (ânus 0,7; nádega 0,0) — oclusão/artefato, não um desenho
  limpo. Não é evidência de que o desenho apareça em pose.

## Caminhos tentados (resumo)

| # | Caminho | Resultado |
|---|---|---|
| (a) | Bake via render Eevee | Bloqueado: Eevee aborta/OOM headless |
| (b) | Converter `ShaderToRGB` → bake Cycles EMIT | Bake ok, mas **sem desenho** (ânus = nádega) |
| (c) | Avaliar a rede procedural em Python | Traçada, não reimplementada: o desenho depende do sombreamento Eevee (não computável headless) |
| (d) | Bake Cycles DIFFUSE (Sun+World originais) | Sem escurecimento no ânus |
| (e) | Bake DIFFUSE em pose (ride 231) | Inconclusivo (oclusão) |

## Próximos passos (em ordem)

1. **Bake/render no Blender GUI (Lucas no PC, ou Grok):** a única forma de obter o
   sombreamento Eevee verdadeiro. No GUI, bakear o `skin.001` (ou renderizar a pelve
   traseira) numa pose em que a pelve esteja exposta. Isso decide se o desenho é
   sombreamento NPR.
2. **Verificar o que o desenho realmente é:** olhar o frame do render da Hibana e dizer
   se as formas são (i) sombreamento/cel-shading, (ii) traços de lineart ou
   (iii) geometria. Isso define o caminho correto (textura vs lineart GLB vs geometria).
3. **Se for sombreamento:** bakear no GUI, aplicar num **novo UV map** (Smart UV Project),
   e editar o GLB cirurgicamente (trocar `TEXCOORD_0` + adicionar a textura ao material
   da pele). O novo UV é necessário de qualquer forma.
4. **Se for lineart:** é o trabalho do GLB de lineart (também bloqueado headless, precisa
   do bake no GUI).

## Arquivos desta investigação

Em `~/workspace/rose-1.4.10/phase-2-2/`:
`inspect_pelvis_detail.py`, `bake_skin_test.py`, `analyze_skin_bake.py`,
`analyze_skin_bake2.py`, `plot_uv_layout.py`, `pelvis_materials.py`, `pelvis_uv001.py`,
`sample_pelvis_bake.py`, `bake_diffuse_test.py`, `bake_diffuse_test2.py`,
`bake_diffuse_test3.py`. Bakes em `/tmp/skin_bake_test.png`,
`/tmp/diffuse_bake_test.png`, `/tmp/diffuse_bake_test2.png`,
`/tmp/diffuse_bake_test3.png`, UV plots em `/tmp/uv_raw_uvmap.png`,
`/tmp/uv_raw_uvmap001.png`, `/tmp/uv_eval_uvmap.png`.
