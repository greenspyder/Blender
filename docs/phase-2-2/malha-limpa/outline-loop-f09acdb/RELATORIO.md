# Outline loop f09acdb — colar amarelo, clavicula e filete rosa

Base de trabalho: `3ae8fe99` (inclui `f09acdb2`, outline frontal).
Lucas autorizou prosseguir apos o aviso da ponta `f09acdb`.
Folha: `~/workspace/scratch/outline-loop-f09acdb-2026-12-17/folha_ref_antes_depois.jpg`
(refs `blow_novas/d9988248` + b1/81 no topo; jogo antes/depois na
mesma camera/tempo/luz, sem UI, roupa OFF).

## Diagnostico (sondas renderizadas no Godot real)

- Pontinhos amarelos: nao eram outline nem especular. Era o
  `body_006` (`clothes.007`, albedo amarelo), escondido so na
  `blow_grossa` desde o loop15; fora dela lia como colar amarelo
  pontilhado sobre a clavicula. Na ref o choker e preto continuo.
- Clavicula/saboneteira: na blow o arco atual le abaixo do choker,
  mas na frontal em pe a mesma altura cai sob o queixo e duplica o
  choker. Variantes de altura do arco lidas na base e na blow:
  y+34 mm (base errada, blow certa), y+18 mm (meio-termo),
  y+8 mm (base certa, blow curta demais).
- Filete rosa junto da entrada: continuava sem o desenho
  procedural (`PatchLineartEntrada` escondido) e sumia escondendo
  a superficie `patch.mesh.anatomica`. Ou seja, era a malha do
  patch, nao o lineart desenhado da vagina/anus.

## Correcao (`pose_stage_core.gd`)

- Choker preto continuo desenhado em todas as poses, no eixo do
  pescoco (`DEF-spine.005 -> .006`); `body_006 clothes.007`
  original escondido em todas. Na blow a altura ja julgada fica
  (`neck_lerp 0.08`); nas demais a banda desce (`-0.25`) e le reta
  na frontal, sem efeito gravata-borboleta sob o queixo.
- Saboneteira: fora da blow o arco/cova desce 26 mm e recua 10 mm
  no frame do tronco; na blow fica como estava. Resultado: base
  frontal com choker preto e saboneteira desenhada abaixo dele,
  blow sem regressao.
- Filete rosa: superficie `patch.mesh.anatomica` com alpha 0 so
  em `base`/`opening`. O desenho procedural da entrada continua
  limpo e sem buraco visivel; nas poses de contato a superficie
  fica, para nao perder o selo ao redor da peca.

## Variantes renderizadas/lidas

- Choker raio 48/64 mm, frente 20 mm, baixo: baixo ficou (banda
  reta); raio maior alarga demais, menor nao muda a leitura.
- Clavicula y+34/y+18/y+8: nenhuma altura unica serve base e
  blow; ficou o deslocamento por pose (-26/-10 mm fora da blow).
- Sondas: sem `body_006` o amarelo some; sem patch lineart o
  filete fica; sem patch mesh o filete some.

## Medidas/testes

- Amarelo na frontal base (crop pescoço/clavicula): 911 -> 0 px.
- Filete removido: 216 px alterados na base tras e 142 px na
  opening aberta (diff antes/depois, limiar 18/255).
- Blow rasa no mesmo crop: 6 px de ruido, sem regressao visual.
- Folha de poses (base com roupa, ride, amazon, ass, boner, cum,
  titjob, blow, opening) lida inteira: choker preto sem flutuar,
  sem amarelo.
- PASS: `internal_anatomy`, `blow_grossa_xray` (FAILURES 0),
  `male_body_toggle`, `pose_registry_contract`,
  `teste_controles_02`, `v4_contact_limit`. Renders 0 SCRIPT ERROR.
- Sem prova no S25; 0.1 aberto.

## Residual honesto

- Entrada ainda procedural no zoom maximo; patch escondido so em
  base/opening, filete pode voltar em poses de contato se a
  superficie aparecer fora do selo.
- Saboneteira continua arco/cova desenhados, nao geometria.
- Choker em poses de costas fica sob o cabelo na maioria das
  vistas; leitura frontal/lateral conferida, nao homologada.
