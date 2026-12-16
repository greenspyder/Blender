# Loop ede3843 — anel fechado, blush/saliva, bochecha/tronco/pernas, peca mais escura sem cor na veia (2026-12-16)

Referencia: d9988248 (labios selando ao redor da haste, bochecha
cheia com blush forte, saliva brilhando/escorrendo, peitos p/ camera,
ele cortado a esquerda, peca escura com veia em relevo quase sem cor).

## Auditoria (causas medidas)
- Anel lia arco: raio 49-54 mm MENOR que a haste medida 58-63 mm
  (topo/laterais dentro da haste, so o arco inferior aparecia) e
  volume axial de arruela (escala 0,14). Centro 92% no lip_c.
- Blush invisivel: elipsoide flutuava -axis (frente do rosto) e
  depois dentro da malha; saliva no lado oposto ao da camera.
- Palco cortava peitos/tronco (camera a ~0,39 m); pernas dele e
  mesa dominavam. Endireitar tronco -0,19/-0,21 derrubou a
  profundidade do canal (23,6 -> 20,6/18,5 mm) — revertido.
- Veia lia linha roxa: albedo min (0,72/0,60/0,65) com cor forte e
  normal fraco (xy max 0,05) x normal_scale 0,35.

## O que mudou
- Anel: raio 0,94x haste (53-59 mm), volume axial 0,65/0,95
  (labio envolve; projecao so na retirada mantida), tubo inferior
  menos pendente, centro 65% lip_c, cor rosada palida molhada.
  Fecha oval no palco/OFF; em perfil segue arco (residual).
- Saliva orientada p/ camera (cam_radial): brilho na haste, fio,
  gota e ponte maiores; fio legivel na fase rasa do palco.
- Blush na superficie da bochecha voltado p/ camera, alpha 0,85.
  Ainda nao legivel no palco (residual nomeado).
- Bochecha 37->42 mm/lado, mandibula 18->22, so por osso.
- Camera do palco recuada: peitos/tronco no quadro como a ref,
  ele cortado a esquerda; pernas diagonais/mesa seguem (residual).
- Peca um pouco mais escura (Lucas): escala haste
  (0,70/0,46/0,36)->(0,58/0,37/0,28), glande oral
  (0,66/0,42/0,27)->(0,55/0,34/0,22). Veia quase sem cor:
  albedo dessaturado/levantado (min 0,97/0,97/0,97), relevo no
  normal (xy max 0,12) x normal_scale 0,42, roughness 0,52,
  specular 0,65. Linha da veia ainda le no zoom (sombra do relevo).

## Medidas/testes
32 renders finais ON/OFF Godot real, 0 SCRIPT ERROR, folha
ref x antes/depois + perfil lida (scratch loop-ede3843-2026-12-16).
Canal sem regressao: profundidade 18,9/22,8/23,6/17,8 mm,
lateral 10,3/14,3/20,9/7,3 mm (iguais ao antes).
Testes PASS: blow_grossa_xray 14/14, internal_anatomy,
teste_controles_02, male_body_toggle; v4_contact_limit com
limiar do olhar atualizado p/ o limite v3 de 16 graus
(-0,279 rad; o teste esperava < -0,3 e falhava desde 3138c43).
Sem prova no S25; 0.1 segue aberto.
