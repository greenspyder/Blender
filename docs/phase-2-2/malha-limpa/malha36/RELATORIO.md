# malha36 — cabelo preto na malha, mecha atrás da orelha, olho maior

Sobre `21a92bfc` (malha35). Residuais atacados: franja domo
roxo-cinza, mecha lateral massa roxa cobrindo a orelha, olho
planar pequeno. Tudo no GLB (`bake_rosto_glb.py`, defaults =
final, reproduz o GLB por md5); física de contato segue runtime.

## Variantes renderizadas/lidas (Godot real, zoom rosto funda+rasa)
- A cabelo neutro preto (material 0,11/0,105/0,115, vertex color
  sem viés roxo, strand mais escuro): domo roxo-cinza virou preto
  como a ref `d9988248` — ganho claro.
- B A + mecha lateral atrás da orelha (cz 84→40 mm, meia-largura
  58→46 mm, cx 118→124 mm): orelha e mandíbula reveladas como na
  ref, massa roxa sobre a bochecha sumiu.
- C B + domo mais baixo (altura franja 178→165 mm no E; C testou
  155) e pontas maiores: domo menos capacete.
- D C + olho maior (x1,08/y1,15, íris x1,08): olho mais legível.
- E final: D equilibrado (franja 165 mm, olho x1,06/y1,12, íris
  x1,06, mecha mais curta 162→135 mm — lâmina longa do B/C/D
  encurtada). Lido na folha: cabelo preto, orelha/mandíbula
  visíveis, olho maior semicerrado, sem variante feia/engraçada.

## Medidas/testes
Funda 142,0 mm / rasa 63,3 mm, lateral 0,0/0,2 mm, dobra 6°
inalteradas; diff final×base >10: 100.109 px funda / 108.585 px
rasa. PASS: blow_grossa_xray (FAILURES 0), internal_anatomy,
male_body_toggle, pose_registry_contract. 0 SCRIPT ERROR.

## Residual honesto
Franja ainda domo liso (preto, sem relevo de mecha legível),
faixa roxa interna do cabelo de trás, olho desenho planar agora
na malha, arranhões cinza na bochecha, contato boca/peça com
fio rosa. Diferença ref×jogo ainda reconhecível — cadeia segue.
Kimi malha em paralelo: ponta conferida antes do push
(`21a92bfc`, sem commit dele ainda); conflito a julgar quando
ele pushar, mantendo o melhor dos dois. Sem prova no S25;
0.1 aberto.
