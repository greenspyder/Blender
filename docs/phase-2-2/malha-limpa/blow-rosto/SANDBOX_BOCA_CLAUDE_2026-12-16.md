# Sandbox generico de boca (Claude) — verificacao, import Godot e porte manual

Data: 2026-12-16. Sandbox generico (fala/bocejo/mastigacao, cabeca
procedural, sem produto): cavidade oral autorada, mandibula
rotacao+deslize, lingua com solver de colisao. Verificado e
portado manualmente o aplicavel; nada do sandbox entrou como
codigo copiado no jogo.

## Verificacao (Muse)

- Renders dele lidos: cavidade autorada e a unica rota que le
  boca aberta (interior escuro 34,5% contra 19,1% maximo da
  malha fechada com pinagem/corretivo, que le placa rosa).
  Antes/depois do bocejo confere; verde no "antes" e artefato
  da rota ingenua.
- Medidas reproduzidas: `medir.py` rodado aqui (stub cv2 so
  para rotulo/resize de render; medicao em core.c/rig.py sem
  cv2). `resultados.json` identico ao dele, 0 diferencas.
  Final bocejo: cruzamentos 0, olho/bochecha 0,00 mm, area
  min 0,397, virada do queixo 33,8 graus (limite 42,3),
  concavidade nova = 1 (o FAIL nomeado dele, 2,07 graus).
  TH ponta-labio 2,98 mm (limite 3,0), L ponta-dentes
  1,51 mm, cruzamentos da lingua 0.
- Tempo de reproducao aqui ~5 min (ele declarou ~50 s na
  maquina dele); numeros iguais.

## Import no Godot 4.7.2 (o que ele nao pode rodar)

- `head_cavity.gltf` importa: cena Armature/Skeleton3D/Head,
  12 ossos, blendshape `jaw_open_corr`.
- `face_driver.gd` como veio NAO parseia: `func _set(...)`
  colide com `Object._set(StringName, Variant) -> bool`.
  Renomear para `_set_bone` resolve; com isso o driver roda,
  solver da lingua incluso, 0 SCRIPT ERROR.
- O glTF traz COLOR_0 mas nenhum material: sem
  `vertex_color_use_as_albedo` o Godot renderiza branco.
  Com material override, as cores dele aparecem.
- Renders nossos (repouso/bocejo30/TH/L x frente/3-4/perfil/
  zoom) conferem com os dele: cavidade escura com dentes e
  lingua no bocejo, queixo redondo no perfil, ponta da lingua
  no labio inferior no TH e levantada no L.
- Folha: `scratch/claude-boca-2026-12-16/folha_godot_import.jpg`.

## Porte manual para blow_grossa

Ja existia equivalente: cavidade em meia do palco
(`_blow_cavity`, rosto zerado em 88909bc) = rota da cavidade
autorada dele; difusao da cavidade = corretivo de garganta
dele; lingua sob a haste com pressao do palco.

Novo nesta rodada, em `hibana_blow_grossa.gd`:
- Deslize do condilo: rotacao + translacao para a frente
  depois de ~4 graus, f = clamp((alfa-4)/26)^1,2, 26 mm no
  pico de 30 graus dele escalado para a nossa mandibula de
  ~14 graus (~8 mm no pico), aplicado em DEF-jaw e DEF-chin.
  Sinal medido no palco: -Z local avanca o queixo (+Z recuava
  ~8 mm, variante descartada olhando a medida).
- Fade do queixo ao longo do perfil: DEF-chin.001 acompanha
  metade da descida extra + metade do deslize (nunca fade por
  altura, achado dele).

Medido antes/depois (mesma camera/tempo/luz, prints nossos):
- Queixo avanca no pico: t75 z -510,2 -> -518,2 mm
  (+7,9 mm para a frente da boca); t0 +2,9 mm; t50 +2,6 mm;
  t25 sem mudanca (mandibula abaixo do inicio do deslize).
- Garganta sem regressao: profundidade 81-84 mm, lateral ~0,
  selo e lingua nos mesmos numeros.
- Imagem: diferenca sutil no zoom do queixo, sem espinho
  novo; boca segue coberta pela peca/cabelo no perfil e o
  selo nao le anel fechado em zoom (residual conhecido).
- Folhas: `scratch/claude-boca-2026-12-16/folha_blow_glide_antes_depois.jpg`
  e `folha_blow_glide_zoom.jpg`.

Testes: blow_grossa_xray_test 14/14, internal_anatomy_test
PASS, teste_controles_02 PASS, renders 0 SCRIPT ERROR.
Sem prova no S25; 0.1 segue para julgamento do Lucas.
