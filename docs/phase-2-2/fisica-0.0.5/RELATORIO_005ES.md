# 0.0.5es — amazon destruída: câmera/perspectiva + pescoço

Lucas julgou a amazon feia demais/destruída. Folha base: rosto derretido
largo, franja banda preta, par pequeno com topo vazio, garra, ele blob.

Variantes lidas no Godot real:
- A câmera lateral perfil: rosto menos derretido, olho caco/boca blob — rejeitada.
- B intermediária + pescoço UP 0,62->0,40: rosto estreita.
- C FOV 44 + pull retrato 0,97 + mira sobe: par maior, perspectiva achata.
- D pescoço RIGHT -0,28 + braços: olho caco preto, mãos esqueleto — rejeitada.
- E/F tronco spine.002 ±0,38: skinning destrói nos dois sinais — revertido.
- Curl dedos forte: garra palito pior — revertido.

Final: CAMERA_EYE amazon (1.88,1.00,1.02), pull retrato 0.97, FOV 44,
look.y -0.13, pescoço UP 0.40. Par maior, rosto mais estreito/menos
derretido que a base. Residual honesto: amazon segue feia — mãos
garra/palito, ele blob à esquerda, seios triângulo rosa junto ao rosto,
tronco fundido. Raiz é pose/skinning da fonte, não câmera; dose de
câmera saturada.

Medidas: amazon 68,2/99,4, t25 67,6/62,3; ride 92,6/9,1 t25 114,9/7,0;
blow funda 150,9 no_limite lateral 0,0 dobra 10,4, retirada 45,0.
Testes mínimos PASS (contact_physics, blow_grossa_xray,
internal_anatomy, male_body_toggle, pose_registry_contract,
blow_opening_contact). Sem prova no S25, 0.1 aberto.
