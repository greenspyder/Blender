# 0.0.5hi — franja/placa por lock, selo sem sorriso, boca, orelha

Base `d2b3c4ad` (0.0.5hh). Permissao permanente, sem prova no S25;
0.1/0.0.5 abertos.

## Variantes (Godot 4.7.2 real, mesma camera/luz/ciclo)
- A moderada e B forte no fix/bake: pontas da franja mais separadas,
  strands laterais, boca frontal mais estreita, orelha sombreada.
  B forcou boca/cabelo; final C intermediario nos defaults.
- Final fonte: `FRINGE_SEP0.52 ZSEP0.018 TRIM0.045 LOCK_SEP0.028
  ZSEP0.028 TONE0.55 STAGGER0.135 STRIPE0.34 TAPER0.21 BACK_FLAT0.31
  MOUTH_SX0.93 LIP_SX0.69 REST_SY0.17 LINE0.20 EAR_TINT0.74 RIM0.49
  HELIX0.43 LOBE0.32 EAR_COVER0.94`. Rebake reproduz md5 `5b7bc02c`.
- Runtime contato: pads gap `0.12/0.18 ring_r`, largura `1.02/1.04`,
  cavidade `0.36`, lingua menor/recolhida por `lip_pull`; queixo nao
  avanca. Amazon ele blob nao foi encolhido as cegas (tronco ja 0.21).
- Blender 4.0.2 headless importa sem erro (17 objetos).

## Medidas/testes
- blow funda 150,9mm `no_limite` lat0,0 dobra10,4; retirada 45,9mm.
- ride 92,6/9,1 t25 114,9/7,0 limite; amazon 68,2/99,4 t25 67,6/62,3.
- PASS FAILURES 0, 0 SCRIPT ERROR: contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract,
  blow_opening_contact. Base/ride/titjob/amazon lidas sem quebra nova.

## Residuais honestos
- Ganho claro mas sutil; franja ainda reta em blocos e massa lateral/
  traseira ainda placa, agora com strands/tom por lock.
- Retirada ainda le sorriso abaixo da glande (rim da boca fonte);
  lingua rosa menor/recolhida, selo mais grudado.
- Boca frontal fenda mais estreita; orelha ride sombreada mas exposta;
  amazon ele blob. Diferenca ref x jogo ainda reconhecivel; cadeia segue.
