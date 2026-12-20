# 0.0.5fi — rosto/boca/cabelo Mint (sobre 373ac0d3)

Foco total melhorar rosto independente da referência. Skills
rose_visual_validation e rose_external_agent_rounds relidas
(externo não usado, cadeia local custo zero).

## Defeitos nomeados na base
Mechas frontais do Mint em fitas retas de ponta rombuda até o
peito, massa traseira placa/manto, bochecha plana longa, boca
frontal pequena com contorno escuro, fragmento rosa na funda,
língua pontinho rosa na retirada.

## Variantes lidas no Godot real
- A taper fraco (MINT_TAPER0.45 Y0 1.50): quase igual.
- B taper forte (0.55 Y0 1.62): mechas estreitam, ponta segue
  rombuda.
- C taper 0.40 + LOCK_UP0.10 (encurta mecha frontal) +
  BACK_FLAT0.4: mechas claramente mais curtas/estreitas no
  frontal, sem cobrir olho. Mantida.
- D C + boca SX0.72/canto baixo: frontal vira carranca,
  rejeitada (cuidado com o feio).
- E final: C + boca SX0.68 REST_SY0.28 + bochecha
  VOL0.030 XM0.5 — boca neutra um pouco mais legível,
  bochecha sutil, olho livre.

Defaults do bake atualizados; rebake A0.22 reproduz o GLB
por md5 3ee1992f.

## Medidas/testes
Blow funda 150,9 mm no_limite, lateral 0,0, dobra 10,4°;
retirada 45,9 mm; ride 92,6/9,1, t25 114,9/7,0 no limite;
amazon 68,2/99,4, t25 67,6/62,3. PASS: contact_physics,
blow_grossa_xray, internal_anatomy, male_body_toggle,
pose_registry_contract, blow_opening_contact. Outras poses
(base/ride/titjob/amazon) sem quebra nova.

## Residual honesto
Rosto ainda falta muito — mechas ainda fitas (mais curtas),
massa traseira manto, bochecha plana longa, boca frontal
pequena, fragmento rosa na funda, língua rosa na retirada.
Diferença ref×jogo ainda reconhecível. Sem prova no S25,
0.1/0.0.5 abertos.
