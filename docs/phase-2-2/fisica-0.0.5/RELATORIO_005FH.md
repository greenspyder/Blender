# 0.0.5fh — rosto/boca pesquisa internet + cabelo pronto CC0 (sobre fba7fba9 autorizada)

Folha/zoom/variantes: ~/workspace/scratch/fisica005fh-2026-12-20/
(folha_005fh.jpg base×final, zoom_005fh.jpg, cmp_varA-F.jpg,
zoom_varA-F.jpg, cmp_varE_other.jpg). Integrado, sem prova no
S25, 0.1/0.0.5 abertos. Lucas: rosto/boca incrivelmente feios,
pesquisar na internet e aplicar de uma vez; cabelo esquisito,
baixar um pronto. Skills rose_visual_validation e
rose_external_agent_rounds relidas (externo nao usado, cadeia
local custo zero). Pesquisa com fontes:
~/workspace/proactivity/pesquisa-rosto-boca-internet-2026-12-20.md

## Diagnostico provado
- Boca em repouso era elipse ABERTA de 78x35mm (loops ry grande
  sem morph no frontal): lia sorriso largo com dentes; na
  retirada lia arco de sorriso, labio superior invisivel.
  Pesquisa: repouso = fenda, cantos nao sobem, interior e a
  regiao mais escura do rosto, boca 0.75-0.95x distancia entre
  iris, largura na boca 0.55-0.70 da largura nos olhos.
- Cabelo: franja zig-zag capacete + mecha placa (dose saturada
  0.0.5ff). Mint CC0 limpo ja preparado aguardava encaixe.

## O que entrou (fonte/bake, defaults reproduzem GLB md5 e4f9b017)
- Boca: repouso fenda fechada (MOUTH_REST_SY0.26, MOUTH_SX0.62),
  morph boca_abre com abertura alvo absoluta por loop (~60mm
  interior, fora ancora na pele, cantos sobem pouco), bolsa
  interior bem mais escura, gradiente rim pele->labio, labio
  fonte mais estreito (LIP_SX0.95 SY1.65), material labio
  0.85/0.50/0.45. Contato segue runtime (mouth_open fisico,
  queixo nao avanca).
- Rosto: JAW_TAPER0.05 afunila bochecha/mandibula na banda
  y1.47-1.62; escalpo pintado mais baixo/escuro
  (SCALP_Y0 1.640, cor 0.16/0.13/0.20) mata mancha palida da
  tempora sob o cabelo novo.
- Cabelo Mint CC0 (cabelo_mint_cc0.glb + licenca junto na
  malha34) substitui franja/mecha assadas + hair.front.005 +
  hair.back, nada empilhado: SX1.0 SY0.80 SZ0.78 Y1.782
  Z0.032, cor 0.13/0.10/0.16, rigido no osso da cabeca.

## Variantes lidas no Godot real
A boca sozinha: retirada le boca aberta escura, frontal sem
sorriso/dentes. B Mint alto/recuado: testa enorme, fragmentos
na testa, rejeitada. C Mint frente/baixo/largo: franja cobre,
mancha de escalpo no topo. D boca estreita/canto baixo +
mandibula: frontal vira carranca (canto 3.5mm demais).
E escalpo pintado baixo/escuro: mancha some. F boca neutra
(canto 0, SX0.62, REST_SY0.26): final. Outras poses
(base/ride/titjob/amazon) sem quebra nova; medidas iguais.

## Medidas/testes
Blow funda 150,9mm no_limite, lateral 0,0, dobra 10,4;
retirada 45,9mm. Ride 92,6/9,0-9,1 t25 114,9/7,0; amazon
68,2/99,4 t25 67,6/62,3. PASS FAILURES 0: contact_physics,
blow_grossa_xray, internal_anatomy, male_body_toggle,
pose_registry_contract, blow_opening_contact. 0 SCRIPT ERROR.

## Residual honesto
Rosto ainda falta: mechas frontais do Mint leem fitas retas de
ponta rombuda, massa traseira placa/manto, bochecha plana,
boca frontal pequena com contorno escuro, fragmento rosa na
funda, lingua pontinho rosa na retirada, orelha palida na
ride. Diferenca ref×jogo ainda reconhecivel. Cadeia segue,
agente atras de agente.
