# 0.0.5ik — bico/fundo/placa/bochecha/labios, rosto intacto

Base `fecbe4dd`. Lucas: rosto quebrando com a penetracao,
labios invisiveis; dose parada, rosto intacto primeiro.

## Variantes (Godot real, folha + zoom)
- A/B env sem prefixo HF_ nao alcancava o fix (env isolado
  na etapa final do bake): quase iguais, descartadas como
  sonda do isolamento.
- C forte HF_NOSE_TIP-0.048 FACE_Z-0.024 LOBE0.040
  APPLE0.42 LOCK_SEP0.68 TAPER0.85; D moderada
  -0.044/-0.022/0.036/0.39/0.63/0.82: bochecha mais
  cheia/rosa, locks laterais separados com vao, bico
  recua leve, frontal neutra sem quebra. Final D nos
  defaults duraveis; rebake por defaults md5 58630eae
  estavel em 2 bakes.

## Ganho/residual
Ganho claro mas sutil na bochecha/placa, sutil no perfil:
bico ainda le grande, fundo pequeno, boca fenda na funda,
placa lateral segue, bochecha plana longa, 29,8 mm fora.
Rosto sem quebra nova.

## Medidas/testes
Funda 150,9 mm no_limite, lateral 0,0, dobra 25,0;
retirada 45,9 mm, dobra 2,6. PASS FAILURES 0:
contact_physics, blow_grossa_xray, internal_anatomy,
male_body_toggle, pose_registry_contract,
blow_opening_contact. Sem S25; 0.1/0.0.5 abertos.
