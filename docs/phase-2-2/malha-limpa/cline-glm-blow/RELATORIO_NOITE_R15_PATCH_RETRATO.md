# R15 — Retrato do `blow_grossa`: diagnóstico do canto inferior e variante única de mira (2026-12-17)

Agente: GLM/Cline. Base: HEAD `9e1086e`. Sem commit e sem push — diff
deixado na árvore para revisão. Nada foi enviado ao Claude. Uma única
variante aplicada (micro-ajuste de enquadramento retrato); o valor foi
dimensionado com sondas de medição antes de assar (§4). Scratch inteiro
em `~/blow-scratch/r15/`.

## 1. Refs, guias e skills lidos (com caminhos)

| Ref | Caminho | Como apliquei |
|---|---|---|
| AGENTS | `AGENTS.md` | Escopo curto, sem refatorar, retrato apenas, paisagem intocada, sem commit |
| Patch abertura | `docs/phase-2-2/malha-limpa/cline-glm-blow/RELATORIO_NOITE_R4_PATCH_ABERTURA.md` | Estado do `patch.mesh.anatomica`/`canal.vaginal` no palco e o método de isolamento por material (pintura de superfície) que repliquei |
| Camada 2 | `docs/phase-2-2/malha-limpa/cline-glm-blow/RELATORIO_CAMADA2_BLOW_ESSENCIA.md` | Origem do enquadramento retrato (fov 36, `look.y −0,13`) e a anotação "patch só encosta no canto" — o residual desta rodada |
| Guarda R13 | `docs/phase-2-2/malha-limpa/cline-glm-blow/RELATORIO_NOITE_R13_PAISAGEM.md` | Critério da guarda "cabeça inteira, margem de topo ≥ 20 px por fase", reaplicado ao retrato |
| Câmera retrato | `DynamicInteraction/game/ui/menu_v2/pose_stage.gd` (`GROSSA_CAMERA_EYE/LOOK`, ramo retrato de `_frame_camera`) | Constantes e o ramo editado; paisagem (`GROSSA_CAMERA_*_LAND`) intocada |
| Refs blow_novas | `docs/phase-2-2/reference_frames/blow_novas/folha_d9988248.jpg` (+ README) | Enquadramento desejado: ela à direita, ele massa escura à esquerda, quadro corta na cintura |
| Testes | `DynamicInteraction/game/tests/internal_anatomy_test.gd`, `v4_contact_limit_test.gd` | Rodados no estado pós-mudança (§6) |

### 1.2 Skills e guias

- Lidos: `AGENTS.md` (regras duras), método de folha antes/depois
  (mesma câmera/luz) dos relatórios R4/R13.
- **Skills do Muse: não existem no repo nem no Codespace** (nenhum
  arquivo de skill do Muse encontrado; `find` no repo e no scratch).
  Declaro e não invento. Nada foi enviado ao Claude.

## 2. Diagnóstico medido — QUAL elemento encosta no canto inferior

Renders retrato (720×1280, palco real `pose_stage.tscn`, pose
`blow_grossa`, roupa OFF, corpo dele ON/OFF) em t00/t50/t90 do ciclo
(`base_retrato_*.png`) + render de isolamento pintando superfícies
(`diag_paint_*.png`: `patch.mesh.anatomica` em magenta, `canal.vaginal`
em ciano, via override de material — zero vértice tocado).

**O elemento é o patch anatômico (`patch.mesh.anatomica`)** — não a
perna, não elemento de cena:

| Fase | patch (magenta) y | x | dist. à borda inferior | área nas 200 linhas inf. |
|---|---|---|---|---|
| t00 | 1207–1229 | 549–556 | **50 px** | 78 px |
| t50 | 1207–1229 | 549–556 | **50 px** | 78 px |
| t90 | 1207–1229 | 549–556 | **50 px** | 78 px |

- `canal.vaginal` (ciano) para em y 1105 — 174 px acima da borda; não é
  ele o elemento do canto.
- Canto inferior direito 60×60: pele da coxa dela (255/211/179) nas 3
  fases. Canto inferior esquerdo: fundo em t00/t90 e a perna/massa dele
  (155/122/102) em t50 — entra pela borda esquerda, não pelo rodapé.
- O corpo quase não se move no retrato: as 3 fases dão os mesmos
  números (palco com `_motion_on` false).

## 3. Guarda retrato medida na base (antes)

Margem de topo da cabeça (contorno de tinta + pele, colunas x>300,
mesmo critério da R13): **0 px em t00/t50/t90** (corpo dele ON e OFF) —
o cabelo dela corta na borda superior. A guarda ≥ 20 px já estava
violada na base; a variante teria que ganhar as duas coisas ao mesmo
tempo (canto embaixo e cabeça em cima).

Observação de método: a banda superior do fundo é um vazio quase preto
(lum ≈ 19) e o gradiente do fundo atravessa a faixa de luminância do
cabelo — a medida confiável usa o contorno de tinta (lum < 8) + pele
(R−B > 40). Sondas com câmera externa não persistem porque
`_update_free_camera` reconstrói a câmera todo frame; as sondas finais
usaram os parâmetros da órbita livre do palco (`_free_*`), que
persistem, e a sonda fov 36 reproduziu o render do palco com diff de
0,03% (ruído).


## 4. Variante única aplicada (micro-ajuste de enquadramento retrato)

`DynamicInteraction/game/ui/menu_v2/pose_stage.gd`, ramo retrato de
`_frame_camera` (1 linha + comentário; paisagem, malha, rosto, H16,
fonte e peça intocados; patch sem escala nem posição — nada de
encolher):

- `look.y -= 0.13` → **`look.y -= 0.065`** (sobe o alvo ~65 mm ≈ 140 px
  no quadro; fov 36 e pull mantidos).

Dimensionamento (sondas, todas no scratch): 0,095 e 0,09 ainda cortavam
o cabelo (~23 px acima do quadro, medido pela sonda fov 50 na mesma
mira, convertida ao quadro fov 36 pelo zoom sobre o centro — verificado
contra o render do palco). A 0,065 a margem de topo ficou 26–29 px.

## 5. Medida antes × depois (mesma sonda, mesmas fases)

### 5.1 Patch no canto inferior (magenta)

| Fase | ANTES dist. da borda inf. | DEPOIS |
|---|---|---|
| t00 | 50 px (sliver 78 px) | **fora do quadro (0 px)** |
| t50 | 50 px (sliver 78 px) | **fora do quadro (0 px)** |
| t90 | 50 px (sliver 78 px) | **fora do quadro (0 px)** |

### 5.2 GUARDA retrato — cabeça inteira, margem de topo ≥ 20 px

| Fase | ANTES (mira 0,13) | DEPOIS (mira 0,065) |
|---|---|---|
| t00 | 0 px | **29 px** (ON e OFF) |
| t50 | 0 px | **26 px** (ON e OFF) |
| t90 | 0 px | **28 px** (ON e OFF) |

Guarda cumprida nas 3 fases medidas, nos dois estados do corpo dele.

### 5.3 Diferença de pixels base × final (mesma câmera/luz, limiar 30)

retrato OFF t00 43,5% / t50 44,3% / t90 43,5%; retrato ON t00 42,4% /
t50 42,5% / t90 42,4% — mudança grande e visível, acima do ruído.

## 6. Testes rápidos (estado pós-mudança, headless)

- `internal_anatomy_test`: **RESULT PASS** (10 asserts, incl. blow
  glande garganta 60 mm / lateral 0 mm).
- `v4_contact_limit_test`: **RESULT PASS** (11 asserts, tetos 60/115 mm
  e contato no limite intactos).

## 7. Leitura visual (folha lida inteira)

`~/blow-scratch/r15/folha_r15_antes_depois.png` (3 fases × ANTES/DEPOIS,
corpo dele ON): ANTES corta o cabelo no topo e mostra o sliver do patch
perto do rodapé; DEPOIS tem a cabeça inteira com ar no topo, o rodapé
corta na coxa (sem patch no canto), a massa escura dele continua à
esquerda (d9988248) e o close no torso se mantém. Custo de composição:
a cabeça fica ~10% menor no quadro e entra um pouco mais do corpo dele
no canto superior esquerdo — dentro do que a ref mostra.

## 8. Custo

Só o enquadramento retrato mudou (1 constante local + comentário, 9
inserções / 1 remoção em `pose_stage.gd`). Nenhum parâmetro de pose,
canal, garganta, patch, malha ou rosto. Testes de anatomia/contato PASS
no estado final.

## 9. Residual

- O interior (`canal.vaginal`, disco vinho) continua visível perto do
  rodapé no retrato — não é o patch e não foi alvo desta rodada.
- A margem de topo ficou 26–29 px: acima da guarda de 20 px, mas sem a
  folga da paisagem (37–83 px). Se a cabeça precisar de mais ar depois,
  a mira retrato é o lugar (não mexer em fov sem nova varredura).
- Sem prova no Android (sem aparelho nesta sessão); evidência só em
  render 720×1280 do palco.

