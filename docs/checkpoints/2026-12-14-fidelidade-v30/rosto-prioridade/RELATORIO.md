# Rosto prioridade — diagnóstico por pacote + protótipos A/B/C (2026-12-14)

ROSE/Hibana 0.0.10 rumo 0.1 (não 0.2). Scratch `rosto-prioridade-2026-12-14/`,
**sem integração/commit/push, sem dose presumida**, proj-hibana/protegidos
intocados, peito H16 estacionado. Checkpoint obrigatório (Lucas 2026-12-14
12:51): `BRIEF.json` + `front.json` gerados por `gerar_frente.py`, biblioteca
única via `PYTHONPATH=~/workspace/scratch/infra-checkpoint-frentes-2026-12-14`
(sem cópia/fork), retomada provada após restart da VM (plan: fontes/build
skip por hash, render refeito).

Validação SEM ROUPA; V30 lado a lado com o jogo na mesma pose/enquadramento
do vídeo ou declarar sem equivalente direto; print isolado não basta;
portão `max_local`; Lucas/PC/S25 portão final. DIAG hide somente
`dress_001*`+`panties_001*` (hidden=11), nunca `body_010*` (casaco visível).

## Diagnóstico: não é a pose, é o pacote (separado por causa)
Comparando GLB a GLB o pacote atual do cabelo (`depois16b`, folha rosto
sha256 `f518867ef711ae54da446026d2aab1ff772cbc9ff9f804e43b1f2ff1ca3df108`)
com o pacote rosto M (`varianteL80M60`, cum aprovado não regredido):
- **Textura/material (causa nº1)**: 16b perdeu o `COLOR_0` (vertex color/
  blush) da `skin.face`, o fator pálido `skin.face.003.vc`
  (0,911/0,656/0,492) virou tan (0,704/0,467/0,306), `skin.lips` vermelho
  (0,638/0,147/0,147) virou cor de pele — boca some — e `skin.001`/
  `skin.face.004` escureceram igual. É por isso que o close do cabelo16 lia
  bronzeado/boca minúscula e a folha M lia pálido/boca larga, na mesma pose.
- **Malha**: face mais estreita/alongada no 16b (largura 139,0 vs 146,0 mm;
  altura 206,9 vs 199,0 mm) e boca menor (27,5×6,2 vs 32,5×9,8 mm).
  **Olhos: bbox idêntica** (73,58×20,26 mm) — olho não é o problema.
- **Cabelo**: capacete/bandas/franja reta continuam (frente cabelo, dose
  aberta) e ocluem o perfil inteiro nesta câmera.
- **Câmera/expressão**: close 0,55 m/FOV35 amplifica nariz/queixo; head do
  16b não tem os morphs da M (corr_head_*), então a boca larga da M é em
  parte expressão, não só bbox. Cum aprovado (2026-12-12) não generaliza:
  o estranho era pacote/folha, não a pose cum.
- Referências (proporção anime: olhos ~1/2 da altura, boca ~1/3
  nariz→queixo, rosto ~5 larguras de olho): https://biorust.com/tutorials/face-proportions-anime/
  e https://www.animefacelab.com/tutorials/how-to-draw-anime-head-proportions/
  — aqui o alvo foi restaurar o pacote aprovado, não aplicar regra genérica.

## Protótipos renderizáveis (Lucas decide A×B×C)
- **A_mat** sha256 `4ad8263549824ac61e159c4847f5fbe765eb054b143a4c21c4a059a8ab9e20e0`:
  só material + `COLOR_0` transplantado da M (10741 vértices, corr_y 0,9993).
  `max_local` deslocamento = 0,0 mm.
- **B_mat_boca** sha256 `a1074c255561c5f6ba00d1fcffd0bfefe79dd9fd22304c08dedb53789ab95719`:
  A + lábios reescalados ao bbox da M. `max_local` = 4,731 mm.
- **C_completa** sha256 `8d736d193609caa91aa785a110347b3fdb3cf7d4d43567013cf9d9100f44db24`:
  B + bochecha com falloff até a largura da M (olhos/lábios/cabelo intocados).
  `max_local` = 4,731 mm.
Render Godot 4.7.2: 44/44 PNG (ref16b/A/B/C × close 6 poses + perfil
base/cum/titjob + front ass/blow), 0 SCRIPT ERROR, reimport conferido
(.import mais novo que GLB). Um Godot/projeto via /proc; contenção alta
(load 20–40) e 1 restart de VM no meio — checkpoint retomou sem refazer o
que conferia. Folhas grandes olhadas:
`sheets/folha_close_8poses_v30.png` sha256 `5871b6b3bcbf689b83ede2bc57dcce142bfbb9c5352572ad5bc3cae23b67996d`,
`sheets/folha_perfil_v30.png` sha256 `b0608d632f238683f7de845d334a2804c8154cec2af41bfda69805a0aa9e176f`.
V30 **sem equivalente direto** de close (declarado nas folhas, contexto
f_001/f_045 ao lado); ass/blow sem rosto no stage.

## Veredito honesto (olhado, sem decidir pelo Lucas)
A já devolve a leitura aprovada (pálido, blush, boca vermelha, cum sem
regressão) em todas as poses de close; B alarga a boca um pouco (ainda
linha fina); C enche a bochecha sutilmente e desalongua o rosto. Não
fechou: cabelo capacete/bandas, crista do nariz, queixo longo, perfil
ocluído pelos cards, boca fina vs M/V30. Próximo passo sugerido: Lucas
escolhe A/B/C nos prints; integração deve transplantar material+COLOR_0
para o pacote unificado (não o GLB inteiro daqui) e a frente cabelo ataca
capacete/perfil.

## Aprendizado
1. "Rosto estranho" era regressão de pacote entre frentes (material/
   COLOR_0 perdidos no caminho cabelo), não defeito de pose — comparar
   GLB a GLB por material/atributo acha em minutos o que folha a folha
   não separa.
2. Restaurar bbox da boca não restaura expressão: sem os morphs do head,
   a boca continua linha fina.
3. Perfil com cards laterais longos não valida perfil: precisa 3/4 ou
   cabelo afastado, senão a folha finge que validou.

Arquivos: `BRIEF.json`, `front.json`, `checkpoint.json`, `DONE`,
`build.py`, `make_sheets.py`, `run_godot.sh`, `scripts/passo_fontes.py`,
`proj/render_rosto.gd`, `out/` (fontes/metricas/julgamento/probe + 3 GLB),
`renders/` (44), `sheets/` (2), `logs/`, `MANIFESTO.json` (hashes integrais).
Cópias GLB em `proj/` e cache `.godot` são duplicatas regeneráveis.
