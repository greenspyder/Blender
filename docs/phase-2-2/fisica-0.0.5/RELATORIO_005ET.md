# 0.0.5et — amazon pose/skinning + boca/opening

Lucas autorizou `e064b0f1`; amazon destruída segue prioridade.

Variantes lidas no Godot real:
- A pescoço amazon UP 0,40->0,20: rosto mais estreito, menos derretido,
  olhos visíveis sem virar perfil caco.
- B curl suave + braços menos offset: mãos subiram em garra — rejeitada.
- C curl amazon médio 1,10/1,35/1,15 (era 1,38/1,72/1,46): dedos menos
  garra/palito no t25, braços da base.
- D BODY_SEP amazon (-0,058,-0,045,-0,122): ele um pouco menos fundido,
  peça na mira, medidas intactas.
- E boca: pads cor um pouco mais lábio, gap menor, pad_h maior — massa
  cima/baixo mais legível na funda sem ovo rosa; opening mão 0,94, menos
  bolinhas.

Final A+C+D+E. Medidas: amazon 68,2/99,4 t25 67,6/62,3; ride 92,6/9,0
t25 114,9/7,0 no limite; blow funda 150,9 no_limite lateral 0,0 dobra
10,4, retirada 45,0. Testes mínimos PASS (contact_physics,
blow_grossa_xray, internal_anatomy, male_body_toggle,
pose_registry_contract, blow_opening_contact).

Residual honesto: amazon segue feia — ele blob, seios junto ao rosto,
tronco fundido, mãos ainda garra menor; raiz pose/skinning da fonte.
Boca ainda procedural (fenda/bolsa na pele limpa é a rota), vagina ainda
patch no sulco (topologia contínua é a rota), titjob/ride sem ganho novo.
Sem prova no S25, 0.1 aberto.
