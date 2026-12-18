# malha62 — ride lateral 3/4 (massa dele não cobre a bunda), amazon rosto, olho/franja/blush

Base `6f1c6fde` (malha61). Prints guardados pro pacote final (ordem de Lucas).
Folha/renders em `~/workspace/scratch/malha62-2026-12-18/`
(`base_6f1c6fde`, `candA_ride_lat_dir`, `candB_ride_lat_esq`, `candC_combo`,
`candD_final`, `cmpAB/C/D`, `folha_ref_base_final.jpg`).

## Leitura / causa
- Ride base: câmera posterior aberta — massa marrom dele em primeiro plano
  cobrindo bunda/coxa dela, par fundido num saco na cadeira. A ref V30 ato 2
  (`folha_ride.png`) é lateral 3/4 fechada: bunda/coxa dela em primeiro plano,
  ele quase escondido atrás/embaixo. Não é forma da malha nem remendo: é
  encenação/câmera (critério malha×remendo — silhueta intacta, contato runtime).
- Titjob base: ele fundido à direita, perna longa; amazon: perfil dela, rosto
  pouco legível, massa dele embaixo.
- Pesquisa: Godot `Camera3D` fov/keep_aspect — enquadrar é posição+mira, não
  só fov (docs.godotengine.org/en/4.4/classes/class_camera3d.html).

## Variantes (Godot real, retrato 720×1280, mesma mira por pose)
- A ride lateral direita `eye (1.45,0.95,-0.85) look (-0.02,0.58,0.05)`:
  par separado, perfil dela sentado na mesa, ele reclinado atrás, bunda/coxa
  legíveis — ganho claro.
- B ride lateral esquerda `eye (-1.45,0.95,-0.85)`: massa/braço dele em
  primeiro plano à esquerda — rejeitada.
- C ride mais fechada `(1.35,0.90,-0.78)` + titjob frontal
  `(-1.55,1.35,1.20)` + amazon `(1.70,0.92,0.98)`: ride boa; titjob pior
  (perna/braço dele dominam, rosto dela some) — titjob rejeitada e revertida;
  amazon rosto mais frontal, mas massa dele cresce embaixo.
- D final = ride C + amazon moderada `(1.85,0.95,0.80)` (rosto mais visível
  sem a massa crescer) + bake `EYE_Y 1.68→1.74`, `NOTCH 0.034→0.038`,
  `FRINGE_DROP -0.026→-0.030`, `BLUSH_A 0.26→0.30` (olho semicerrado maior,
  gaps da franja, blush rosa mais presente). Nenhuma variante feia entrou.

## Medidas/testes
- Blow funda 142,0 mm / rasa 63,4 mm, lateral 0,0/0,2 mm, dobra 6°
  inalteradas; ride profundidade 92,5 mm / lateral 9,4 mm inalteradas
  (câmera não move o par).
- Diff final×base >10: ride 622.095 px, amazon 199.950 px (câmera move o
  quadro), blow funda 6.695 / rasa 6.754 px, titjob 66 px, opening 0 px.
- PASS: `blow_grossa_xray` (FAILURES 0), `internal_anatomy`,
  `male_body_toggle`, `pose_registry_contract`.
- Defaults do `bake_rosto_glb.py` = malha62; GLB sem envs reproduz por md5
  `12fae2af...`.

## Residual honesto
Ride lateral separa o par, mas ele segue massa reclinada sem rosto/braço
legível e a peça não lê no contato; titjob ele fundido/perna longa (câmera
frontal piorou — forma/encenação dele é a próxima rota, não câmera); amazon
mãos apontando estranhas e massa dele embaixo; franja domo alto, olho planar
na malha, blush localizado, mancha da coxa na opening. Diferença ref×jogo
ainda reconhecível — cadeia segue. Sem prova no S25, 0.1 aberto.
