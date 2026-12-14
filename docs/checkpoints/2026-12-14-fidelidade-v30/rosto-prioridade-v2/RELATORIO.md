# Rosto prioridade v2 — protótipo D comparável (2026-12-14)

ROSE/Hibana 0.0.10 rumo 0.1 (não 0.2). Scratch novo
`rosto-prioridade-v2-2026-12-14/`, **sem integração/commit/push, sem dose
presumida**, proj-hibana/protegidos intocados, H16 perfeito estacionado,
bico tL rejeitado/pré-tL e vestido ok fora do escopo. Nasceu checkpoint kit
v3 (`gerar_frente_v3.py`, biblioteca única via
`PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`, sem
copiar/forkar; `--validar . --estrito` ok; plan/run executados, julgamento
manual só após olhar; checkpoint/DONE nunca editados à mão). Render esperou
janela sem Godot de perna/braços/mãos (prioridades) e rodou um Godot neste
projeto via guard /proc, nunca pkill amplo; contenção alta (load até ~48) e
1 morte do processo pai por timeout no meio — checkpoint retomou órfão sem
refazer fontes/build (hash confere).

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento
do vídeo ou declarar sem equivalente direto; print isolado não basta;
portão `max_local`; Lucas/PC/S25 portão final. Hide normativo só
`dress_001*`+`panties_001*` (hidden=11 nos 40 renders), nunca `body_010*`
(casaco visível); DIAG sem cabelo rotulado e separado.

## Base herdada (v1, Lucas decide A/B/C — não presumido)
Pacote cabelo16b perdeu COLOR_0/blush, fator pálido e `skin.lips` vermelho
e escureceu skins vs M; malha estreitou face 146→139 mm e boca
32,5×9,8→27,5×6,2 mm; olhos bbox idêntica. A_mat (só material+COLOR_0,
`max_local` 0) devolve a leitura; B (boca bbox, `max_local` 4,731 mm)
ainda linha fina; C soma bochecha. **Correção de registro desta frente:**
os morphs do head da M são `corr_head_amazon/ass` (corretivos de pose,
delta labial zero), não expressão — a boca larga da M é geometria autorada,
e é ela que o D transplanta.

## Medição nova que autoriza o D (M × 16b, vértice a vértice)
Ordem de vértices idêntica no head.002 (corr ≥0,999). Nariz do 16b projeta
129,82 vs 119,54 mm da M (faixa y 1,63–1,69, **+10,3 mm**); queixo frontal
mais baixo 1612,16 vs 1619,33 mm (**7,2 mm mais longo**); lábios centro
1636,56 vs 1639,91 mm, espessura central 6,2 vs 9,7 mm; olhos idênticos
73,58×20,26 mm. Cabelo depois17 estava vivo durante a frente: fora das
fontes fechadas, **sem empilhar GLB/dose** (delta cabelo do D = 0).

## Protótipo D (comparável, dose aberta)
`out/rosto_D_expr.glb` sha256
`3733700ed7d7e4620238835c67492626c45c72b30b59d82899ee1262760d9a9e` =
A_mat preservado (material+COLOR_0 skin.face) + morph target autorado
**`expr_rosto_M`** (delta M−16b mascarado à metade inferior/frente:
lábios/dentes/boca/língua integral, skin.face com falloff abaixo dos
olhos, olhos/cílios/cabelo delta zero) + COLOR_0 dos lábios da M (que
A/B/C não tinham). Peso padrão 0; render compara **w50 × w100** ao lado de
A/B/C — Lucas decide A/B/C/D e o peso.
`max_local` w100 = **10,47 mm** (prim0 nariz/queixo; lábios 4,783;
olhos 0,0; cabelo 0,0), w50 = 5,235 mm. Boca prevista w0 27,54×6,20 →
w50 30,02×7,98 → w100 32,50×9,76 mm; nariz zmax 129,82→124,67→119,54 mm;
face 139,01→140,22→141,42 mm (`out/metricas.json` sha256
`cd0e76a4ae901fb7e78e3988296aec02ec6a73db0e2d8dc98589e319f6d9134b`).
Referências profissionais: morph targets glTF são deltas por vértice com
nomes/pesos no mesh (https://bitsoulhosting.com/marketplace/blog/blend-shapes-morph-targets-game-characters-blender-unity-unreal),
drive no Godot via `find_blend_shape_by_name`/`set_blend_shape_value`
(https://docs.godotengine.org/en/4.0/classes/class_meshinstance3d.html);
proporção/perfil anime — nariz projeta além dos lábios no perfil, boca
~1/3 nariz→queixo (https://biorust.com/tutorials/face-proportions-anime/ e
https://www.animefacelab.com/tutorials/how-to-draw-anime-head-proportions/).
Aqui o alvo foi a geometria medida da M/V30, não regra genérica.

## Render e folhas (olhadas)
Godot 4.7.2, 40/40 PNG novos (D w50/w100 close 8 poses; A/C/D 3/4 35° +
perfil base/cum/titjob; C/D perfil DIAG sem cabelo), 0 SCRIPT ERROR,
morph encontrado em head_002 com peso lido de volta (probe_godot.json).
Reimport conferido por mtime: GLB D 17:35:56 < .scn importado 17:51:51 <
render 18:06:36 < folha 18:23:00 (`out/mtimes.json`). Colunas A/B/C do
close8 reusam renders da v1 (mesmo GLB/câmera, declarado na folha).
- `sheets/folha_close8_v30.png` sha256 `c8a432e3131f0fd588bd5989effaca9b42d1c620eef92613a8f4cad611db6bd9`
- `sheets/folha_tresquartos_perfil_v30.png` sha256 `fd4d5f3fa98af4cdcc23584bb3f1e643a2c4ed9b908927b26ef1e83e38df2779`
- `sheets/folha_perfil_DIAGsemcabelo.png` sha256 `32bf8552b930877b7f873d04996ba253269ea0c886c1d1ce6e847e1f85b14805`
V30 **sem equivalente direto** de close/perfil (contexto f_001/f_045 nas
folhas, declarado); ass/blow sem rosto no stage.

## Veredito honesto (olhado, sem decidir pelo Lucas)
D ataca a boca fina de verdade: w50 já lê lábio cheio, w100 lê lábio
largo/vermelho como a M, com crista do nariz suavizada, queixo encurtado
e bochecha cheia, olhos intactos e cum sem regressão. O 3/4 a 35° prova
nariz/lábio/queixo sem esconder cabelo; o DIAG de perfil mostra C com
nariz longo/pontiagudo × D com nariz curto, lábio projetado e queixo
redondo. Não fechou: perfil normal segue ocluído pelos cards (frente
cabelo depois17), cabelo capacete/bandas inalterado, w100 pode passar do
ponto no frontal (nariz quase some, boca forte vs V30) e há linha de
costura pescoço/mandíbula no close. Próximo passo: Lucas escolhe
A/B/C/D e peso nos prints; integração futura deve transplantar
material+COLOR_0+morph para o pacote unificado (não este GLB inteiro) e
coordenar com o cabelo depois17 quando ele fechar.

## Aprendizado
1. "Expressão da M" era geometria: morph de pose com delta labial zero não
   explica boca larga — medir o delta vértice a vértice separa geometria,
   morph e material sem achismo.
2. Morph autorado com peso comparável (w50/w100) entrega a dose ao Lucas
   sem presumir: um GLB, duas leituras, `max_local` proporcional ao peso.
3. Perfil normal com cards longos não valida perfil; 3/4 a 35° valida sem
   DIAG, e o DIAG rotulado prova o resto — nenhum dos dois finge ser o
   outro.

Arquivos: `BRIEF.json`, `front.json`, `checkpoint.json`, `DONE` (estado
vivo do checkpoint fora do manifesto, declarado), `build.py`,
`make_sheets.py`, `run_godot.sh`, `scripts/passo_fontes.py`,
`proj/render_rosto_v2.gd`, `out/` (fontes/metricas/julgamento/probe/mtimes
+ GLB D), `renders/` (40), `sheets/` (3), `logs/`, `MANIFESTO.json`
(hashes integrais até a etapa de folha; julgamento/relatório posteriores
com hash neste relatório e na entrega). Cópias GLB em `proj/` e cache
`.godot` são duplicatas regeneráveis. Plano final: plan . com todas as
etapas skip/hash confere após marcar o relatório.
