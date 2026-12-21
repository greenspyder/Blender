# 0.0.5fs — métrica do vão do selo + proporções dos olhos (orto × tabela)

Sobre `fee5d88f` autorizada. Integrado, sem prova no S25, 0.1/0.0.5 abertos.
Skills `rose_visual_validation` e `rose_external_agent_rounds` relidas
(externo não usado, cadeia local custo zero).

## Erro de carregamento blow_grossa — diagnóstico

GLB íntegro: `DynamicInteraction/game/assets/hibana.glb` md5 da base
`3dcd6455` (= relatório fr), perfil `rig/hibana.tres` aponta
`res://assets/hibana.glb`, render da rodada carregou blow_grossa funda/
retirada e frontal sem `SCRIPT ERROR`. Um parse error real apareceu e foi
corrigido nesta rodada (aspas quebradas na linha do log `[selo]`, gerado
pela própria edição da métrica — script não carregava e a pose abria sem
Hibana). Se o erro persistir do lado dele: apagar
`.godot/imported/hibana.glb-*` e reimportar (cache velho segura GLB
antigo), e abrir pelo menu/cena do palco, não o `.glb`/script solto.

## Métrica do vão — o que estava errado (provado)

A métrica velha media todos os vértices `skin.lips` em ±40 mm a partir de
uma origem fora do centro, contra o maior raio de setor inflado, sem o
morph `boca_abre`: p10 −32 mm era vértice interno da boca, não o rim
selado. Correção espelhando o campo de contato (`_blow_cavity`):

- linha central real da haste (centro+raio por fatia) em vez da origem;
- banda ativa do lábio (±9 mm, estendida na funda);
- morph `boca_abre` incluído na leitura dos vértices;
- por setor angular (16): superfície do lábio mais perto da haste vindo
  de fora; mediana dos setores é o vão que realimenta (p10 de setor
  instabilizava o alvo — provado em variante);
- envelope da coroa medido da linha central (da origem inflava ~20 mm),
  nos dois lugares: campo de pin e métrica;
- realimentação com faixa sã −6..12 mm e teto ±0,03 (antes −10..20/±0,06
  com métrica inválida que nunca alimentava).

Leitura honesta: vão mediano do rim na funda −8,1 mm (lábio pressionado/
dentro do envelope, fora da faixa de realimentação — não alimenta alvo
nenhum nesta fase; pior setor −29,8 mm). A métrica agora mede o rim de
verdade e se recusa a alimentar quando está fora da faixa, em vez de
logar −32 mm inválido. Folha base×atual sem regressão visual do selo.

## Proporções dos olhos — orto × tabela

Medido da transformação do bake (primitiva: centro ±29 mm, meia-largura
17 mm; HW ≈ 208 mm): EW 64,6 mm = 0,31·HW (tabela 0,21–0,25), vão entre
olhos 0,61·EW (tabela 0,9–1,1), margem lateral 0,30·EW (tabela 0,8–1,1),
íris Ø 0,85·EW (tabela 0,45–0,60), EH/EW 0,35 (tabela 0,55–0,75).
Diagnóstico: olho largo em fenda, perto do meio e da lateral, íris
grande demais — é o "estranho" nomeado.

Variantes lidas no Godot real (funda/retirada/frontal + zoom frontal):

- B moderada `CEYE_SX1.55 X0.051 SY1.25 IRIS_RX0.0105/RY0.0115
  FILL0.034/0.040` — olho menos fenda, espaçamento lê. **Mantida.**
- C tabela cheia `SX1.40 X0.049 SY1.40` — olho pequeno/redondo demais.
- D B + boca frontal `MOUTH_REST_SY0.24 SX0.74 UP_SY1.30` — fenda limpa,
  menos dentes. **Final.**
- E D + olho 8 mm mais baixo (`CEYE_Y1.632`) — testa/franja pesam,
  rejeitada.

Defaults do bake atualizados (D); rebake A0.22 reproduz o GLB por md5
`a897c751`.

## Medidas/testes

Blow funda **150,9 mm** `no_limite`, lateral 0,0, dobra 10,4°; retirada
45,9 mm; ride 92,6/9,1, t25 114,9/7,0 no limite; amazon 68,2/99,4, t25
67,6/62,3. PASS FAILURES 0: `contact_physics`, `blow_grossa_xray`,
`internal_anatomy`, `male_body_toggle`, `pose_registry_contract`,
`blow_opening_contact`. Outras poses sem quebra nova.

## Residual honesto

Rosto ainda falta muito — franja reta pesada, nariz invisível, bochecha
plana longa, boca frontal ainda fenda pequena, massa lateral/traseira do
cabelo ainda placa (separada nas pontas), língua rosa menor na retirada,
amazon rosto distorcido e ele blob; vão do rim na funda segue pressionado
(−8,1 mm mediano) sem realimentar. Diferença ref×jogo ainda reconhecível.
