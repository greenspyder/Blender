# 0.0.5ex — foco total rosto, melhorar franja/bochecha/olho/halo

Base `10407eef` autorizada por Lucas. Defeitos nomeados na folha base: franja
domo capacete preto, mecha lateral em placa, halo pálido em volta do olho,
bochecha plana longa, boca/língua rosa procedural.

Variantes lidas no Godot real (blow funda/retirada/base, mesma câmera):
- A `LAYER_HM3.05` e B `LAYER_HM2.75 CAP=1`: baixar o domo expôs crescente
  pálido de escalpo no topo. **Rejeitadas, cuidado com o feio** — o domo cobre
  o crânio; sem cap de escalpo real na fonte, dose de altura não resolve.
- C cabelo menos capacete (`HAIR 0.22/0.20/0.24`, `STRAND_BASE0.12`,
  `BAND0.35`): preto chapado vira tom com fio/banda. **Mantida.**
- D halo menor/pele (fill `RX0.042/RY0.046`, cor `0.94/0.76/0.67`): olho mais
  assentado, preto sob o olho não volta. **Mantida.**
- E C+D+mecha menos placa (`LOCK_HALFW0.040`, `LOCK_TAPER0.45`): lateral
  afunila, orelha/bochecha aparecem. **Mantida.**
- F C+D+blush (`A0.10 POW2.0 DY0.008`): bochecha ganha vida sem mancha
  vertical. Final = E+F nos defaults do bake.

Defaults do bake atualizados; rebake `A0.22` reproduz o GLB por md5
`adcd11d9`.

Medidas: blow funda 150,9 mm `no_limite`, lateral 0,0, dobra 10,4°;
retirada 45,9 mm; ride 92,6/9,1, t25 114,9/7,0 no limite; amazon
68,2/99,4, t25 67,6/62,3.
Testes mínimos PASS FAILURES 0: contact_physics, blow_grossa_xray,
internal_anatomy, male_body_toggle, pose_registry_contract,
blow_opening_contact.

Residual honesto: rosto ainda falta muito — franja domo capacete (altura é
cobertura do crânio, rota é cap/fonte), bochecha plana longa, boca ainda
procedural (fenda/bolsa na pele limpa é a rota definitiva), língua rosa.
Sem prova no S25, 0.1/0.0.5 abertos.
