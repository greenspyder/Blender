# Parede garganta + canal: esticar ao diametro e comprimento (2026-12-17)

Lucas, vendo o raio-X: garganta e canal vaginal nao esticavam ao
tamanho da peca (fisica de contato, nao pose forcada) e ambos
devem ter comprimento maior. Ponta autorizada: 4a99986b.

## Diagnostico medido (Godot real, raio-X, sonda por profundidade)

- Garganta: tubo oval achatado (x0,50 / y0,26-0,30 do raio da
  haste) e comprimido no comprimento (0,85x ate 85 mm, cauda
  0,14x). Parede media 14-19 mm da linha central nos primeiros
  60 mm contra haste r~50 mm (parede dentro da peca); comprimento
  88 mm com a ponta a 142 mm na funda.
- Canal vaginal: tabela de raio 31-40 mm contra haste r~50 mm
  posada (parede dentro da peca, cruzamentos baixos por isso);
  cupula do fundo 16 mm atras da ponta encurtava a parede
  (along max 98 mm, profundidade 115 mm na ride t25).

## Mudanca

- Garganta (`pose_stage.gd`, pin do canal): oval largo x0,92 /
  y0,62 topo / 0,72 fundo (topo achatado p/ nao subir ao olho);
  comprimento acompanha a profundidade real (0,98x ate 140 mm,
  cauda 0,35x afinando alem da ponta).
- Canal (`canal_wall.gd`): tabela 38/44/48/54/50 mm (diametro
  real + folga fina), MAX_DISP 45->60 mm; cupula 18 mm alem da
  ponta com raio 40 mm (canal mais comprido).

## Medidas depois

- Garganta funda: parede media 35-43 mm (20-80 mm de
  profundidade), comprimento 159 mm (era 88), profundidade
  142,0 mm / lateral 0,0 inalteradas. Rasa 63,3 mm inalterada.
- Canal ride t25: parede media 37-45 mm (era 27-34),
  comprimento 154 mm (era 115), along max 136 mm (era 98);
  profundidade 115,0 mm no_limite inalterada. Vista normal sem
  canal vazando da pelve.

## Testes PASS

canal_wall, internal_anatomy, blow_grossa_xray (FAILURES 0),
male_body_toggle, pose_registry_contract. 0 SCRIPT ERROR.
Sem prova no S25; 0.1 aberto. Kimi/Venice nao acionados.

Renders/sonda: ~/workspace/scratch/canal-garganta-fisica-2026-12-17/
(base/, candB/, folha_ref_antes_depois.jpg, folha_canal_zoom.jpg).
Residual: parede ainda oval menor que o circulo cheio da peca na
garganta (topo achatado anatomico); glande ainda aparece a
esquerda da parede no raio-X ride t25 (aim, nao calibre).
