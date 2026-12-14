# v30 squeeze: receita v29 portada ao shader em cópia scratch, equivalência offline (sem integração/commit/push, dose/Q18/tdose NÃO decididos, 0.0.10)

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento do vídeo ou declarar sem equivalente direto; print isolado não basta; portão `max_local`; Lucas/PC/S25 portão final.

Checkpoint kit v3 desde o nascimento (gerador identidade-origem,
`--raiz ~/workspace/scratch`, `--validar --estrito` ok sem avisos,
plan/run, etapa manual `04_julgamento_visual` presente mesmo offline).
H16 perfeito não iterado; bico pré-tL e vestido preservados; sem render
competir com perna/braços/mãos/rosto/círculo; protegidos intocados.

## Pergunta e resposta
A receita v29 porta ao shader sem divergir do campo Python? **Sim,
offline:** `squeeze_v30.gdshader`
(d9a60262e856c6551feb910a78e428cc1d4bcc83b8a211b06aefa7eac6c28f06),
cópia da estrutura do v25 (f0720667) **sem** shelf/bulge/canal/
contact_ao (não empilhar sobre helper_domo H16), com centros/gates/
strip v29: ápice H16 L (94,3;647,8;276,0) R (−89,0;655,3;278,0) como
uniforms, palma/dedos por offset, depth 8,5 sigmas 60/45, cap 32–60,
gate z largo 140–280 (estreito 120–210 fora: estoura 10,25), extra
close8/pillow16/dz17/dy6,5/udx7,5 × escala_extra 0,7, strip ax32
sigma26 amp0,6 y 558/638/818/898 z 100–240. Base v29 conferida por
hash (RELATORIO 01328ca9…, receita 013b0661…, campo 8e1acc88…,
MANIFESTO 2575d798… com 3 linhas de cabeçalho malformadas, estado
vivo — o manifesto v30 é íntegro, só linhas de hash).

## Equivalência e métricas (provisórias declaradas)
Espelho float32 da semântica do shader × campo Python v29
(`campo_shader_v30.py`, literais/uniforms extraídos do texto do
shader, lint de sintaxe offline ok): diff máximo de deslocamento
**0,00038 mm** nos 10.357 verts posados body.011 dose1 (0,00019 dose
0,5; 0 dose0; amount0 = indent só, como o Python) e 0,00045 mm em
grade aleatória de 20.000 pontos; strip diff ≤1e-6. Disp no ápice
body.011 dose1 confere a receita v29: L (−3,1;+4,9;+10,2)
R (+6,6;+10,1;+5,1) mm; ápice da aréola imóvel é preservação do bico
pré-tL (shader só em `body.011`), não centro errado. Reproduz v29:
`max_local` dose1 **9,69**, dose0,5 **4,85**; folga/clip contra o
eixo provisório idênticos ao sem-campo (r23,8: −2,4/clip1; r21:
+0,4/clip0) — **provisórios, sem claim de peça real** (eixo v29 não
validado em render titjob do v11; uniform arredonda o eixo a 0,1 mm,
diff 0,062/0,016 mm). Sintaxe **não compilada no Godot** nesta rodada
(fila das prioridades ocupada): compilar na rodada de render.

## Contrato e interface trio
Shader só na superfície `body.011` e só no frame posado titjob_OH via
MODEL_MATRIX (metros); fora desse frame centros/gates não valem.
Trio ao conferir: braços v7 sem RELATORIO v7 (só ref v6), mãos v16 sem
relatório (out vazio), unificado v11 sem RELATORIO — **não fechou por
hash**; nenhum GLB/decurl empilhado. Quando fecharem: re-medir indent
contra palma/dedos reais no frame H16 antes de empilhar.

## Referências
- Contato macio limitado/máscara regional: https://arxiv.org/html/2611.09693
- Corretivos com máscara de localidade: https://www.emergentmind.com/topics/corrective-blend-shapes-mechanism
- Volume/Poisson bulge: https://gamecrew.ai/techniques/godot/xpbd-softbody-elasticity
- Squish mútuo/volume: http://superhivemarket.com/products/squishyfx?search_id=50752267

## Veredito / próximo passo
Shader v30 pronto p/ render quando as prioridades liberarem e o trio
fechar por hash: compilar no Godot, render sem roupa (hide só
`dress_001*`+`panties_001*`, nunca `body_010*` normativo — DIAG
rotulado), V30 lado a lado mesma pose/perfil ou declarar sem
equivalente direto, reimport/mtime conferidos, um Godot/projeto via
/proc, julgamento visual manual após olhar. Lucas/PC/S25 portão final.

## Aprendizado
1. Porte fiel = remover, não somar: shelf/canal/contact_ao do v25
   fora, senão o shader diverge do campo v29 aprovado offline.
2. Equivalência float32 <0,001 mm não é validação visual nem
   compilação: sintaxe Godot + render continuam devendo.
3. Uniform de ápice/eixo deixa o re-centro do trio sem editar shader,
   mas o frame titjob_OH vira contrato explícito de aplicação.
