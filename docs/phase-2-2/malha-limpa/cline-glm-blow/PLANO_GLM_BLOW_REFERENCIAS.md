# Plano GLM blow — referências × jogo, item a item (2026-12-16)

Tarefa: plano de fechamento da `blow_grossa` contra as referências existentes
**no repo**, sem inventar alvo fora dele. Só este documento; nenhum código,
malha, commit ou push foi tocado.

- Ponta lida: `rose/menu-v2` em `b26b9ab` (últimos commits de blow:
  `28a062f` "Fill blow portrait, lower fringe, seal lips on shaft" e
  `b26b9ab` "Hide canal leak from groove, narrow opening patch, seat hands
  on crown").
- Personagem: BUBUROSTO (Hibana). Peça no tamanho normal duro como teto,
  nunca encolhida (ordem do Lucas em `lista-consolidada-gaps-0.1.md`
  §"Ajuste geral do pênis").
- Regra vigente que limita todo gap abaixo: **não deformar o rosto para
  inserir a peça** (`blow-rosto/ANEL_LINGUA_MECHA_2026-12-16.md`,
  `blow-rosto/CAVIDADE_BUCAL_2026-12-16.md`); rosto só por osso/câmera/
  geometria de anel, nunca por campo de vértice na pele do rosto.
- Método de prova obrigatório em todos os gaps: render no Godot real
  (jogo), sem roupa/UI, **mesma câmera e mesma luz antes/depois**, folha
  referência em cima × antes/depois embaixo, lida inteira antes de declarar
  melhora; canal medido antes/depois nas mesmas fases; 0 `SCRIPT ERROR`;
  suíte `blow_grossa_xray_test`, `internal_anatomy_test`,
  `v4_contact_limit_test`, `teste_controles_02`, `male_body_toggle_test`
  sem regressão. Padrão de montagem de folha: `docs/phase-2-2/malha-limpa/
  folha_base.py` (PIL, colunas rotuladas, célula "SEM RENDER" quando falta).

---

## 1. Referências que existem no repo (caminhos exatos)

Tudo abaixo foi conferido com `ls`/`grep` nesta sessão. Nada aqui é
inventado; o que não está no repo está declarado como ausente.

### 1.1 Presentes no repo

| Referência | Caminho exato | O que dá |
|---|---|---|
| Índice de prints de comparação | `docs/phase-2-2/reference_frames/README.md` | Onde comparar cada frente; avisa que frames densos dos vídeos ficam fora do repo |
| Folha diagnóstica 9 poses | `docs/phase-2-2/reference_frames/folha_diagnostica_9poses_53b148d.jpg` | Referência de vídeo × jogo sem roupa (palco + perfil) na ponta `53b148d`; base da lista consolidada de gaps |
| Folha opening | `docs/phase-2-2/reference_frames/folha_opening.png` | Pose `opening` ref × jogo (fora do escopo blow, listada por completude) |
| Folhas por pose (8) | `docs/phase-2-2/reference_frames/folhas_poses/folha_blow.png` (+ `folha_base/ride/amazon/ass/boner/cum/titjob.png`) | V30 em cima (3 frames rotulados), jogo embaixo (posterior, zoom posterior, três-quartos pair); rodapé com a diferença declarada |
| Relatório das folhas | `docs/phase-2-2/reference_frames/folhas_poses/RELATORIO.md` | Defeitos por pose; ressalva de que os quadros do jogo são de renders antigos |
| Prints Blender dela, 8 poses × 7 vistas | `docs/phase-2-2/reference_frames/blender_hibana/` — para blow: `blow_frontal.png`, `blow_perfil.png`, `blow_posterior.png`, `blow_tresquartos.png`, `blow_zperfil.png`, `blow_zpost.png`, `blow_ztres.png` (+ `README.md`) | Forma/silhueta da fonte (Eevee, luz ≠ jogo, sem masculino/peça); blow frame 660, foco 630–775 |
| Referência 5e — introdução completa | `docs/phase-2-2/REFERENCIA_BLOW_INTRODUCAO_5E.md` | Leitura frame a frame: lábios selados perto da base, glande proporcional sem escada, garganta alargando por dentro, haste molhada, boca selando na retirada, teto anatômico com engasgo, nunca deformar o rosto |
| Especificação de reprodução | `docs/phase-2-2/VIDEO_REPRODUCTION_SPEC.md` | Regras transversais (contato segue segmento, câmera ≠ pose, expressão em estados, retirada como estado) |
| Análise de vídeos | `docs/phase-2-2/video-analysis.md` | V3 (oral POV frontal), V7 (oral com mão), V9 (oral de perfil) — postura, câmera, contato |
| Análise de estados | `docs/phase-2-2/video-state-analysis.md` | Saliva × fluido de clímax (origem/direção distintos), pausa pré-clímax, expressão por estados |
| Lista consolidada de gaps | `docs/phase-2-2/lista-consolidada-gaps-0.1.md` | Peça estranha, garganta/canal, clipping, blow rosto derretido/olhos, ajuste geral do pênis (teto = tamanho normal duro, dobra só inserida, canal dentro do corpo dela) |
| Estado blow herdada | `DynamicInteraction/game/poses/hibana_blow.gd` (1404 linhas) | FPS 19,8; `LIP_APERTURE_OPEN_MM 70`; `HEAD_STOP_FRAME 684` (parada herdada); `STROKE/LOOP_PERIOD_FRAMES 18` |
| Estado blow_grossa | `DynamicInteraction/game/poses/hibana_blow_grossa.gd` (311 linhas) | Loop 1,10 Hz; `APERTURE_OPEN_MM 96`; `GAZE_UP_RAD -0,260`; `TORSO_YAW 0,14`; `GROSSA_CAMERA_EYE/LOOK`; língua/bochecha/mandíbula por osso |
| Palco (câmera, selo, anel, engasgo, peça) | `DynamicInteraction/game/ui/menu_v2/pose_stage.gd` (5782 linhas) | `_is_blow_pose()`; glande −10%/escada suave (~linhas 4925–4950); teto anatômico 60 mm (~3877); `_blow_cavity` |
| Teto anatômico | `DynamicInteraction/game/ui/menu_v2/internal_anatomy.gd` linha 56: "60 mm = teto de engasgo" | Profundidade máx da garganta |

### 1.2 Citadas mas NÃO versionadas no repo (nunca usar como alvo sem pedir)

- **`d9988248`** — vídeo de referência da boca/anel/saliva. `find . -name
  "*d9988248*"` não retorna arquivo no repo. Existe só como citação em
  relatórios (caminhos exatos das citações):
  `docs/phase-2-2/malha-limpa/blow-ref-max/RELATORIO.md`,
  `.../loop-411e7fb/RELATORIO.md` (frame a frame, 27 quadros),
  `.../loop-4ddd9fe/RELATORIO.md`, `.../loop-14258a0/RELATORIO.md`,
  `.../loop-cbb1072/RELATORIO.md`, `.../loop-3d13010/RELATORIO.md`,
  `.../loop-3d9f1fa/RELATORIO.md`, `.../loop-35c34b8/RELATORIO.md`,
  `.../loop-512b375/RELATORIO.md`, `.../loop-ddd3bcf/RELATORIO.md`,
  `.../blow-rosto/ANEL_LINGUA_MECHA_2026-12-16.md`,
  `.../blow-rosto/AJUSTE_MUSE_952361d.md`,
  `DynamicInteraction/game/ui/menu_v2/pose_stage.gd:4933` e
  `DynamicInteraction/game/poses/hibana_blow_grossa.gd:286`. Os quadros dele
  usados nas folhas anteriores ficam em `scratch/loop-*-2026-12-16/` (fora do
  repo, mesmo regime do §"O que NÃO está no repo" do
  `reference_frames/README.md`).
- **V10 "Hurry up already"** — sem nenhum arquivo no repo. Citada em
  `pose_stage.gd:4933` ("haste visível ~1,2× a altura do rosto"),
  `hibana_blow_grossa.gd:286` (olhar para cima) e
  `DynamicInteraction/game/gameplay/sex_positions.gd:20-21` (boca a y~0,42
  do quadro, V3 0,39 / V10 0,42). `grep -rni "hurry"` só acha
  `docs/phase-2-2/malha-limpa/loop-1dab89f/RELATORIO.md` ("Hurry/V30: boca
  abrindo com rosto erguido"). Alvo derivável só desses trechos citados.
- **5e** — o vídeo `5edcd3fc…a092.mp4` e a folha
  `scratch/loop-698a181-2026-12-16/ref5e/folha_ref5e.jpg` citados em
  `REFERENCIA_BLOW_INTRODUCAO_5E.md` estão fora do repo; o repositório tem
  só o documento de leitura.

### 1.3 Leitura dos renders atuais de medição (`measure2-out/renders/`)

Lidos nesta sessão (`blow_front_on/off.png`, `blow_rear_on/off.png`):

- São da pose **herdada `blow`** (UI "Pose: Oral / Blow"), não da
  `blow_grossa` — servem de "antes" histórico, não de estado atual.
- Frontal ON/OFF: ela diagonal/flutuando sem apoio legível, uma perna
  esticada ao alto, homem pálido fundido atrás, **sem contato peça×boca
  legível**; cabelo lê **lilás/rosa** (estado anterior ao preto de
  `cabelo-preto-franjinha`); mão dele em garra solta no quadro.
- Traseira ON/OFF: vista de cima/atrás, cabelo lilás em lâminas largas,
  homem branco de bruços fundido sob ela; a parte julgada (boca/garganta)
  não aparece em nenhuma das duas vistas.
- Conclusão de método: a ponta atual precisa de render fresco da
  `blow_grossa` para julgar; os quatro PNGs provam só o defeito de origem
  (pose herdada sem encenação) — coerente com
  `lista-consolidada-gaps-0.1.md` item 8 e `folhas_poses/RELATORIO.md`
  §blow ("Não julgável para fidelidade ao ato 3 nestes renders — precisa

---

## 2. Comparação item a item — status

Legenda: **OK** = atendido com evidência de render lido; **GAP** = em
aberto, detalhado no §3; **OK\*** = atendido com residual nomeado que não
reabre sozinho.

| # | Item | Status | Evidência principal |
|---|---|---|---|
| 1 | Composição e câmera retrato e paisagem | **GAP 1** | `blow-ref-max` fechou espelho/-X, mas tronco diagonal + mesa no quadro; nenhuma variante paisagem validada |
| 2 | Rosto intacto | **OK\*** | `blow-rosto/CAVIDADE_BUCAL_2026-12-16.md`: face 2370→**0** cruzamentos em 8 fases, só por osso/cavidade; pino recusa vértice de olho/cílio/sobrancelha (`blow-rosto/RELATORIO.md`) |
| 3 | Franja e cabelo preto | **GAP 2** | `cabelo-preto-franjinha/RELATORIO.md`: preto fechou; residual "franja ainda em arco (ref é reta e mais baixa); mecha lateral longa até o peito" |
| 4 | Íris castanha clara | **OK** | `franja-iris/RELATORIO.md`: textura `hibana_eyes_castanho_claro.png` (teal→199,130,78), "visível mesmo com olhar no limite v3" |
| 5 | Blush | **GAP 3** | `cabelo-preto-franjinha` residual: "blush ainda mancha sob os olhos e menor que a referência"; `loop-14258a0`: "ainda discreto no palco" |
| 6 | Boca com lábios pálidos selando, sem círculo estranho | **GAP 4** | `CONTINUA_7F950DD`: "ainda lê linha vermelha sob a haste, não anel labial fechado"; `blow-ref-max`: "anel rosa mais saturado que o lábio da referência" |
| 7 | Projeção só na retirada/sucção | **OK** | `loop-4ddd9fe`: "projeção só na retirada −15 mm / mergulho +3 mm (regra Lucas)"; reafirmado em `loop-14258a0` (−10/+4) |
| 8 | Língua por baixo | **GAP 5** | `loop-411e7fb` residual: "língua segue aba pequena sob a haste"; `blow-rosto/RELATORIO.md`: fase rasa t75 ~58 mm da ponta ao lábio |
| 9 | Bochecha cheia | **GAP 6** | `loop-411e7fb`/`cabelo-preto-franjinha`: "bochecha menos cheia que a referência" (hoje 46–48 mm/lado por osso) |
| 10 | Saliva visível | **GAP 7** | `loop-411e7fb`: "saliva ainda discreta no palco… não dominam como na referência"; `franja-iris`: "ovals brancos no zoom" |
| 11 | Garganta alargando por dentro | **GAP 8** | `garganta-centrar`: raio 2→5 mm + tubo centrado fechou a métrica; residual "tubo ainda lê balão/aba pontuda atrás do pescoço (topologia do tubo autorado)" (`loop-cbb1072`) |
| 12 | Peça curva só inserida, reta e dura ao sair | **OK\*** | `garganta-centrar`: "rasa/saindo (≤25 mm) reta e dura; aprofundando… até 12°"; residual: dobra medida oscila 1,0° com o track do ciclo |
| 13 | Glande proporcional sem escada | **GAP 9** | `pose_stage.gd:4925-4950` (haste −10% oral, glande 0,90/0,97, transição pelos pesos); `loop-4ddd9fe` residual: "glande ainda lê banda distinta da haste" |
| 14 | Profundidade e limite anatômico 60 mm com engasgo e retração | **OK** | `internal_anatomy.gd:56` "60 mm = teto de engasgo"; `pose_stage.gd:3877`; `garganta-centrar`: máx 54,0 mm; `loop-cbb1072`: 58,0 mm "no limite" |
| 15 | Ritmo 1,0–1,2 Hz sem parar | **OK** | `blow-grossa-loop/RELATORIO.md`: ciclo 18 frames a 19,8 fps = 1,10 Hz, `is_frozen()` sempre falso, teste de loop PASS |
| 16 | Peitos redondos para a câmera sem tocar H16 | **GAP 10** | `cabelo-preto-franjinha`: ORG-spine.003 0,72 rad virou os peitos sem tocar H16 (DEF-breast L/R intactos, medido); residual "mamilos mais pontudos que a referência", tronco diagonal |
| 17 | Tronco ereto e cintura | **GAP 11** | `franja-iris`: STRAIGHTEN_PITCH −0,19 + câmera recuada; residual "tronco ainda diagonal com mesa no quadro (referência é ereta, cintura p/ cima)" |
| 18 | Ele cortado à esquerda | **GAP 12** | `blow-ref-max`: giro −60° do corpo dele + câmera fechou a composição; residual `loop-411e7fb`: "pernas/massa dele a esquerda ainda estranhas com corpo ON (OFF resolve a leitura)" |
| 19 | Veias só relevo sem cor | **OK** | `loop-14258a0`: "albedo da haste/glande branco puro (zero cor de veia), normal xy 1,7×; no print a linha marrom sumiu; relevo lê no brilho molhado" |

Resumo: **7 itens OK/OK\*** (2, 4, 7, 12, 14, 15, 19) e **12 gaps abertos**

---

## 3. Gaps — evidência, causa, mudança, prova, aceite, risco, variante rejeitada

Cada gap traz: **Evidência** (arquivo + trecho/valor), **Causa provável**,
**Mudança concreta** (arquivo, função, parâmetro), **Folha** (como renderizar
ref × antes × depois com a mesma câmera e luz), **Aceite** (medida), **Risco**
(piorar rosto/corpo) e **Variante a rejeitar**.

### GAP 1 — Composição e câmera: retrato e paisagem (item 1)

- **Evidência:** `blow-ref-max/RELATORIO.md` §"Leitura honesta": "tronco
  ainda diagonal p/ baixo a direita com a mesa no quadro (a referência corta
  na cintura)". `franja-iris/RELATORIO.md` residual: "tronco ainda diagonal
  com mesa no quadro e perna dele dominando a esquerda". A câmera atual é
  uma só: `hibana_blow_grossa.gd` `GROSSA_CAMERA_EYE :=
  Vector3(-0.24, 1.05, -0.98)` / `GROSSA_CAMERA_LOOK :=
  Vector3(0.42, 0.85, -0.45)` — orientação retrato; **não existe variante
  de câmera paisagem validada em nenhum relatório da pasta**.
- **Causa provável:** a câmera foi recuada/espelhada para caber "ele cortado
  à esquerda" sem recorte de mesa; o enquadramento da referência (d9988248)
  corta na cintura, o palco mostra a mesa/cama inteira no rodapé.
- **Mudança concreta:** `pose_stage.gd`, bloco da cama/mesa do blow
  (~linha 3037): recolher/escurecer a mesa no enquadramento da
  `blow_grossa` (a referência corta na cintura) — baixar o alvo vertical da
  câmera para o peito e subir o plano de corte do fundo, sem mexer em
  `GROSSA_CAMERA_EYE/LOOK`, que já fecha o close. Para paisagem: par
  alternativo `GROSSA_CAMERA_EYE_LAND/LOOK_LAND` em `hibana_blow_grossa.gd`
  (mais recuada, mesma linha de mira), escolhido em `camera_eye()` quando o
  aspecto da janela for > 1.
- **Folha:** ref (frame da d9988248 rotulado) em cima; abaixo, mesma câmera
  do palco, mesmos tempos t=0/0,25/0,5/0,75, luz do palco, corpo dele ON e
  OFF, retrato e paisagem lado a lado; montagem PIL no padrão
  `folha_base.py`; folha lida inteira antes de declarar.
- **Aceite:** cintura no quadro inferior sem mesa dominando (leitura da
  folha); canal sem regressão nas 4 fases (profundidade/lateral iguais ao
  antes, método `garganta-centrar`); 0 `SCRIPT ERROR`.
- **Risco:** mexer na mira pode regressar o selo (a mira re-mira o par na
  garganta; `cabelo-preto-franjinha` registrou variant que cortava peitos e
  regredia canal 22,8→18,5 mm). Guarda: medir canal antes/depois e reverter
  se lateral > 10 mm.
- **Variante a rejeitar:** aproximar mais a câmera (já tentado em
  `ANEL_LINGUA_MECHA_2026-12-16.md`: "variante mais perto cortava
  cabeça/peitos, revertida").

### GAP 2 — Franja reta baixa + mecha (cabelo preto já fechado) (item 3)

- **Evidência:** `cabelo-preto-franjinha/RELATORIO.md` §residuais: "franja
  ainda em arco (referência é reta e mais baixa); mecha lateral longa em
  ponta até o peito (referência para na mandíbula/pescoço)". Preto absoluto
  já entrou (`hair.sam.007` 0.016/0.015/0.026, `hair.sam.009`
  0.035/0.030/0.052) e fechou a cor.
- **Causa provável:** `_shape_blow_hair_front` em `pose_stage.gd` molda
  `hair_front_004` com queda de 30 mm no centro — a borda da malha da franja
  é curva na fonte, então o plato lê arco; a mecha é a massa lateral que
  desce além da mandíbula.
- **Mudança concreta:** `pose_stage.gd`, `_shape_blow_hair_front`: queda
  **uniforme por linha y** com peso cheio em |x| < 85 mm (não por distância
  ao centro; a variant de 48 mm do `franja-iris` expôs triângulo de testa de
  um lado) e mecha lateral comprimida para terminar em y ≥ ~1,50 m
  (mandíbula), régua do `franja-iris`. Se a fonte não permitir borda reta
  por pesos, marcar como malha/fonte (§4) — corte de borda em Blender.
- **Folha:** ref d9988248 (rosto 3/4) em cima; antes/depois palco t25/t75 +
  rosto 3/4 e perfil OFF, mesma câmera/luz; comparar a borda da franja.
- **Aceite:** franja lê reta e abaixo da sobrancelha nos dois lados, sem
  triângulo de testa; mecha termina na mandíbula; olho/íris continuam
  visíveis (franja não toca superfície de olho — guarda do `franja-iris`).
- **Risco:** franja baixa demais cobre o olho e mata a íris castanha (item 4
  OK); variant de queda no topo já foi rejeitada por arco.
- **Variante a rejeitar:** franja procedural autorada — "lia viseira
  retangular + mecha em espinho, rejeitada" (`cabelo-preto-franjinha`
  §Diagnóstico).

### GAP 3 — Blush legível sem mancha (item 5)

- **Evidência:** `franja-iris/RELATORIO.md` residual: "blush ainda mancha
  com blob escuro na borda da bochecha"; `loop-14258a0`: "Ainda discreto no
  palco (residual)"; `cabelo-preto-franjinha`: "blush ainda mancha sob os
  olhos e menor que a referência". Estado atual: elipsoide sob o olho (osso
  +72 mm p/ câmera +52 mm p/ cima, alpha 0,48→0,38, 56×36 mm + ponte 42×26
  mm).
- **Causa provável:** o elipsoide é decal 3D posicionado por osso; na borda
  ele atravessa a silhueta da bochecha e a luz de contorno o escurece (mesma
  família do "highlight branco lateral" de `cor-textura-mesclar`).
- **Mudança concreta:** `pose_stage.gd`, montagem do blush da `blow_grossa`:
  duas manchas menores e mais centrais (uma por bochecha, alpha ~0,30, sem
  ponte alta) OU elipsoide 10–15 mm mais para dentro/baixo ao longo do osso,
  mesmo tamanho; testar `no_depth_test`/`render_priority` antes de mexer em
  geometria.
- **Folha:** ref d9988248 ("blush grande bochechas+nariz",
  `REFERENCIA_BLOW_INTRODUCAO_5E.md`) em cima; antes/depois rosto 3/4 e
  perfil, mesma câmera/luz, zoom do rosto.
- **Aceite:** blush contínuo bochecha-nariz sem borda escura no palco e no
  zoom; nenhum vértice do rosto tocado (bins `blow-rosto/selo/medida.gd`:
  cruzamentos face = 0 mantidos).
- **Risco:** blush maior já virou "blob vermelho flutuante" a 95 mm do osso
  (`loop-14258a0` §Diagnóstico) — manter ancorado no osso, nunca flutuando.
- **Variante a rejeitar:** blush por textura do rosto inteiro (reabriria a

### GAP 4 — Selo: lábios pálidos selando, sem círculo estranho (item 6)

- **Evidência:** `CONTINUA_7F950DD_2026-12-16.md` §Blow_grossa residual:
  "no zoom ainda lê linha vermelha sob a haste, não anel labial fechado ao
  redor; língua pequena. Fundação: geometria/material do anel, não câmera".
  `blow-ref-max`: "anel rosa mais saturado que o labio da referencia".
  `loop-4ddd9fe` §Auditoria: "anel ainda lê arco lateral + loop inferior sob
  o queixo em perfil (nao anel fechado como d9988248)". Estado atual do anel:
  tubo 0,150/oval largo/raio 55–61 mm, centro 75% `lip_c`
  (`loop-14258a0`).
- **Causa provável:** o toro do anel é geometria de palco adicionada ao
  redor da haste; o topo fica atrás da glande/bochecha e a cor ainda satura
  mais que o lábio pálido da referência — o "círculo estranho" é o tubo
  aparecendo como arco em vez de selo contínuo com a pele.
- **Mudança concreta:** `pose_stage.gd`, construtor do anel labial da
  `blow_grossa` (parâmetros de tubo/raio/cor já em 0,150/55–61 mm):
  (a) alinhar o tom do toro ao albedo do lábio (`skin.lips` já dessaturado
  em `loop-cbb1072`) e reduzir emissão; (b) fechar o topo elevando o centro
  do anel de 75% para ~85% de `lip_c` e reduzindo a projeção do arco
  superior; (c) fundação (se (a)/(b) não lerem): geometria do selo na malha
  da boca em Blender (cavidade/anel autorado na fonte), como o próprio
  `CONTINUA_7F950DD` declara — "Fundação: geometria/material do anel".
- **Folha:** ref d9988248 (lábios selados perto da base na fase funda, ref
  5e na fase de introdução) em cima; antes/depois zoom da boca 3/4 e perfil
  OFF, fases t=0 e t=0,5, mesma câmera/luz.
- **Aceite:** no zoom 3/4 o selo lê anel fechado ao redor da haste sem
  arco/linha vermelha separada; lábio lê pálido; cruzamentos lábios = 0/0
  nas 8 fases dos bins (estado `loop-411e7fb`).
- **Risco:** anel mais volumoso já pendeu abaixo do queixo (raio 56–62 →
  49–53 mm em `loop-4ddd9fe`); aumentar o centro pode encostar no nariz.
  Guarda: raio ≤ 0,97× da haste e leitura em perfil antes/depois.
- **Variante a rejeitar:** voltar ao toro vermelho saturado como marcador
  (`ANEL_LINGUA_MECHA_2026-12-16.md` lia "arco vermelho espesso"; Lucas
  pediu lábios pálidos).

### GAP 5 — Língua por baixo, ponta visível na fase rasa (item 8)

- **Evidência:** `blow-rosto/RELATORIO.md`: "Língua, ponta do osso até o
  vértice de lábio mais baixo: 36 / 16 / 16 / 37 mm. Na fase rasa continua a
  36 mm. Não está junto do lábio inferior." `loop-411e7fb` residual: "lingua
  segue aba pequena sob a haste". `CAVIDADE_BUCAL_2026-12-16.md` mediu ponta
  → lábio 14,4 mm (c50) / 11,2 mm (c75) — melhorou no meio, não na rasa.
  Parâmetro atual: `TONGUE_FWD_MM := 8.0` em `hibana_blow_grossa.gd:80` com
  curva `shallow²(3−2·shallow)`.
- **Causa provável:** o avanço da língua é translação do osso `DEF-tongue`
  (8 mm máx) — pequeno contra a cavidade autorada; a língua geométrica de
  palco (aba achatada) tem extensão própria curta e não acompanha a fase
  rasa.
- **Mudança concreta:** `hibana_blow_grossa.gd`, `sample()`/constantes:
  subir `TONGUE_FWD_MM` 8→16–20 mm e adicionar componente para baixo/frente
  no quadro do pai na fase rasa (a "pressão por baixo" do
  `_press_blow_tongue` do palco já existe — aumentar o ganho só na fração
  rasa, sem tocar a fase funda); se a aba de palco continuar lendo
  pequena, alongar a malha da aba no construtor dela (comprimento, não
  espessura).
- **Folha:** ref d9988248 (língua sob a haste na fase rasa) + ref 5e em
  cima; antes/depois zoom perfil t=0,75 e c=0,25, mesma câmera/luz.
- **Aceite:** ponta da língua ≤ 15 mm do lábio inferior na fase rasa
  (medida ponta do osso → vértice de lábio, método `blow-rosto`); lê
  pressionando por baixo, não aba pendurada; canal sem regressão.
- **Risco:** língua avançada já leu "aba rosa" e pode furar o selo —
  medir cruzamentos lábios/língua nos bins após a mudança.
- **Variante a rejeitar:** língua grande e emissiva ("variante
  grande/emissiva virou blob", família da saliva em `loop-14258a0`).

### GAP 6 — Bochecha cheia (item 9)

- **Evidência:** `loop-411e7fb` residual: "bochecha menos cheia que a
  referencia". `cabelo-preto-franjinha` idem. Valores atuais:
  `CHEEK_OUT_M 0.048` / `JAW_OUT_M 0.025` / `CHIN_OUT_M 0.005`
  (`hibana_blow_grossa.gd:75-77`), fator 0,88+0,12·frac. Histórico: 14→20
  (`ANEL_LINGUA_MECHA`) → 27→40 mm (`blow-ref-max`) → 46–48 mm/lado
  (`loop-14258a0`), sempre "menos cheia que a ref".
- **Causa provável:** a bochecha abre **lateralmente por osso**; a
  referência lê cheia **em profundidade (para a câmera)** — o volume que
  falta é o bulge frontal/superior da bochecha, que o deslocamento em X do
  osso não produz. O bulge por vértice existe na cavidade
  (`_blow_cavity` "bochecha enche como massa") mas só dentro do cilindro da
  haste.
- **Mudança concreta:** `hibana_blow_grossa.gd` `sample()`: além do
  `CHEEK_OUT_M`, adicionar deslocamento do osso `DEF-cheek.B.*` no eixo
  local para fora do plano da bochecha (Z local, +6–10 mm escalado por
  `cheek_f`) — só por osso, nunca vértice; se não ler, fundação: volume de
  bochecha em Blender na fonte da blow_grossa (shape key autorada), não
  campo no jogo.
- **Folha:** ref d9988248 (bochecha cheia com blush) em cima; antes/depois
  perfil e 3/4 t=0,25, mesma câmera/luz.
- **Aceite:** silhueta da bochecha convexa em perfil (leitura da folha);
  cruzamentos face = 0 mantidos; espinho de queixo não retorna (leitura
  `CAVIDADE_BUCAL`: "espinho de queixo sumiu").
- **Risco:** "32 mm derretia o rosto, revertido" (`blow-ref-max`) e "40/26
  bufou em 064a970" (`ANEL_LINGUA_MECHA`) — teto prático ~50–55 mm/lado;
  subir aos poucos com folha a cada passo.
- **Variante a rejeitar:** empurrar vértice solto da bochecha ao anel radial
  — "2410–2543 cruzamentos… triângulo esticado cruza a haste em outro lugar"

### GAP 7 — Saliva visível (item 10)

- **Evidência:** `loop-411e7fb` residual: "Saliva ainda discreta no palco
  (brilho/fio legíveis no zoom, nao dominam como na referencia)". `franja-iris`:
  "saliva discreta no palco e ovals brancos no zoom". `cabelo-preto-franjinha`:
  "saliva discreta no palco". Histórico de parâmetros: alpha fio 0,54→0,62,
  brilho 0,26→0,30, fios mais grossos (`franja-iris`); alpha 0,85, fio/gota/
  ponte maiores (`loop-14258a0`); deslocada para o lado da câmera
  (`loop-411e7fb`).
- **Causa provável:** a saliva é um conjunto de fios/gota/ponte de palco com
  alpha moderado; contra fundo escuro e haste escura molhada, o fio fino
  some em quadro cheio — só o brilho especular lê, e o zoom mostra os
  "ovals" (geometria da gota).
- **Mudança concreta:** `pose_stage.gd`, montador da saliva da
  `blow_grossa`: (a) trocar o fio único por **fio + filme ao longo da haste
  no lado da câmera** (brilho molhado contínuo, não ovals) usando faixa
  especular no material da haste em vez de geometria nova; (b) gota no
  queixo só na retirada (acoplada a `lip_fraction` descendente), origem
  boca→baixo por gravidade, **não** boca↔peça contínuo — regra de
  `video-state-analysis.md` §V9 ("fio que pende do queixo e termina no ar,
  sem tocar a peça") e §V3 (saliva desce da boca; distinta do fluido).
- **Folha:** ref d9988248 (saliva brilhando/escorrendo) em cima; antes/
  depois palco t25/t75 + zoom da haste, mesma câmera/luz.
- **Aceite:** brilho de saliva legível no palco (não só no zoom) sem "ovals"
  no zoom; nenhum fio atravessando a haste; a saliva não reaparece como
  blob.
- **Risco:** variante grande/emissiva já virou "blob branco" rejeitado
  (`loop-14258a0` §Diagnóstico) — crescer por brilho/roughness, não por
  tamanho/alpha.
- **Variante a rejeitar:** fio contínuo boca↔peça — refutado pela referência
  (`video-state-analysis.md` V9) e já tentado como "fita longa até o peito"
  (VarA rejeitada, `loop-411e7fb`).

### GAP 8 — Garganta alargando por dentro, sem balão (item 11)

- **Evidência:** métrica fechada — `garganta-centrar/RELATORIO.md`: raio
  "2→5 mm, alarga, afinando depois da ponta até 12 mm", profundidade
  29,7/46,3/54,0/31,0 mm, lateral ≤ 0,6 mm, teto 60 mm respeitado. Leitura
  pendente — `loop-cbb1072` residual: "tubo ainda lê massa magenta compacta
  sob a mandíbula no perfil (topologia do tubo autorado)";
  `garganta-centrar` residual: "tubo ainda lê balão/aba pontuda atrás do
  pescoço (topologia do tubo autorado)".
- **Causa provável:** o tubo `canal.garganta` é prim autorada no GLB
  (`interna/RELATORIO.md`: tubo 17,5 cm, raio ~19–21 mm, pesos
  DEF-spine.006/DEF-jaw_master → DEF-spine.005); o remapeamento por quadro
  (`garganta-centrar`) centra e alarga, mas a topologia de origem (placa
  diagonal grossa) produz a aba/balão em silhueta no perfil.
- **Mudança concreta:** código (primeira tentativa): `pose_stage.gd`,
  remapeamento do tubo — reduzir o raio atrás da ponta mais cedo (folga
  5→3 mm após o fundo) e suavizar a transição da cauda (a 6 mm já afinando,
  `loop-cbb1072`) para a aba sumir da silhueta; **se não ler**, malha/fonte:
  reesculpir o `canal.garganta` no GLB em Blender (tubulação lisa com
  alargamento na metade distal), mantendo o prim/alvo — nunca o rosto.
- **Folha:** raio-X ON, perfil, fases t=0,25/0,41/0,75, ref 5e ("o resto do
  caminho a garganta alarga por dentro curvando") em cima; antes/depois
  mesma câmera/luz.
- **Aceite:** silhueta do pescoço sem balão/aba pontuda em perfil; métrica
  mantida (profundidade máx ≤ 60 mm, lateral ≤ 1 mm, alargamento presente);
  `internal_anatomy_test` PASS.
- **Risco:** tocar o tubo pode regressar o canal (o remapeamento é o que
  centra a garganta desde `garganta-centrar`); medir as 4 fases antes/
  depois e reverter se lateral > 2 mm.
- **Variante a rejeitar:** tubo reto ao redor do eixo reto — "cruza no
  fundo, onde a haste dobrada já desviou do eixo" (`CAVIDADE_BUCAL`
  §Rotas descartadas).

### GAP 9 — Glande proporcional sem escada (item 13)

- **Evidência:** implementado — `pose_stage.gd:4933-4950`: haste −10% só
  oral ("como nas referencias (d9988248/V10 hurry up: haste visivel ~1,2x a
  altura do rosto). So comprimento… diametro/mira/profundidade intactos") e
  glande/meio ("meio da haste -3% e glande -10% no diametro, transicao
  suave pelos pesos"); `loop-4ddd9fe`: escala oral (0,55/0,38/0,42) →
  (0,66/0,42/0,27), "glande quase lisa", tom quente perto da haste. Residual:
  "glande ainda le banda distinta da haste" (mesmo relatório).
- **Causa provável:** a transição pelos pesos entre os ossos
  (`DEF-Bone.002` 0,97 / `DEF-Bone.001` 0,90) ainda produz descontinuidade
  de cor/normal na junção — a textura baked
  (`piece_shaft/tip_albedo+normal`) tem zona de glande própria, e a costura
  lê como banda.
- **Mudança concreta:** `pose_stage.gd` (escala) + assets da textura
  (`loop-4ddd9fe`: "Geracao em GDScript descartada por performance (>3 min);
  assets versionados"): suavizar a costura da textura na zona de transição
  (gradiente de albedo/normal na borda tip/shaft) e testar escala 0,92/0,96
  em vez de 0,90/0,97 — mantendo "aumento gradual ponta→haste sem
  escada/degrau" da ref 5e.
- **Folha:** ref 5e ("glande visivel proporcional, um pouco menor que a
  haste, aumento gradual ponta->haste sem escada/degrau") + frame da
  d9988248 em cima; antes/depois zoom da haste na fase rasa (t=0,75),
  mesma câmera/luz.
- **Aceite:** sem banda/degue visível na junção no zoom; haste ~1,2× altura
  do rosto (regra V10 citada em `pose_stage.gd:4933`); mira/profundidade
  intactas (glande prof. 54,5–90,1 mm / lat. 5,2 mm não regredir).
- **Risco:** mexer na escala regressa a introdução ("aumento gradual… teto
  anatomico com engasgo" — ref 5e); medir cruzamentos canal/lábio após.
- **Variante a rejeitar:** encolher a peça em geral — proibido
  (`lista-consolidada-gaps-0.1.md` §"Ajuste geral do pênis": "Tamanho

### GAP 10 — Peitos redondos para a câmera, forma da referência (item 16)

- **Evidência:** `cabelo-preto-franjinha`: ORG-spine.003 yaw 0,69→0,72
  ("peitos redondinhos virados p/ camera, forma H16 intacta" — comentário
  em `hibana_blow_grossa.gd:234`) com H16 intacto medido: "DEF-breast L
  (0.09064, 1.462057, -0.039049), R (-0.090418, 1.462057, -0.039049), igual
  ao antes". Residual do mesmo relatório: "mamilos mais pontudos que a
  referencia" e "peitos mais baixos… que a referencia". A variant de tronco
  mais ereto com ORG 0,76 foi "renderizada e rejeitada: cortava os peitos
  embaixo e regredia o canal".
- **Causa provável:** a projeção/rotação já resolve a orientação; o que
  falta é leitura de forma sob a luz do jogo (mamilos/borda inferior) —
  forma H16 é "julgada perfeita" e estacionada (decisão vigente; não
  reabrir).
- **Mudança concreta:** `pose_stage.gd`, material da pele do tronco na
  `blow_grossa`: suavizar o highlight de contorno que pontua o mamilo
  (mesma família do "highlight branco lateral" de
  `cor-textura-mesclar/RELATORIO.md`: especular 0,12/roughness 0,92 já em
  vigor — reduzir specular local ou levantar roughness na zona do decal H16
  só nesta pose). **Não** tocar vértices/ossos de seio.
- **Folha:** prints Blender `blender_hibana/blow_frontal.png` e
  `blow_tresquartos.png` (forma-alvo) + ref d9988248 em cima; antes/depois
  palco frontal e 3/4 + base H16 frente/perfil (provar intacto), mesma
  câmera/luz.
- **Aceite:** peitos lêem redondos para a câmera sem ponto duro no mamilo;
  DEF-breast L/R idênticos ao antes (auditoria numérica); canal sem
  regressão.
- **Risco:** qualquer ajuste de forma reabre H16 — proibido sem pedido
  (`folhas_poses/RELATORIO.md` §base: "Forma do peito H16 estacionada — não
  iterar").
- **Variante a rejeitar:** tronco mais ereto com ORG 0,76 + câmera próxima —
  "cortava os peitos embaixo e regredia o canal (22,8→18,5 mm)",
  rejeitada em `cabelo-preto-franjinha`.

### GAP 11 — Tronco ereto e cintura no quadro (item 17)

- **Evidência:** `franja-iris`: "Tronco/cintura: STRAIGHTEN_PITCH -0,16 ->
  -0,19 e camera do palco recuada (olho 0,10/0,97/-0,98, alvo
  0,52/0,76/-0,46): cintura visivel abaixo dos peitos como na referencia";
  residual: "tronco ainda diagonal com mesa no quadro". `blow-ref-max`:
  "Segue distante: tronco ainda diagonal p/ baixo a direita com a mesa no
  quadro (a referencia corta na cintura). Proxima frente: cintura/apoio dela
  ereta ajoelhada sem mesa no enquadramento". Constantes atuais:
  `STRAIGHTEN_PITCH := -0.32` ("−0,34 empurrava p/ borda") e
  `BODY_LOWER_M := 0.090` (`hibana_blow_grossa.gd:73-74`); o tronco amortece
  para 35% da variação do ciclo (`sample()`, DEF-spine.002–.006).
- **Causa provável:** o pitch de endireitamento esbarra no enquadramento
  (mais reto = cabeça/peitos saem do quadro na câmera atual) e o apoio dela
  lê diagonal porque a mesa/cama entra no rodapé — acoplado ao GAP 1.
- **Mudança concreta:** ordem: primeiro GAP 1 (recorte de cintura/mesa no
  enquadramento), depois reavaliar `STRAIGHTEN_PITCH` com a câmera nova; se
  ainda diagonal, subir o pitch em passos de 0,02 com folha por passo e
  guarda de canal (o pacote −0,21/0,20/0,76 já foi rejeitado por regressar
  canal — não repetir o pacote, só o pitch com câmera nova).
- **Folha:** ref d9988248 (tronco ereto, cintura p/ cima) em cima;
  antes/depois palco t25/t75, mesma câmera/luz, régua visual da linha da
  cintura.
- **Aceite:** eixo do tronco lê ereto no palco e a cintura aparece no quadro
  inferior; canal t=0,25 profundidade/lateral iguais ao antes; rosto não
  desce (EXTRA_PITCH_HEAD/NECK intactos).
- **Risco:** pitch demais joga a cabeça para trás e some com o queixo/selo
  ("−0,22 antigo jogava a cabeca p/ tras", `blow-ref-max`); medir
  engajamento/lábios nas fases após cada passo.
- **Variante a rejeitar:** endireitar pela pelve ou mover o corpo dele para
  compensar — muda a mira do par e regressa o selo ("a mira do palco

### GAP 12 — Ele cortado à esquerda, massa legível (item 18)

- **Evidência:** `blow-ref-max`: "Ele cortado a esquerda: giro rigido de
  -60 graus em Y do corpo dele sobre a base da peca em
  `_apply_pair_transforms` (so blow_grossa). Sem giro as pernas abertas em X
  cruzavam o rosto dela na camera frontal". Residual persistente —
  `loop-411e7fb`: "pernas/massa dele a esquerda ainda estranhas com corpo ON
  (OFF resolve a leitura)"; `franja-iris` e `cabelo-preto-franjinha`: "perna
  dele dominando a esquerda com corpo ON (OFF resolve)". É o gap global nº 6
  da `lista-consolidada-gaps-0.1.md` ("Masculino fundido… Sem cabeça tudo
  bem; problema é clipping nela e mãos de garra"). A malha pálida fundida
  dele aparece nos renders `measure2-out/renders/blow_front_on.png` e
  `blow_rear_on.png`.
- **Causa provável:** o corpo do masculino não tem silhueta legível; o giro
  −60° resolve a composição da haste, mas pernas/mão continuam lendo massa
  estranha na borda esquerda; o IK da mão de trás não alcança a nuca
  ("Erro IK medido de 48 mm", `blow-rosto/RELATORIO.md`; "IK ainda nao
  alcanca atras da cabeca e volta ao alvo antigo", `AJUSTE_MUSE_952361d.md`).
- **Mudança concreta:** curto prazo (`pose_stage.gd`, `_seat_blow_hands` +
  `_apply_pair_transforms`): recolher a perna dominante fora do quadro por
  translação local pequena na base (pivo na base da peça, sem tocar a pelve)
  e/ou baixar o alvo da mão de trás para onde o IK alcança (coxa dele, como
  a mão do lado da câmera já faz desde `CAVIDADE_BUCAL`). Malha dele é
  frente própria (gap 6 da lista consolidada) — não resolver dentro da blow.
- **Folha:** ref d9988248 (ele cortado à esquerda, só haste + massa mínima)
  em cima; antes/depois palco ON e OFF, mesma câmera/luz.
- **Aceite:** com corpo ON, a borda esquerda lê massa cortada (não perna em
  diagonal atravessando o rosto); engajamento peça×boca inalterado;
  cruzamentos braço×face = 0 mantidos.
- **Risco:** mover o corpo dele desloca a mira do par e o apoio (histórico:
  "base descola ~88 mm da pelve dele atrás dela" no ajuste do ass,
  `CONTINUA_7F950DD`) — translação pequena com folha ON/OFF a cada passo.
- **Variante a rejeitar:** esconder o corpo dele inteiro como padrão
  (OFF resolve a leitura, mas remove o par que a referência mostra — migalha,

---

## 4. Priorização — impacto visual × esforço, por camada

Custo estimado em rodadas de render/medida da própria pasta (1 rodada ≈ o
ciclo dos `loop-*`: variants + folha lida + bins + suíte). Sem prova no S25
em nenhuma delas — o julgamento final é no aparelho (AGENTS.md).

### 4.1 Código já (só `pose_stage.gd` / `hibana_blow_grossa.gd` / materiais)

| Ordem | Gap | Impacto visual | Esforço | Risco de regressão |
|---|---|---|---|---|
| 1 | GAP 1 composição/mesa (+ habilita GAP 11) | Alto — é o primeiro que o olho lê contra a ref | Baixo (média-1) | Médio (mira/canal; guarda medida) |
| 2 | GAP 4 selo (cor/centro do anel) | Alto — boca é o foco do close | Médio (1–2) | Médio (anel pendeu no queixo antes) |
| 3 | GAP 5 língua fase rasa | Alto — pedido explícito repetido | Baixo (1) | Baixo (bins depois) |
| 4 | GAP 7 saliva (brilho, não tamanho) | Médio-alto — lê "molhado" da ref | Médio (1–2) | Médio (blob já rejeitado) |
| 5 | GAP 3 blush | Médio | Baixo (1) | Baixo |
| 6 | GAP 6 bochecha (eixo extra por osso) | Médio | Médio (1–2) | Médio (derrete rosto acima de ~50 mm/lado) |
| 7 | GAP 9 costura da glande | Médio (só no zoom) | Médio (1 + asset) | Baixo |
| 8 | GAP 12 perna dele fora do quadro | Médio (ON) | Baixo (1) | Médio (mira do par) |
| 9 | GAP 11 pitch pós-GAP 1 | Médio | Baixo (1) | Médio (cabeça para trás) |
| 10 | GAP 2 franja (tentativa por pesos) | Médio | Médio | Médio (olho/franja) |
| 11 | GAP 10 highlight do mamilo | Baixo-médio | Baixo | Baixo (H16 não se toca) |
| 12 | GAP 8 tubo (tentativa código) | Médio (perfil/raio-X) | Médio | Médio (canal; guarda 4 fases) |

### 4.2 Malha/fonte (Blender → GLB; só se o passo 4.1 não fechar a leitura)

| Gap | O quê | Por que não é código |
|---|---|---|
| GAP 4 (fundo) | Anel/selo autorado na malha da boca da fonte | `CONTINUA_7F950DD`: "Fundação: geometria/material do anel, não câmera"; pinagem esgotou (`blow-rosto/RELATORIO.md`: "pede cavidade bucal autorada na malha fonte (Blender), não mais pinagem no palco") |
| GAP 8 (fundo) | Reesculpir `canal.garganta` (tubulação lisa, alargamento distal) | "topologia do tubo autorado" é a causa nomeada (`loop-cbb1072`, `garganta-centrar`) |
| GAP 2 (fundo) | Borda reta da franja na fonte (corte de malha) | Pesos não dobram a borda curva da folha |
| GAP 6 (fundo) | Volume de bochecha (shape key autorada) | Teto por osso ~50–55 mm/lado já alcançado |

### 4.3 0.2 motor/toque (fora do 0.1; não bloqueia a folha de blow)

- Ereção por atrito + lubrificação mudando brilho/saliva ao longo do ciclo
  (`lista-consolidada-gaps-0.1.md` §"Ajuste geral do pênis") — hoje a saliva
  é estática por fase (GAP 7 só fecha a leitura estática).
- Evento de fluido herdado no relógio linear (~4,65 s) enquanto o vaivém
  loopa — "se o fluido deve repetir ou ficar como estado é decisão da frente
  de satisfação/ejaculação" (`blow-grossa-loop/RELATORIO.md`).
- Aperto/sucção tocável, mão ativa na peça/cabeça (N5,
  `VIDEO_REPRODUCTION_SPEC.md` §0.3 — DECISÃO PENDENTE).
- Correção do `erection_model_test` (2 falhas pré-existentes de `d6b9831`:
  blow nasce dura, teste espera murcho→duro) — pré-condição de 0.2, não
  afrouxar (`franja-iris`, `cabelo-preto-franjinha`).

### 4.4 O que NÃO repetir (dívida registrada)

- Correção só de borda e difusão por vizinhos do contato têxtil sem medição
  nova (AGENTS.md §Arquitetura).
- Empilhar campo analítico sobre a pele do rosto: as rotas medidas e
  descartadas estão em `CAVIDADE_BUCAL_2026-12-16.md` §"Rotas medidas e
  descartadas".

---

## 5. Evidências — arquivos lidos nesta sessão

Documentos e código lidos integralmente ou em trecho citado:

1. `AGENTS.md`, `GUIDELINE.md` (raiz).
2. `docs/phase-2-2/lista-consolidada-gaps-0.1.md`.
3. `docs/phase-2-2/REFERENCIA_BLOW_INTRODUCAO_5E.md`.
4. `docs/phase-2-2/VIDEO_REPRODUCTION_SPEC.md` (regras transversais e V1/V2;
   cena a cena conforme citado).
5. `docs/phase-2-2/video-analysis.md` (método; V1–V5).
6. `docs/phase-2-2/video-state-analysis.md` (método; V1–V3, saliva/fluido).
7. `docs/phase-2-2/malha-limpa/POSES_LISTA_BLOW_2026-12-16.md`.
8. `docs/phase-2-2/malha-limpa/README.md` e `RELATORIO.md` (malha limpa v2).
9. `docs/phase-2-2/malha-limpa/CONTINUA_7F950DD_2026-12-16.md`.
10. `docs/phase-2-2/malha-limpa/folha_base.py`.
11. `docs/phase-2-2/malha-limpa/blow-ref-max/RELATORIO.md`.
12. `docs/phase-2-2/malha-limpa/blow-grossa-loop/RELATORIO.md`.
13. `docs/phase-2-2/malha-limpa/blow-rosto/`: `RELATORIO.md`,
    `ROSTO_PRESERVADO_2026-12-16.md`, `BLOW_GROSSA_RAIOX_2026-12-16.md`,
    `CAVIDADE_BUCAL_2026-12-16.md`, `ANEL_LINGUA_MECHA_2026-12-16.md`,
    `AJUSTE_MUSE_952361d.md` (+ inventário de `selo/`).
14. `docs/phase-2-2/malha-limpa/loop-411e7fb/RELATORIO.md`.
15. `docs/phase-2-2/malha-limpa/loop-4ddd9fe/RELATORIO.md`.
16. `docs/phase-2-2/malha-limpa/loop-cbb1072/RELATORIO.md`.
17. `docs/phase-2-2/malha-limpa/loop-14258a0/RELATORIO.md`.
18. `docs/phase-2-2/malha-limpa/garganta-centrar/RELATORIO.md`.
19. `docs/phase-2-2/malha-limpa/franja-iris/RELATORIO.md`.
20. `docs/phase-2-2/malha-limpa/cabelo-preto-franjinha/RELATORIO.md`.
21. `docs/phase-2-2/malha-limpa/cor-preta-reverter/RELATORIO.md` e
    `cor-textura-mesclar/RELATORIO.md`.
22. `docs/phase-2-2/malha-limpa/labios-fechados/RELATORIO.md`,
    `interna/RELATORIO.md`, `mesh-anatomica/RELATORIO.md` (contexto de
    anatomia; citado só onde o blow usa).
23. `docs/phase-2-2/reference_frames/README.md`,
    `reference_frames/blender_hibana/README.md` (+ inventário dos 56 PNGs,
    `blow_*` conferidos por `ls`),
    `reference_frames/folhas_poses/RELATORIO.md`; existência confirmada de
    `folha_diagnostica_9poses_53b148d.jpg`, `folha_opening.png`,
    `folhas_poses/folha_blow.png`.
24. `DynamicInteraction/game/poses/hibana_blow.gd` (constantes-chave: FPS
    19,8, `LIP_APERTURE_OPEN_MM 70`, `HEAD_STOP_FRAME 684`,
    `STROKE/LOOP_PERIOD_FRAMES 18`) e `hibana_blow_grossa.gd` (íntegra).
25. `DynamicInteraction/game/ui/menu_v2/pose_stage.gd` (trechos ~4925–4950
    glande/escada com citação V10; ~3877 teto 60 mm; ~3037 cama do blow;
    ~1619–1624 `_seat_blow_hands`) e `ui/menu_v2/internal_anatomy.gd`
    (linha 56: teto de engasgo).
26. `DynamicInteraction/game/gameplay/sex_positions.gd:20-21` (V3 0,39 /
    V10 0,42) — única citação jogável de V10.
27. `measure2-out/renders/blow_front_on.png`, `blow_front_off.png`,
    `blow_rear_on.png`, `blow_rear_off.png` — imagens lidas (leitura no
    §1.3).
28. Estado git lido (somente leitura): branch `rose/menu-v2`, HEAD
    `b26b9ab`.

Ausências conferidas (grep/find sem resultado, declaradas no §1.2): nenhum
arquivo `*d9988248*` no repo; nenhum arquivo de vídeo ou folha de V10
"Hurry up already" no repo; vídeo/folha da ref 5e fora do repo (só o
documento de leitura).
