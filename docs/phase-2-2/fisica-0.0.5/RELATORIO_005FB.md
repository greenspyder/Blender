# 0.0.5fb — foco rosto: mecha placa, faixa do domo, halo, boca

Base `cf658b87` autorizada por Lucas. Foco total em melhorar o rosto.

## Variantes lidas no Godot real (folha base×variante, mesma câmera)
- A `BAND=0.10 STRAND_AMP=0.95`: quase igual — dose de faixa saturada.
- B mecha forte (`LOCK_HALFW=0.034 TAPER=0.62 CX=0.112 LEN=0.160`):
  mecha lateral claramente menos placa, orelha aparece; moderado no final.
- C socket em tom de pele (`CEYE_SOCK 0.92/0.72/0.63`): halo pálido do
  olho não moveu — rejeitada (halo não é cor do socket).
- D B moderado (`HALFW=0.036 TAPER=0.55 CX=0.114 LEN=0.166`,
  `BAND=0.14 STRAND_AMP=1.0`) + boca runtime (pads tom de pele
  0.96/0.78/0.70, mais chatos/largos, língua menor): bolinha rosa da
  retirada menor/pálida, mecha menos placa. Mantida.
- E D + rings hardcoded do strand parametrizados e fracos
  (`RING1 0.42->0.15`, `RING2 0.38->0.12`): brilho/faixa do domo
  suaviza sem voltar capacete chapado. Final = E nos defaults do bake;
  rebake A0.22 reproduz o GLB por md5 `422c9ad9`.

## Medidas/testes
Blow funda 150,9 mm `no_limite`, lateral 0,0, dobra 10,4°; retirada
45,9 mm; ride 92,6/9,0, t25 114,9/7,0 no limite; amazon 68,2/99,4,
t25 67,6/62,3. PASS FAILURES 0: contact_physics, blow_grossa_xray,
internal_anatomy, male_body_toggle, pose_registry_contract,
blow_opening_contact.

## Residual honesto
Rosto ainda falta muito: franja ainda domo com faixa horizontal
(suavizada, presente), halo pálido residual no olho, bochecha plana
longa, boca ainda procedural (fenda/bolsa na pele limpa é a rota
definitiva), língua rosa na retirada, mecha ainda placa menor.
Sem prova no S25; 0.1/0.0.5 abertos.
