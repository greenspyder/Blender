# 0.0.5hj — rim boca sem sorriso, franja/placa, orelha, lingua

Base `6f05594f` (0.0.5hi). Permissao permanente, sem prova no S25;
0.1/0.0.5 abertos.

## Sonda do sorriso (Godot real, retirada zoom)
- Sorriso abaixo da glande persiste sem lingua e sem LipRing/pads;
  some escondendo `boca_fonte`. Dono: arco inferior dos loops da
  boca fonte (cor vermelha escura + abertura inferior 0.95).
- Novos envs no bake: `MOUTH_DN_SY`, `MOUTH_DN_OPEN`, `MOUTH_DN_PALE`
  (rim inferior abre menos e clareia p/ rosa labial; queixo nao avanca).

## Variantes (mesma camera/luz/ciclo)
- A/B dose franja/placa/boca/orelha/lingua: boca frontal limpa,
  orelha sombreada, sorriso persistiu (rim dark nao era o dono).
- C/D com DN_OPEN/DN_PALE: arco do sorriso palido e grudado na glande.
  D apagou demais a boca frontal; final intermediario nos defaults.
- Final: `FRINGE_SEP0.66 ZSEP0.028 LOCK_SEP0.040 ZSEP0.040 TONE0.70
  STRIPE0.46 TAPER0.24 BACK_FLAT0.36 MOUTH_RIM_DARK0.11 CORNER_DN-0.003
  REST_SY0.125 DN_SY0.75 DN_OPEN0.66 DN_PALE0.65 EAR_TINT0.62
  TONGUE_S0.37`. Rebake reproduz md5 `ac614618`.
- Blender 4.0.2 headless importa sem erro (14 objetos).
- Amazon ele blob nao mexido as cegas (cabeca/tronco dele sob ela;
  staging nao e dose simples).

## Medidas/testes
- blow funda 150,9mm `no_limite` lat0,0 dobra10,4; retirada 45,9mm.
- ride 92,7/9,0 t25 114,9/7,0 limite; amazon 68,2/99,4 t25 67,6/62,3.
- PASS FAILURES 0, 0 SCRIPT ERROR: contact_physics, blow_grossa_xray,
  internal_anatomy, male_body_toggle, pose_registry_contract,
  blow_opening_contact. Base/ride/titjob/amazon lidas sem quebra nova.

## Residuais honestos
- Ganho claro mas sutil; franja ainda reta em blocos, massa lateral/
  traseira ainda placa com strands/tom por lock.
- Retirada: arco palido pequeno resta abaixo da glande, selo melhor;
  lingua menor. Orelha ride sombreada mas exposta; amazon ele blob;
  bochecha plana longa. Diferenca ref x jogo reconhecivel; cadeia segue.
