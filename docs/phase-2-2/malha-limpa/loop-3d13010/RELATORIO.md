# Loop 3d13010 — saliva visível, anel, língua, bochecha, pernas (2026-12-16)

Base: `3d13010` em `rose/menu-v2`. Folha lida antes de entregar:
`scratch/loop-3d13010-2026-12-16/folha_ref_antes_depois.jpg`
(referência d9988248 em cima, antes/depois palco e zoom embaixo).

## Diagnóstico
O anel ovalado anterior tinha altura 0,84×raio: topo/base ficavam dentro
da haste e só o arco frontal aparecia sobre o punho pálido. A língua
descia como aba/gota. Não havia saliva: haste seca, sem brilho nem fio.

## Integrado
- Anel: raio 59–63 mm acompanhando a haste, oval mais alto (1,02×)
  que largo (0,92×), à frente do punho; punho labial mais rosado
  (escala de albedo) e banda da cavidade dos lábios mais curta
  (along_max 35→18 mm) para não esticar manga de pele.
- Saliva visível igual à referência: 4 elipsoides translúcidos
  brilhantes no palco — brilho molhado ao longo da haste fora da boca,
  fio escorrendo do lábio inferior, gota na ponta e ponte fina
  lábio→haste. Comprimento segue o vaivém (retirada estica, mergulho
  recolhe) e a lubrificação do canal (`canal_state.lubrication`).
  Nenhum vértice do rosto é tocado.
- Língua menor/mais alta sob a haste; bochecha 28→34 mm/lado só por
  osso; câmera do palco mais perto cortando as pernas dele à esquerda
  sem cortar cabeça/peitos dela.
- Variantes rejeitadas olhando o print: anel recolhido ao plano dos
  lábios (sumiu), língua maior/mais baixa (gancho vermelho), saliva
  alpha 0,55 (invisível sobre pele clara).

## Medidas
32 renders finais ON/OFF no Godot real, 0 SCRIPT ERROR. Canal sem
regressão: profundidade 18,9/22,7/23,5/17,7 mm e lateral
10,1/14,5/21,0/7,1 mm (t00/t25/t50/t75), iguais ao antes. Anel
59–63 mm sobre haste 58–63 mm.

## Testes
PASS: blow_grossa_xray_test, v4_contact_limit_test,
internal_anatomy_test, teste_controles_02, male_body_toggle_test.
Sem prova no S25; 0.1 segue aberto.

## Residuais honestos
Melhorou, não fechou: em perfil o anel ainda lê arco frontal sobre
punho pálido, não anel fechado inteiro como d9988248; a saliva lê
brilho/fio fino, ainda discreta no palco; língua segue aba pequena;
bochecha menos cheia que a referência; pernas/massa dele à esquerda
estranhas com corpo ON (OFF resolve a leitura).
