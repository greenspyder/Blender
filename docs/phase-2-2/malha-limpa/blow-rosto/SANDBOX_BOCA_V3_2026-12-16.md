# Sandbox boca v3 (Claude) — verificação e porte, 2026-12-16

Arquivos do Lucas: `RELATORIO_v3_0_lymw.md` +
`sandbox_boca_godot_v3_1_y64p.zip`. Autorização dele após o
aviso de segurança da ponta `4ddd9fe` registrada na conversa.

## Verificação

- `python3 final3.py` reproduzido aqui (compilado `core.c` →
  `libcore.so`; `cv2` só é usado no render dele, stub local
  bastou para as medidas): ingênuo 202 cruzamentos de cabelo,
  O1 1,58 mm, O2 0,58–5,39 mm, área 0,21–5,84×; corrigido
  0 cruzamentos, O1 0,00, O2 0,58–2,32, B1 pálpebra 0,00,
  área máx. 5,32× e 1 vértice de concavidade 3,41° (J1 segue
  FAIL, como ele declarou). Diff contra o
  `v3_resultados.json` entregue: **0 diferenças fora os tempos
  `t_rig_ms`** (CPU daqui mais lenta: corrigido ~467 s).
- Export Godot do zip **byte-idêntico ao da v2** de novo
  (`head_cavity.gltf`/`.bin`, `face_driver.gd`, SDFs, mesmos
  md5): a v3 não exporta olho/pálpebra/cabelo novos. Porte
  manual, como nas rodadas anteriores.
- Nada rodou em Godot/Blender lá; cabeça procedural; ms dele
  são da CPU dele e o custo em C é estimativa declarada.

## Porte para `blow_grossa` (só o que mede melhor aqui)

Em `poses/hibana_blow_grossa.gd`, sem tocar vértice do rosto:

1. **Olhar limitado a 16°** (`GAZE_UP_RAD` −0,279; antes
   −0,32 rad = 18,3°, acima do teto que a pálpebra aguenta
   sem cruzar no sandbox) e **pálpebra acompanhando**:
   superior `clamp(olhar−8°, 0, 8°)` = 8° distribuídos pelos
   4 segmentos (+0,035 rad/segmento, abrindo contra o
   fechamento semicerrado), inferior 35% disso
   (−0,012 rad/segmento).
2. **Pitch extra 60% pescoço / 40% cabeça** (antes ~55/45):
   pescoço −0,345 rad (`spine.004` −0,23 + `spine.005`
   −0,115), cabeça −0,23. Total extra mantido (−0,575 rad):
   o limite de 25° dele era sobre o pedido da cabeça
   procedural; cortar o total aqui baixaria o rosto que o
   Lucas mandou erguer.
3. Não portado, com motivo: máscara de distância da bochecha
   ao olho (aqui a bochecha é só osso lateral, sem peso por
   envelope empurrando o olho; reduzir `cheek.T` tiraria o
   volume cheio da referência); cabelo com mola + SDF (aqui
   não há mola de cabelo no palco — mecha frontal já
   recolhida na pose, franja/cortina estáticas); corretivos
   de garganta por pitch (equivalente já existe na difusão
   da cavidade do palco).

## Medidas aqui (Godot real, 32 renders antes/depois, 0 SCRIPT ERROR)

- Íris visível no palco (pixels ciano no recorte do olho,
  mesma câmera): t00 1462→1566, t25 1484→1549, t50
  1475→1500, t75 1495→1593 (+2–7% nas 4 fases).
- Canal da garganta sem regressão: profundidade
  18,9/22,8/23,6/17,8 mm e lateral 10,3/14,3/20,9/7,3 mm
  nas 4 fases (antes 18,9/22,7/23,5/17,7 e
  10,1/14,5/21,0/7,1).
- Folha lida antes de entregar:
  `scratch/claude-boca-v3-2026-12-16/folha_ref_antes_depois.jpg`
  (referência `d9988248` em cima, antes/depois mesma câmera,
  zoom no olho). Leitura: olho mais aberto com íris olhando
  para cima, rosto íntegro; diferença sutil no palco.
  Residuais de outras frentes seguem visíveis: fio de saliva
  em laço longo, glande mauve fora da boca, anel arco.

## Testes

PASS: `blow_grossa_xray_test`, `v4_contact_limit_test`,
`internal_anatomy_test`, `teste_controles_02`,
`male_body_toggle_test`, `erection_model_test` (trechos
iniciais; sem FAIL/SCRIPT ERROR na saída).

Sem prova no S25; 0.1 segue aberto.
